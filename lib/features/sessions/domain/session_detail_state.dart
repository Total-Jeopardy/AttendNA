import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/sessions/data/attendance_record_model.dart';
import 'package:invigil_app/features/sessions/data/audit_log_model.dart';
import 'package:invigil_app/features/sessions/data/session_model.dart';

class SessionPresentRow {
  const SessionPresentRow({
    required this.record,
    required this.invigilator,
  });

  final AttendanceRecord record;
  final Invigilator invigilator;
}

class SessionDetailState {
  const SessionDetailState({
    required this.session,
    required this.venueName,
    required this.presentRows,
    required this.auditLogs,
  });

  final Session session;
  final String venueName;
  final List<SessionPresentRow> presentRows;
  final List<AuditLog> auditLogs;

  int get presentCount => presentRows.length;
}
