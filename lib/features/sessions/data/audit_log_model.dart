class AuditLog {
  const AuditLog({
    required this.id,
    required this.attendanceRecordId,
    required this.action,
    required this.reason,
    required this.screenshotUrl,
    required this.editedByDevice,
    required this.editedAt,
  });

  final String id;
  final String attendanceRecordId;
  final String action;
  final String reason;
  final String screenshotUrl;
  final String editedByDevice;
  final DateTime editedAt;

  factory AuditLog.fromMap(Map<String, dynamic> map) {
    return AuditLog(
      id: map['id'] as String,
      attendanceRecordId: map['attendance_record_id'] as String,
      action: map['action'] as String,
      reason: map['reason'] as String,
      screenshotUrl: map['screenshot_url'] as String,
      editedByDevice: map['edited_by_device'] as String,
      editedAt: DateTime.parse(map['edited_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'attendance_record_id': attendanceRecordId,
      'action': action,
      'reason': reason,
      'screenshot_url': screenshotUrl,
      'edited_by_device': editedByDevice,
      'edited_at': editedAt.toIso8601String(),
    };
  }

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as String,
      attendanceRecordId: json['attendance_record_id'] as String,
      action: json['action'] as String,
      reason: json['reason'] as String,
      screenshotUrl: json['screenshot_url'] as String,
      editedByDevice: json['edited_by_device'] as String,
      editedAt: DateTime.parse(json['edited_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attendance_record_id': attendanceRecordId,
      'action': action,
      'reason': reason,
      'screenshot_url': screenshotUrl,
      'edited_by_device': editedByDevice,
      'edited_at': editedAt.toIso8601String(),
    };
  }
}
