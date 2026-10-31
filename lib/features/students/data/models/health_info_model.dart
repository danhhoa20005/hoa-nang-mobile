import '../../domain/entities/student_health_info.dart';

/// Mô hình dữ liệu ánh xạ thông tin dị ứng, bệnh lý và liên hệ khẩn cấp.
class HealthInfoModel {
  const HealthInfoModel({
    this.allergies = const [],
    this.diseaseName = '',
    this.diseaseDescription = '',
    this.diseaseMedication = '',
    this.diseaseNote = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.emergencyContactRelationship = '',
  });

  final List<StudentAllergyItem> allergies;
  final String diseaseName;
  final String diseaseDescription;
  final String diseaseMedication;
  final String diseaseNote;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactRelationship;

  factory HealthInfoModel.fromStudentJson(Map<String, dynamic> json) {
    final parsedAllergies = <StudentAllergyItem>[];
    final rawAllergies = json['allergies'];
    if (rawAllergies is List) {
      for (final item in rawAllergies) {
        if (item is Map<String, dynamic>) {
          final allergen = (item['allergen'] ?? '').toString().trim();
          if (allergen.isNotEmpty) {
            parsedAllergies.add(
              StudentAllergyItem(
                allergen: allergen,
                severity: (item['severity'] ?? 'moderate').toString(),
                note: (item['note'] ?? '').toString(),
              ),
            );
          }
        }
      }
    }

    final disease = json['disease'] is Map<String, dynamic>
        ? json['disease'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final emergency = json['emergencyContact'] is Map<String, dynamic>
        ? json['emergencyContact'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return HealthInfoModel(
      allergies: parsedAllergies,
      diseaseName: (disease['name'] ?? '').toString(),
      diseaseDescription: (disease['description'] ?? '').toString(),
      diseaseMedication: (disease['medication'] ?? '').toString(),
      diseaseNote: (disease['note'] ?? '').toString(),
      emergencyContactName: (emergency['name'] ?? '').toString(),
      emergencyContactPhone: (emergency['phone'] ?? '').toString(),
      emergencyContactRelationship: (emergency['relationship'] ?? '')
          .toString(),
    );
  }

  StudentHealthInfo toEntity() {
    return StudentHealthInfo(
      allergies: allergies,
      diseaseName: diseaseName,
      diseaseDescription: diseaseDescription,
      diseaseMedication: diseaseMedication,
      diseaseNote: diseaseNote,
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      emergencyContactRelationship: emergencyContactRelationship,
    );
  }
}
