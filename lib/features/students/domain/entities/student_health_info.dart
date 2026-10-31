import 'package:equatable/equatable.dart';

/// Một mục dị ứng của học sinh (`allergies` trong `StudentSchema`).
class StudentAllergyItem extends Equatable {
  const StudentAllergyItem({
    required this.allergen,
    this.severity = 'moderate',
    this.note = '',
  });

  final String allergen;
  final String severity;
  final String note;

  String get severityLabel => switch (severity) {
    'mild' => 'Nhẹ',
    'severe' => 'Nghiêm trọng',
    _ => 'Trung bình',
  };

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Thông tin sức khỏe, bệnh lý và liên hệ khẩn cấp của trẻ (`StudentDetail`).
class StudentHealthInfo extends Equatable {
  const StudentHealthInfo({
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

  bool get hasHealthAlerts =>
      allergies.isNotEmpty ||
      diseaseName.trim().isNotEmpty ||
      diseaseDescription.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    allergies,
    diseaseName,
    diseaseDescription,
    diseaseMedication,
    diseaseNote,
    emergencyContactName,
    emergencyContactPhone,
    emergencyContactRelationship,
  ];
}
