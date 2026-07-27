class Session {
  const Session({
    required this.id,
    required this.examPeriodId,
    required this.venueId,
    required this.date,
    required this.slot,
    required this.recordedByDevice,
    required this.openedAt,
    required this.savedAt,
    required this.syncedAt,
  });

  final String id;
  final String examPeriodId;
  final String venueId;
  final DateTime date;
  final String slot;
  final String recordedByDevice;
  final DateTime openedAt;
  final DateTime? savedAt;
  final DateTime? syncedAt;

  String get slotLabel => switch (slot) {
    'morning' => 'Morning',
    'afternoon' => 'Afternoon',
    'evening' => 'Evening',
    _ => slot,
  };

  Session copyWith({
    String? id,
    String? examPeriodId,
    String? venueId,
    DateTime? date,
    String? slot,
    String? recordedByDevice,
    DateTime? openedAt,
    DateTime? savedAt,
    DateTime? syncedAt,
  }) {
    return Session(
      id: id ?? this.id,
      examPeriodId: examPeriodId ?? this.examPeriodId,
      venueId: venueId ?? this.venueId,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      recordedByDevice: recordedByDevice ?? this.recordedByDevice,
      openedAt: openedAt ?? this.openedAt,
      savedAt: savedAt ?? this.savedAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as String,
      examPeriodId: map['exam_period_id'] as String,
      venueId: map['venue_id'] as String,
      date: DateTime.parse(map['date'] as String),
      slot: map['slot'] as String,
      recordedByDevice: map['recorded_by_device'] as String,
      openedAt: DateTime.parse(map['opened_at'] as String),
      savedAt: map['saved_at'] != null
          ? DateTime.parse(map['saved_at'] as String)
          : null,
      syncedAt: map['synced_at'] != null
          ? DateTime.parse(map['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exam_period_id': examPeriodId,
      'venue_id': venueId,
      'date': date.toIso8601String(),
      'slot': slot,
      'recorded_by_device': recordedByDevice,
      'opened_at': openedAt.toIso8601String(),
      'saved_at': savedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
    };
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as String,
      examPeriodId: json['exam_period_id'] as String,
      venueId: json['venue_id'] as String,
      date: DateTime.parse(json['date'] as String),
      slot: json['slot'] as String,
      recordedByDevice: json['recorded_by_device'] as String,
      openedAt: DateTime.parse(json['opened_at'] as String),
      savedAt: json['saved_at'] != null
          ? DateTime.parse(json['saved_at'] as String)
          : null,
      syncedAt: json['synced_at'] != null
          ? DateTime.parse(json['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exam_period_id': examPeriodId,
      'venue_id': venueId,
      'date': date.toIso8601String(),
      'slot': slot,
      'recorded_by_device': recordedByDevice,
      'opened_at': openedAt.toIso8601String(),
      'saved_at': savedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
    };
  }
}
