import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/sessions/data/attendance_record_model.dart';
import 'package:invigil_app/features/sessions/data/audit_log_model.dart';
import 'package:invigil_app/features/sessions/data/session_model.dart';
import 'package:invigil_app/features/sessions/data/venue_invigilator_affinity_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class SessionRepository {
  SessionRepository({
    required DatabaseHelper databaseHelper,
    required Box<dynamic> syncQueue,
  }) : _databaseHelper = databaseHelper,
       _syncQueue = syncQueue;

  static const String _sessionsTable = 'sessions';
  static const String _attendanceTable = 'attendance_records';
  static const String _affinityTable = 'venue_invigilator_affinity';
  static const String _auditTable = 'audit_logs';

  final DatabaseHelper _databaseHelper;
  final Box<dynamic> _syncQueue;
  final Uuid _uuid = const Uuid();

  Future<List<Session>> getAllForPeriod(String examPeriodId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _sessionsTable,
      where: 'exam_period_id = ?',
      whereArgs: [examPeriodId],
      orderBy: 'date DESC, opened_at DESC',
    );
    return rows.map(Session.fromMap).toList(growable: false);
  }

  Future<Session?> getById(String sessionId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _sessionsTable,
      where: 'id = ?',
      whereArgs: [sessionId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Session.fromMap(rows.first);
  }

  Future<String> openSession({
    required String examPeriodId,
    required String venueId,
    required DateTime date,
    required String slot,
    required String deviceId,
  }) async {
    final db = await _databaseHelper.database;
    final id = _uuid.v4();
    final openedAt = DateTime.now();
    final session = Session(
      id: id,
      examPeriodId: examPeriodId,
      venueId: venueId,
      date: DateTime(date.year, date.month, date.day),
      slot: slot,
      recordedByDevice: deviceId,
      openedAt: openedAt,
      savedAt: null,
      syncedAt: null,
    );
    await db.insert(_sessionsTable, session.toMap());
    return id;
  }

  Future<void> saveSession({
    required String sessionId,
    required List<String> markedInvigilatorIds,
    required String deviceId,
  }) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();
    late final String venueId;

    await db.transaction((txn) async {
      final sRows = await txn.query(
        _sessionsTable,
        where: 'id = ?',
        whereArgs: [sessionId],
        limit: 1,
      );
      if (sRows.isEmpty) {
        throw StateError('Session not found');
      }
      venueId = sRows.first['venue_id']! as String;

      await txn.update(
        _sessionsTable,
        {'saved_at': nowIso},
        where: 'id = ?',
        whereArgs: [sessionId],
      );

      for (final invId in markedInvigilatorIds) {
        await txn.insert(
          _attendanceTable,
          AttendanceRecord(
            id: _uuid.v4(),
            sessionId: sessionId,
            invigilatorId: invId,
            status: 'present',
            markedAt: now,
            markedByDevice: deviceId,
            biometricId: null,
            isSuperseded: false,
          ).toMap(),
        );
      }

      for (final invId in markedInvigilatorIds) {
        final affId = _uuid.v4();
        await txn.rawInsert(
          '''
INSERT INTO venue_invigilator_affinity (id, invigilator_id, venue_id, session_count, last_seen_at, updated_at)
VALUES (?, ?, ?, 1, ?, ?)
ON CONFLICT(invigilator_id, venue_id) DO UPDATE SET
  session_count = session_count + 1,
  last_seen_at = excluded.last_seen_at,
  updated_at = excluded.updated_at
''',
          [affId, invId, venueId, nowIso, nowIso],
        );
      }
    });

    final session = await getById(sessionId);
    if (session != null) {
      await syncSessionToSupabase(session);
    }

    for (final invId in markedInvigilatorIds) {
      final rec = await _latestAttendanceFor(
        db,
        sessionId: sessionId,
        invigilatorId: invId,
      );
      if (rec != null) {
        await syncAttendanceRecordToSupabase(rec);
      }
      final aff = await _getAffinity(db, invId, venueId);
      if (aff != null) {
        await syncAffinityToSupabase(aff);
      }
    }
  }

  Future<AttendanceRecord?> _latestAttendanceFor(
    Database db, {
    required String sessionId,
    required String invigilatorId,
  }) async {
    final rows = await db.query(
      _attendanceTable,
      where:
          'session_id = ? AND invigilator_id = ? AND is_superseded = 0 AND status = ?',
      whereArgs: [sessionId, invigilatorId, 'present'],
      orderBy: 'marked_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AttendanceRecord.fromMap(rows.first);
  }

  Future<void> applyRemoveCorrection({
    required AttendanceRecord originalPresent,
    required String replacementRecordId,
    required String deviceId,
    required AuditLog auditLog,
    required String venueId,
  }) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();

    await db.transaction((txn) async {
      await txn.update(
        _attendanceTable,
        {'is_superseded': 1},
        where: 'id = ?',
        whereArgs: [originalPresent.id],
      );

      await txn.insert(
        _attendanceTable,
        AttendanceRecord(
          id: replacementRecordId,
          sessionId: originalPresent.sessionId,
          invigilatorId: originalPresent.invigilatorId,
          status: 'removed',
          markedAt: now,
          markedByDevice: deviceId,
          biometricId: null,
          isSuperseded: false,
        ).toMap(),
      );

      await txn.insert(_auditTable, auditLog.toMap());

      await txn.rawUpdate(
        '''
UPDATE venue_invigilator_affinity
SET session_count = max(0, session_count - 1),
    updated_at = ?
WHERE invigilator_id = ? AND venue_id = ?
''',
        [nowIso, originalPresent.invigilatorId, venueId],
      );
    });

    await _queueCorrectionSync(
      db,
      originalRecordId: originalPresent.id,
      replacementRecordId: replacementRecordId,
      auditLog: auditLog,
      invigilatorId: originalPresent.invigilatorId,
      venueId: venueId,
    );
  }

  Future<void> applyAddCorrection({
    required String newRecordId,
    required String sessionId,
    required String invigilatorId,
    required String deviceId,
    required AuditLog auditLog,
    required String venueId,
  }) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now();
    final nowIso = now.toIso8601String();

    await db.transaction((txn) async {
      await txn.insert(
        _attendanceTable,
        AttendanceRecord(
          id: newRecordId,
          sessionId: sessionId,
          invigilatorId: invigilatorId,
          status: 'present',
          markedAt: now,
          markedByDevice: deviceId,
          biometricId: null,
          isSuperseded: false,
        ).toMap(),
      );

      await txn.insert(_auditTable, auditLog.toMap());

      final affId = _uuid.v4();
      await txn.rawInsert(
        '''
INSERT INTO venue_invigilator_affinity (id, invigilator_id, venue_id, session_count, last_seen_at, updated_at)
VALUES (?, ?, ?, 1, ?, ?)
ON CONFLICT(invigilator_id, venue_id) DO UPDATE SET
  session_count = session_count + 1,
  last_seen_at = excluded.last_seen_at,
  updated_at = excluded.updated_at
''',
        [affId, invigilatorId, venueId, nowIso, nowIso],
      );
    });

    await _queueAddCorrectionSync(
      db,
      newRecordId: newRecordId,
      auditLog: auditLog,
      invigilatorId: invigilatorId,
      venueId: venueId,
    );
  }

  Future<void> _queueCorrectionSync(
    Database db, {
    required String originalRecordId,
    required String replacementRecordId,
    required AuditLog auditLog,
    required String invigilatorId,
    required String venueId,
  }) async {
    final origRows = await db.query(
      _attendanceTable,
      where: 'id = ?',
      whereArgs: [originalRecordId],
      limit: 1,
    );
    if (origRows.isNotEmpty) {
      await syncAttendanceRecordToSupabase(
        AttendanceRecord.fromMap(origRows.first),
      );
    }
    final repRows = await db.query(
      _attendanceTable,
      where: 'id = ?',
      whereArgs: [replacementRecordId],
      limit: 1,
    );
    if (repRows.isNotEmpty) {
      await syncAttendanceRecordToSupabase(
        AttendanceRecord.fromMap(repRows.first),
      );
    }
    await syncAuditLogToSupabase(auditLog);
    final aff = await _getAffinity(db, invigilatorId, venueId);
    if (aff != null) {
      await syncAffinityToSupabase(aff);
    }
  }

  Future<void> _queueAddCorrectionSync(
    Database db, {
    required String newRecordId,
    required AuditLog auditLog,
    required String invigilatorId,
    required String venueId,
  }) async {
    final repRows = await db.query(
      _attendanceTable,
      where: 'id = ?',
      whereArgs: [newRecordId],
      limit: 1,
    );
    if (repRows.isNotEmpty) {
      await syncAttendanceRecordToSupabase(
        AttendanceRecord.fromMap(repRows.first),
      );
    }
    await syncAuditLogToSupabase(auditLog);
    final aff = await _getAffinity(db, invigilatorId, venueId);
    if (aff != null) {
      await syncAffinityToSupabase(aff);
    }
  }

  Future<List<AttendanceRecord>> getForSession(String sessionId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _attendanceTable,
      where: 'session_id = ? AND is_superseded = 0 AND status = ?',
      whereArgs: [sessionId, 'present'],
      orderBy: 'marked_at ASC',
    );
    return rows.map(AttendanceRecord.fromMap).toList(growable: false);
  }

  Future<AttendanceRecord?> getAttendanceById(String id) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _attendanceTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AttendanceRecord.fromMap(rows.first);
  }

  Future<Map<String, int>> getAffinityForVenue(String venueId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      _affinityTable,
      where: 'venue_id = ?',
      whereArgs: [venueId],
    );
    return {
      for (final r in rows)
        r['invigilator_id']! as String: r['session_count']! as int,
    };
  }

  Future<VenueInvigilatorAffinity?> _getAffinity(
    Database db,
    String invigilatorId,
    String venueId,
  ) async {
    final rows = await db.query(
      _affinityTable,
      where: 'invigilator_id = ? AND venue_id = ?',
      whereArgs: [invigilatorId, venueId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return VenueInvigilatorAffinity.fromMap(rows.first);
  }

  Future<Map<String, int>> presentCountsForSessions(
    List<String> sessionIds,
  ) async {
    if (sessionIds.isEmpty) return {};
    final db = await _databaseHelper.database;
    final placeholders = List.filled(sessionIds.length, '?').join(',');
    final rows = await db.rawQuery(
      '''
SELECT session_id, COUNT(*) AS c
FROM attendance_records
WHERE is_superseded = 0 AND status = ? AND session_id IN ($placeholders)
GROUP BY session_id
''',
      ['present', ...sessionIds],
    );
    return {
      for (final r in rows) r['session_id']! as String: (r['c'] as num).toInt(),
    };
  }

  Future<void> syncSessionToSupabase(Session session) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _sessionsTable,
      'payload': session.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }

  Future<void> syncAttendanceRecordToSupabase(AttendanceRecord record) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _attendanceTable,
      'payload': record.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }

  Future<void> syncAffinityToSupabase(VenueInvigilatorAffinity row) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _affinityTable,
      'payload': row.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }

  Future<void> syncAuditLogToSupabase(AuditLog log) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _auditTable,
      'payload': log.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }
}
