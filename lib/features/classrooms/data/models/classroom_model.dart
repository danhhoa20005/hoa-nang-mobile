import '../../domain/entities/classroom.dart';

/// Mô hình dữ liệu ánh xạ JSON từ `/api/classrooms` sang [Classroom].
class ClassroomModel {
  const ClassroomModel({
    required this.id,
    required this.name,
    required this.schoolYear,
    required this.ageGroup,
    required this.maxSize,
    required this.currentStudents,
    this.fullName = '',
    this.subject = '',
    this.status = 'active',
    this.homeroomTeacherId,
  });

  final String id;
  final String name;
  final String fullName;
  final String schoolYear;
  final String ageGroup;
  final int maxSize;
  final int currentStudents;
  final String subject;
  final String status;
  final String? homeroomTeacherId;

  factory ClassroomModel.fromJson(Map<String, dynamic> json) {
    final statistics = json['statistics'] is Map<String, dynamic>
        ? json['statistics'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawAge = (json['ageGroup'] ?? json['grade'] ?? '').toString().trim();

    return ClassroomModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString().trim(),
      fullName: (json['fullName'] ?? '').toString().trim(),
      schoolYear: (json['schoolYear'] ?? '').toString(),
      ageGroup: rawAge.isEmpty ? '3-5 tuổi' : rawAge,
      maxSize: (json['maxSize'] as num?)?.toInt() ?? 25,
      currentStudents: (statistics['currentStudents'] as num?)?.toInt() ?? 0,
      subject: (json['subject'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
      homeroomTeacherId: json['homeroomTeacherId']?.toString(),
    );
  }

  Classroom toEntity() {
    return Classroom(
      id: id,
      name: name,
      fullName: fullName,
      schoolYear: schoolYear,
      ageGroup: ageGroup,
      maxSize: maxSize,
      currentStudents: currentStudents,
      subject: subject,
      status: status,
      homeroomTeacherId: homeroomTeacherId,
    );
  }
}
