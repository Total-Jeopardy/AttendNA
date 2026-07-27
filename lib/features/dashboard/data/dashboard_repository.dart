import 'package:invigil_app/core/database/database_helper.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.sessionsToday,
    required this.savedSessionsInPeriod,
    required this.seniorMemberMarks,
    required this.invigilationAssistantMarks,
    required this.supportStaffMarks,
    required this.topInvigilatorName,
    required this.topInvigilatorSessionCount,
  });

  final int sessionsToday;
  final int savedSessionsInPeriod;
  final int seniorMemberMarks;
  final int invigilationAssistantMarks;
  final int supportStaffMarks;
  final String? topInvigilatorName;
  final int topInvigilatorSessionCount;
}

class DashboardRepository {
  DashboardRepository({required DatabaseHelper databaseHelper})
    : _databaseHelper = databaseHelper;

  final DatabaseHelper _databaseHelper;

  static String _calendarDayKey(DateTime reference) {
    final d = DateTime(reference.year, reference.month, reference.day);
    return d.toIso8601String();
  }

  Future<DashboardSummary> loadForPeriod({
    required String examPeriodId,
    DateTime? now,
  }) async {
    final db = await _databaseHelper.database;
    final clock = now ?? DateTime.now();
    final todayKey = _calendarDayKey(clock);

    final todayRows = await db.rawQuery(
      '''
SELECT COUNT(*) AS c FROM sessions
WHERE exam_period_id = ? AND saved_at IS NOT NULL AND date = ?
''',
      [examPeriodId, todayKey],
    );
    final sessionsToday = (todayRows.first['c']! as num).toInt();

    final savedRows = await db.rawQuery(
      '''
SELECT COUNT(*) AS c FROM sessions
WHERE exam_period_id = ? AND saved_at IS NOT NULL
''',
      [examPeriodId],
    );
    final savedSessionsInPeriod = (savedRows.first['c']! as num).toInt();

    final groupRows = await db.rawQuery(
      '''
SELECT i.designation_group AS g, COUNT(*) AS c
FROM attendance_records AS ar
INNER JOIN sessions AS s ON ar.session_id = s.id
INNER JOIN invigilators AS i ON ar.invigilator_id = i.id
WHERE s.exam_period_id = ?
  AND ar.is_superseded = 0  AND ar.status = 'present'
GROUP BY i.designation_group
''',
      [examPeriodId],
    );

    var senior = 0;
    var assistant = 0;
    var support = 0;
    for (final r in groupRows) {
      final g = r['g'] as String;
      final c = (r['c']! as num).toInt();
      switch (g) {
        case 'senior_member':
          senior = c;
        case 'invigilation_assistant':
          assistant = c;
        case 'support_staff':
          support = c;
      }
    }

    final topRows = await db.rawQuery(
      '''
SELECT i.full_name AS name, COUNT(*) AS c
FROM attendance_records AS ar
INNER JOIN sessions AS s ON ar.session_id = s.id
INNER JOIN invigilators AS i ON ar.invigilator_id = i.id
WHERE s.exam_period_id = ?
  AND ar.is_superseded = 0
  AND ar.status = 'present'
GROUP BY i.id
ORDER BY c DESC
LIMIT 1
''',
      [examPeriodId],
    );

    final topName = topRows.isEmpty ? null : topRows.first['name']! as String;
    final topCount = topRows.isEmpty
        ? 0
        : (topRows.first['c']! as num).toInt();

    return DashboardSummary(
      sessionsToday: sessionsToday,
      savedSessionsInPeriod: savedSessionsInPeriod,
      seniorMemberMarks: senior,
      invigilationAssistantMarks: assistant,
      supportStaffMarks: support,
      topInvigilatorName: topName,
      topInvigilatorSessionCount: topCount,
    );
  }
}
