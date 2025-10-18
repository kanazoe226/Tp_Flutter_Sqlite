class Course {
  final int? id;
  final String name;
  final String? description;
  final int teacherId;
  final String? teacherFirstName;
  final String? teacherLastName;
  final String? teacherEmail; // Nouveau champ
  final String? teacherPhone; // Nouveau champ

  Course({
    required this.id,
    required this.name,
    this.description,
    required this.teacherId,
    this.teacherFirstName,
    this.teacherLastName,
    this.teacherEmail,
    this.teacherPhone,
  });

  String get teacherFullName =>
      teacherFirstName != null && teacherLastName != null
          ? '$teacherFirstName $teacherLastName'
          : 'Non assigné';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'teacherId': teacherId,
      'teacherFirstName': teacherFirstName,
      'teacherLastName': teacherLastName,
      'teacherEmail': teacherEmail,
      'teacherPhone': teacherPhone,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      teacherId: map['teacherId'] as int,
      teacherFirstName: map['firstName'] as String?,
      teacherLastName: map['lastName'] as String?,
      teacherEmail: map['email'] as String?,
      teacherPhone: map['phone'] as String?,
    );
  }
}