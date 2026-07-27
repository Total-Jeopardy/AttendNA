class ExamPeriod {
  const ExamPeriod({
    required this.id,
    required this.name,
    required this.academicYear,
    required this.semester,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String academicYear;
  final String semester;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final DateTime createdAt;

  bool get isActive => status == 'active';

  ExamPeriod copyWith({
    String? id,
    String? name,
    String? academicYear,
    String? semester,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    DateTime? createdAt,
  }) {
    return ExamPeriod(
      id: id ?? this.id,
      name: name ?? this.name,
      academicYear: academicYear ?? this.academicYear,
      semester: semester ?? this.semester,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ExamPeriod.fromMap(Map<String, dynamic> map) {
    return ExamPeriod(
      id: map['id'] as String,
      name: map['name'] as String,
      academicYear: map['academic_year'] as String,
      semester: map['semester'] as String,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'academic_year': academicYear,
      'semester': semester,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ExamPeriod.fromJson(Map<String, dynamic> json) {
    return ExamPeriod.fromMap(json);
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }
}
