class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.block,
    required this.campus,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? block;
  final String campus;
  final bool isActive;
  final DateTime createdAt;

  Venue copyWith({
    String? id,
    String? name,
    String? block,
    String? campus,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      block: block ?? this.block,
      campus: campus ?? this.campus,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Venue.fromMap(Map<String, dynamic> map) {
    return Venue(
      id: map['id'] as String,
      name: map['name'] as String,
      block: map['block'] as String?,
      campus: map['campus'] as String,
      isActive: (map['is_active'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'block': block,
      'campus': campus,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'] as String,
      name: json['name'] as String,
      block: json['block'] as String?,
      campus: json['campus'] as String,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'block': block,
      'campus': campus,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
