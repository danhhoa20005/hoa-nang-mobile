import '../../domain/entities/student_detail.dart';
import 'authorized_picker_model.dart';
import 'health_info_model.dart';
import 'student_summary_model.dart';

/// Mô hình dữ liệu ánh xạ JSON chi tiết học sinh (`GET /api/students/:id` - `mode = 'detail'`).
class StudentDetailModel {
  const StudentDetailModel({
    required this.summary,
    this.schoolYear = '',
    this.address = '',
    this.nationality = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.notes = '',
    required this.healthInfo,
    this.authorizedPickers = const [],
  });

  final StudentSummaryModel summary;
  final String schoolYear;
  final String address;
  final String nationality;
  final String ethnicity;
  final String birthPlace;
  final String notes;
  final HealthInfoModel healthInfo;
  final List<AuthorizedPickerModel> authorizedPickers;

  factory StudentDetailModel.fromJson(Map<String, dynamic> json) {
    final rawPickers = json['authorizedPickers'];
    final pickers = <AuthorizedPickerModel>[];
    if (rawPickers is List) {
      for (final item in rawPickers) {
        if (item is Map<String, dynamic>) {
          pickers.add(AuthorizedPickerModel.fromJson(item));
        }
      }
    }

    return StudentDetailModel(
      summary: StudentSummaryModel.fromJson(json),
      schoolYear: (json['schoolYear'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      nationality: (json['nationality'] ?? '').toString(),
      ethnicity: (json['ethnicity'] ?? '').toString(),
      birthPlace: (json['birthPlace'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      healthInfo: HealthInfoModel.fromStudentJson(json),
      authorizedPickers: pickers,
    );
  }

  StudentDetail toEntity() {
    return StudentDetail(
      summary: summary.toEntity(),
      schoolYear: schoolYear,
      address: address,
      nationality: nationality,
      ethnicity: ethnicity,
      birthPlace: birthPlace,
      notes: notes,
      healthInfo: healthInfo.toEntity(),
      authorizedPickers: authorizedPickers
          .map((picker) => picker.toEntity())
          .toList(),
    );
  }
}
