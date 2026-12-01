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
