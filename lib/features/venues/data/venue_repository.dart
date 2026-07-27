import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/core/database/seed_data.dart';
import 'package:invigil_app/features/venues/data/venue_model.dart';
import 'package:uuid/uuid.dart';

class VenueRepository {
  VenueRepository({
    required DatabaseHelper databaseHelper,
    required Box<dynamic> syncQueue,
  }) : _databaseHelper = databaseHelper,
       _syncQueue = syncQueue;

  static const String _table = 'venues';

  final DatabaseHelper _databaseHelper;
  final Box<dynamic> _syncQueue;
  final Uuid _uuid = const Uuid();

  Future<List<Venue>> getAll({bool activeOnly = true}) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      where: activeOnly ? 'is_active = ?' : null,
      whereArgs: activeOnly ? [1] : null,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Venue.fromMap).toList(growable: false);
  }

  /// Active venues: Main Campus first, then Abeka. See grouping rules in PRD.
  Future<List<Venue>> getGrouped() async {
    final all = await getAll(activeOnly: true);
    final main = all.where((v) => v.campus == mainCampus).toList();
    final abeka = all.where((v) => v.campus == abekaCampus).toList();
    return [..._sortMainCampus(main), ..._sortAbeka(abeka)];
  }

  List<Venue> _sortMainCampus(List<Venue> venues) {
    final eva = venues.where((v) => v.block == null).toList()
      ..sort((a, b) => _naturalCompare(a.name, b.name));

    final withBlock = venues.where((v) => v.block != null).toList();
    final byBlock = <String, List<Venue>>{};
    for (final v in withBlock) {
      byBlock.putIfAbsent(v.block!, () => []).add(v);
    }
    final blockKeys = byBlock.keys.toList()..sort();
    final result = <Venue>[...eva];
    for (final key in blockKeys) {
      final list = byBlock[key]!..sort((a, b) => _naturalCompare(a.name, b.name));
      result.addAll(list);
    }
    return result;
  }

  List<Venue> _sortAbeka(List<Venue> venues) {
    final byBlock = <String?, List<Venue>>{};
    for (final v in venues) {
      byBlock.putIfAbsent(v.block, () => []).add(v);
    }
    final keys = byBlock.keys.toList()
      ..sort((a, b) => _nullableBlockCompare(a, b));
    final result = <Venue>[];
    for (final key in keys) {
      final list = byBlock[key]!..sort((a, b) => _naturalCompare(a.name, b.name));
      result.addAll(list);
    }
    return result;
  }

  int _nullableBlockCompare(String? a, String? b) {
    if (a == null && b == null) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    return a.compareTo(b);
  }

  /// Natural sort: C2 before C10 (numeric suffix if present).
  int _naturalCompare(String a, String b) {
    final ra = _splitName(a);
    final rb = _splitName(b);
    final prefixCmp = ra.prefix.toLowerCase().compareTo(rb.prefix.toLowerCase());
    if (prefixCmp != 0) return prefixCmp;
    if (ra.num != null && rb.num != null && ra.prefix == rb.prefix) {
      return ra.num!.compareTo(rb.num!);
    }
    return a.toLowerCase().compareTo(b.toLowerCase());
  }

  ({String prefix, int? num}) _splitName(String name) {
    final match = RegExp(r'^(.+?)(\d+)$').firstMatch(name.trim());
    if (match != null) {
      return (prefix: match.group(1)!, num: int.tryParse(match.group(2)!));
    }
    return (prefix: name, num: null);
  }

  Future<Venue?> getById(String id) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Venue.fromMap(rows.first);
  }

  Future<void> create(Venue venue) async {
    final db = await _databaseHelper.database;
    await db.insert(_table, venue.toMap());
    await syncToSupabase(venue);
  }

  Future<void> archive(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      _table,
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    final v = await getById(id);
    if (v != null) {
      await syncToSupabase(v);
    }
  }

  Future<void> syncToSupabase(Venue venue) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _table,
      'payload': venue.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }
}
