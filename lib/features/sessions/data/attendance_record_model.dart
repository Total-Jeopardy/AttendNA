class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.sessionId,
    required this.invigilatorId,
    required this.status,
    required this.markedAt,
    required this.markedByDevice,
    required this.biometricId,
    required this.isSuperseded,
  });

  final String id;
  final String sessionId;
  final String invigilatorId;
  final String status;
  final DateTime markedAt;
  final String markedByDevice;
  final String? biometricId;
  final bool isSuperseded;

  AttendanceRecord copyWith({
    String? id,
    String? sessionId,
    String? invigilatorId,
    String? status,
    DateTime? markedAt,
    String? markedByDevice,
    String? biometricId,
    bool? isSuperseded,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      invigilatorId: invigilatorId ?? this.invigilatorId,
      status: status ?? this.status,
      markedAt: markedAt ?? this.markedAt,
      markedByDevice: markedByDevice ?? this.markedByDevice,
      biometricId: biometricId ?? this.biometricId,
      isSuperseded: isSuperseded ?? this.isSuperseded,
    );
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      invigilatorId: map['invigilator_id'] as String,
      status: map['status'] as String,
      markedAt: DateTime.parse(map['marked_at'] as String),
      markedByDevice: map['marked_by_device'] as String,
      biometricId: map['biometric_id'] as String?,
      isSuperseded: (map['is_superseded'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'invigilator_id': invigilatorId,
      'status': status,
      'marked_at': markedAt.toIso8601String(),
      'marked_by_device': markedByDevice,
      'biometric_id': biometricId,
      'is_superseded': isSuperseded ? 1 : 0,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      invigilatorId: json['invigilator_id'] as String,
      status: json['status'] as String,
      markedAt: DateTime.parse(json['marked_at'] as String),
      markedByDevice: json['marked_by_device'] as String,
      biometricId: json['biometric_id'] as String?,
      isSuperseded: json['is_superseded'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'invigilator_id': invigilatorId,
      'status': status,
      'marked_at': markedAt.toIso8601String(),
      'marked_by_device': markedByDevice,
      'biometric_id': biometricId,
      'is_superseded': isSuperseded,
    };
  }
}
