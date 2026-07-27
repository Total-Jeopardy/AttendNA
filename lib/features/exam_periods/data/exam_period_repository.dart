import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/exam_periods/data/exam_period_model.dart';
import 'package:uuid/uuid.dart';

class ExamPeriodRepository {
  ExamPeriodRepository({
    required DatabaseHelper databaseHelper,
    required Box<dynamic> syncQueue,
  }) : _databaseHelper = databaseHelper,
       _syncQueue = syncQueue;

  static const String _table = 'exam_periods';

  final DatabaseHelper _databaseHelper;
  final Box<dynamic> _syncQueue;
  final Uuid _uuid = const Uuid();

  Future<List<ExamPeriod>> getAll() async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      orderBy: 'start_date DESC, created_at DESC',
    );
    return rows.map(ExamPeriod.fromMap).toList(growable: false);
  }

  Future<ExamPeriod?> getActive() async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return ExamPeriod.fromMap(rows.first);
  }

  Future<void> create(ExamPeriod period) async {
    final db = await _databaseHelper.database;
    await db.insert(_table, period.toMap());
    await syncToSupabase(period);
  }

  Future<void> setActive(String id) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.update(
        _table,
        {'status': 'archived'},
        where: 'status = ?',
        whereArgs: ['active'],
      );
      await txn.update(
        _table,
        {'status': 'active'},
        where: 'id = ?',
        whereArgs: [id],
      );
    });

    final periods = await getAll();
    for (final period in periods) {
      await syncToSupabase(period);
    }
  }

  Future<void> archive(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      _table,
      {'status': 'archived'},
      where: 'id = ?',
      whereArgs: [id],
    );

    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      await syncToSupabase(ExamPeriod.fromMap(rows.first));
    }
  }

  Future<void> syncToSupabase(ExamPeriod period) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _table,
      'payload': period.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }
}
