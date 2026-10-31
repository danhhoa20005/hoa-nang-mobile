import '../../domain/entities/classroom_dietary_alert.dart';

/// Mô hình dữ liệu Cảnh báo dị ứng lớp học (`GET /api/nutrition/classrooms/:id/dietary-alerts`).
class ClassroomDietaryAlertModel {
  const ClassroomDietaryAlertModel({
    required this.classroomId,
    required this.className,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomId;
  final String className;
  final List<String> blockedAllergens;
  final List<StudentDietaryAlertItem> alerts;

  static StudentDietaryAlertItem _parseAlert(Map<String, dynamic> json) {
    final rawAllergies = json['allergies'];
    final allergens = rawAllergies is List
        ? rawAllergies
              .whereType<Map<String, dynamic>>()
              .map((e) => (e['allergen'] ?? '').toString().trim())
              .where((s) => s.isNotEmpty)
              .toList()
        : const <String>[];

    return StudentDietaryAlertItem(
      studentId: (json['studentId'] ?? json['_id'] ?? '').toString(),
      studentName: (json['studentName'] ?? 'Học sinh').toString(),
      allergens: allergens,
      medicalNote: (json['medicalNote'] ?? '').toString(),
      medicalReviewRequired: json['medicalReviewRequired'] == true,
    );
  }

  factory ClassroomDietaryAlertModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackClassroomId = '',
  }) {
    final rawBlocked = json['blockedAllergens'];
    final blocked = rawBlocked is List
        ? rawBlocked
              .map((e) => e.toString().trim())
              .where((s) => s.isNotEmpty)
              .toList()
        : const <String>[];

    final rawAlerts = json['alerts'];
    final alerts = rawAlerts is List
        ? rawAlerts.whereType<Map<String, dynamic>>().map(_parseAlert).toList()
        : const <StudentDietaryAlertItem>[];

    return ClassroomDietaryAlertModel(
      classroomId: (json['classroomId'] ?? fallbackClassroomId).toString(),
      className: (json['className'] ?? json['classroomName'] ?? 'Lớp học')
          .toString(),
      blockedAllergens: blocked,
      alerts: alerts,
    );
  }

  ClassroomDietaryAlert toEntity() => ClassroomDietaryAlert(
    classroomId: classroomId,
    className: className,
    blockedAllergens: blockedAllergens,
    alerts: alerts,
  );
}
