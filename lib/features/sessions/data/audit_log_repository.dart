import 'package:hive_flutter/hive_flutter.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:invigil_app/features/sessions/data/audit_log_model.dart';
import 'package:uuid/uuid.dart';

class AuditLogRepository {
  AuditLogRepository({
    required DatabaseHelper databaseHelper,
    required Box<dynamic> syncQueue,
  }) : _databaseHelper = databaseHelper,
       _syncQueue = syncQueue;

  static const String _table = 'audit_logs';

  final DatabaseHelper _databaseHelper;
  final Box<dynamic> _syncQueue;
  final Uuid _uuid = const Uuid();

  Future<void> create(AuditLog log) async {
    final db = await _databaseHelper.database;
    await db.insert(_table, log.toMap());
    await syncToSupabase(log);
  }

  /// Audit entries for every session in the exam period (newest first).
  Future<List<AuditLogListRow>> getAllForPeriod(String examPeriodId) async {
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
SELECT a.id AS a_id,
       a.attendance_record_id AS a_attendance_record_id,
       a.action AS a_action,
       a.reason AS a_reason,
       a.screenshot_url AS a_screenshot_url,
       a.edited_by_device AS a_edited_by_device,
       a.edited_at AS a_edited_at,
       i.full_name AS invigilator_name,
       v.name AS venue_name,
       s.date AS session_date,
       s.slot AS session_slot
FROM audit_logs AS a
INNER JOIN attendance_records AS ar ON a.attendance_record_id = ar.id
INNER JOIN sessions AS s ON ar.session_id = s.id
INNER JOIN invigilators AS i ON ar.invigilator_id = i.id
INNER JOIN venues AS v ON s.venue_id = v.id
WHERE s.exam_period_id = ?
ORDER BY a.edited_at DESC
''',
      [examPeriodId],
    );
    return rows.map(AuditLogListRow.fromJoinedMap).toList(growable: false);
  }

  Future<List<AuditLog>> getForSession(String sessionId) async {
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
SELECT a.*
FROM audit_logs AS a
INNER JOIN attendance_records AS ar ON a.attendance_record_id = ar.id
WHERE ar.session_id = ?
ORDER BY a.edited_at DESC
''',
      [sessionId],
    );
    return rows.map(AuditLog.fromMap).toList(growable: false);
  }

  Future<void> syncToSupabase(AuditLog log) async {
    final queueId = _uuid.v4();
    await _syncQueue.put(queueId, {
      'id': queueId,
      'table': _table,
      'payload': log.toJson(),
      'queued_at': DateTime.now().toIso8601String(),
      'attempts': 0,
    });
  }
}

class AuditLogListRow {
  const AuditLogListRow({
    required this.log,
    required this.invigilatorName,
    required this.venueName,
    required this.sessionDate,
    required this.sessionSlot,
  });

  final AuditLog log;
  final String invigilatorName;
  final String venueName;
  final DateTime sessionDate;
  final String sessionSlot;

  static String _slotLabel(String slot) => switch (slot) {
    'morning' => 'Morning',
    'afternoon' => 'Afternoon',
    'evening' => 'Evening',
    _ => slot,
  };

  factory AuditLogListRow.fromJoinedMap(Map<String, dynamic> map) {
    final log = AuditLog(
      id: map['a_id'] as String,
      attendanceRecordId: map['a_attendance_record_id'] as String,
      action: map['a_action'] as String,
      reason: map['a_reason'] as String,
      screenshotUrl: map['a_screenshot_url'] as String,
      editedByDevice: map['a_edited_by_device'] as String,
      editedAt: DateTime.parse(map['a_edited_at'] as String),
    );
    final slot = map['session_slot']! as String;
    return AuditLogListRow(
      log: log,
      invigilatorName: map['invigilator_name']! as String,
      venueName: map['venue_name']! as String,
      sessionDate: DateTime.parse(map['session_date']! as String),
      sessionSlot: _slotLabel(slot),
    );
  }
}
