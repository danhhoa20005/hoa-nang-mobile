import 'package:equatable/equatable.dart';

/// Cảnh báo dị ứng / bệnh lý dinh dưỡng của một học sinh trong lớp.
class StudentDietaryAlertItem extends Equatable {
  const StudentDietaryAlertItem({
    required this.studentId,
    required this.studentName,
    this.allergens = const [],
    this.medicalNote = '',
    this.medicalReviewRequired = false,
  });

  final String studentId;
  final String studentName;
  final List<String> allergens;
  final String medicalNote;
  final bool medicalReviewRequired;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    allergens,
    medicalNote,
    medicalReviewRequired,
  ];
}

/// Tổng hợp cảnh báo dị ứng dinh dưỡng theo lớp (`GET /api/nutrition/classrooms/:id/dietary-alerts`).
class ClassroomDietaryAlert extends Equatable {
  const ClassroomDietaryAlert({
    required this.classroomId,
    required this.className,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomId;
  final String className;
  final List<String> blockedAllergens;
  final List<StudentDietaryAlertItem> alerts;

  bool get hasAlerts => alerts.isNotEmpty || blockedAllergens.isNotEmpty;

  @override
  List<Object?> get props => [classroomId, className, blockedAllergens, alerts];
}
