import 'package:equatable/equatable.dart';
import '../entities/class_care_report.dart';
import '../repositories/daily_care_repository.dart';

/// Tham số đầu vào khi lưu hoặc cập nhật sổ chăm sóc chung của cả lớp.
class SaveClassCareReportParams extends Equatable {
  const SaveClassCareReportParams({
    required this.classroomId,
    required this.reportDate,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.studentNotes = const [],
  });

  /// Định danh lớp học được báo cáo.
  final String classroomId;

  /// Ngày báo cáo định dạng `YYYY-MM-DD`.
  final String reportDate;

  /// Nhận xét hoạt động chung của lớp.
  final String activities;

  /// Nhận xét bữa ăn chung của lớp.
  final String meals;

  /// Nhận xét giấc ngủ chung của lớp.
  final String sleep;

  /// Nhận xét sức khỏe chung của lớp.
  final String health;

  /// Danh sách lưu ý riêng theo từng học sinh.
  final List<StudentPrivateNote> studentNotes;

  @override
  List<Object?> get props => [
    classroomId,
    reportDate,
    activities,
    meals,
    sleep,
    health,
    studentNotes,
  ];
}

/// Tác vụ nghiệp vụ lưu hoặc cập nhật sổ chăm sóc lớp học kèm ghi chú riêng từng trẻ.
///
/// Ủy quyền cho [DailyCareRepository.saveClassCareReport] tới
/// `PUT /api/class-communication/care-reports`.
class SaveClassCareReportUseCase {
  const SaveClassCareReportUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi lưu sổ chăm sóc lớp theo [params].
  Future<ClassCareReport> call(SaveClassCareReportParams params) {
    return _repository.saveClassCareReport(
      classroomId: params.classroomId,
      reportDate: params.reportDate,
      activities: params.activities,
      meals: params.meals,
      sleep: params.sleep,
      health: params.health,
      studentNotes: params.studentNotes,
    );
  }
}
