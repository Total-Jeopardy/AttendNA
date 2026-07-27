class Invigilator {
  const Invigilator({
    required this.id,
    required this.fullName,
    required this.designation,
    required this.designationGroup,
    required this.faculty,
    required this.biometricId,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String designation;
  final String designationGroup;
  final String? faculty;
  final String? biometricId;
  final bool isActive;
  final DateTime createdAt;

  Invigilator copyWith({
    String? id,
    String? fullName,
    String? designation,
    String? designationGroup,
    String? faculty,
    String? biometricId,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Invigilator(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      designation: designation ?? this.designation,
      designationGroup: designationGroup ?? this.designationGroup,
      faculty: faculty ?? this.faculty,
      biometricId: biometricId ?? this.biometricId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Invigilator.fromMap(Map<String, dynamic> map) {
    return Invigilator(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      designation: map['designation'] as String,
      designationGroup: map['designation_group'] as String,
      faculty: map['faculty'] as String?,
      biometricId: map['biometric_id'] as String?,
      isActive: (map['is_active'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'designation': designation,
      'designation_group': designationGroup,
      'faculty': faculty,
      'biometric_id': biometricId,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Invigilator.fromJson(Map<String, dynamic> json) {
    return Invigilator(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      designation: json['designation'] as String,
      designationGroup: json['designation_group'] as String,
      faculty: json['faculty'] as String?,
      biometricId: json['biometric_id'] as String?,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'designation': designation,
      'designation_group': designationGroup,
      'faculty': faculty,
      'biometric_id': biometricId,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
