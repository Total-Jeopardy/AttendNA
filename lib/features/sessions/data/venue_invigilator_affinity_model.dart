class VenueInvigilatorAffinity {
  const VenueInvigilatorAffinity({
    required this.id,
    required this.invigilatorId,
    required this.venueId,
    required this.sessionCount,
    required this.lastSeenAt,
    required this.updatedAt,
  });

  final String id;
  final String invigilatorId;
  final String venueId;
  final int sessionCount;
  final DateTime lastSeenAt;
  final DateTime updatedAt;

  factory VenueInvigilatorAffinity.fromMap(Map<String, dynamic> map) {
    return VenueInvigilatorAffinity(
      id: map['id'] as String,
      invigilatorId: map['invigilator_id'] as String,
      venueId: map['venue_id'] as String,
      sessionCount: map['session_count'] as int,
      lastSeenAt: DateTime.parse(map['last_seen_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invigilator_id': invigilatorId,
      'venue_id': venueId,
      'session_count': sessionCount,
      'last_seen_at': lastSeenAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invigilator_id': invigilatorId,
      'venue_id': venueId,
      'session_count': sessionCount,
      'last_seen_at': lastSeenAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
