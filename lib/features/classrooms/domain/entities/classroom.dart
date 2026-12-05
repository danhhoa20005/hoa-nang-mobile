import 'package:equatable/equatable.dart';

/// Lớp học được phân công cho giáo viên.
class Classroom extends Equatable {
  const Classroom({
    required this.id,
    required this.name,
    this.fullName = '',
    this.ageGroup = '',
    this.campus = '',
    this.schoolYear = '',
    this.studentCount = 0,
  });

  final String id;
  final String name;
  final String fullName;
  final String ageGroup;
  final String campus;
  final String schoolYear;
  final int studentCount;

  @override
  List<Object?> get props => [id, name, fullName, ageGroup, campus, schoolYear, studentCount];
}

/// Cờ cảnh báo dị ứng / lưu ý y tế tóm tắt của học sinh trong lớp (`GET /nutrition/classrooms/:id/dietary-alerts`).
class ClassroomStudentDietFlag extends Equatable {
  const ClassroomStudentDietFlag({this.allergensSummary = '', this.hasMedicalNote = false});

  final String allergensSummary;
  final bool hasMedicalNote;

  bool get hasAllergens => allergensSummary.trim().isNotEmpty;

  bool get hasAlert => hasAllergens || hasMedicalNote;

  @override
  List<Object?> get props => [allergensSummary, hasMedicalNote];
}
