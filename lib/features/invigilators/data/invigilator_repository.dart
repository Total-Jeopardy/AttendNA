import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:uuid/uuid.dart';

class InvigilatorRepository {
  InvigilatorRepository({
    required DatabaseHelper databaseHelper,
    required Box<dynamic> syncQueue,
  }) : _databaseHelper = databaseHelper,
       _syncQueue = syncQueue;

  static const String _table = 'invigilators';

  final DatabaseHelper _databaseHelper;
  final Box<dynamic> _syncQueue;
  final Uuid _uuid = const Uuid();

  Future<List<Invigilator>> getAll({bool activeOnly = true}) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      where: activeOnly ? 'is_active = ?' : null,
      whereArgs: activeOnly ? [1] : null,
      orderBy: 'full_name COLLATE NOCASE ASC',
    );
    return rows.map(Invigilator.fromMap).toList(growable: false);
  }

  Future<List<Invigilator>> search(String query) async {
    final db = await _databaseHelper.database;
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return getAll();
    }

    final likeQuery = '%$normalizedQuery%';
    final rows = await db.query(
      _table,
      where:
          'is_active = ? AND (full_name LIKE ? COLLATE NOCASE OR designation LIKE ? COLLATE NOCASE)',
      whereArgs: [1, likeQuery, likeQuery],
      orderBy: 'full_name COLLATE NOCASE ASC',
    );
    return rows.map(Invigilator.fromMap).toList(growable: false);
  }

  Future<Invigilator?> getById(String id) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Invigilator.fromMap(rows.first);
  }

  Future<void> create(Invigilator invigilator) async {
    final db = await _databaseHelper.database;
    await db.insert(_table, invigilator.toMap());
    await syncToSupabase(invigilator);
  }

  Future<void> update(Invigilator invigilator) async {
    final db = await _databaseHelper.database;
    await db.update(
      _table,
      invigilator.toMap(),
      where: 'id = ?',
      whereArgs: [invigilator.id],
    );
    await syncToSupabase(invigilator);
  }

  Future<void> softDelete(String id) async {
    final db = await _databaseHelper.database;
    await db.update(_table, {'is_active': 0}, where: 'id = ?', whereArgs: [id]);

    final invigilator = await getById(id);
    if (invigilator != null) {
      await syncToSupabase(invigilator);
    }
  }

  Future<void> syncToSupabase(Invigilator invigilator) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _table,
      'payload': invigilator.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }
}
