import 'package:equatable/equatable.dart';
import '../entities/student_daily_report.dart';
import '../repositories/daily_care_repository.dart';

/// Tham số đầu vào khi lưu hoặc cập nhật sổ chăm sóc cá nhân của học sinh.
class SaveStudentDailyReportParams extends Equatable {
  const SaveStudentDailyReportParams({
    required this.studentId,
    required this.reportDate,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
  });

  /// Định danh học sinh được ghi sổ chăm sóc.
  final String studentId;

  /// Ngày báo cáo định dạng `YYYY-MM-DD` (không được là ngày tương lai).
  final String reportDate;

  /// Nhận xét hoạt động trong ngày.
  final String activities;

  /// Nhận xét bữa ăn trong ngày.
  final String meals;

  /// Nhận xét giấc ngủ trong ngày.
  final String sleep;

  /// Nhận xét tình trạng sức khỏe trong ngày.
  final String health;

  @override
  List<Object?> get props => [
    studentId,
    reportDate,
    activities,
    meals,
    sleep,
    health,
  ];
}

/// Tác vụ nghiệp vụ ghi nhận hoặc cập nhật sổ chăm sóc cá nhân của học sinh.
///
/// Ủy quyền cho [DailyCareRepository.saveStudentDailyReport] tới
/// `PUT /api/students/:id/daily-reports`.
class SaveStudentDailyReportUseCase {
  const SaveStudentDailyReportUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi lưu báo cáo chăm sóc cá nhân theo [params].
  Future<StudentDailyReport> call(SaveStudentDailyReportParams params) {
    return _repository.saveStudentDailyReport(
      studentId: params.studentId,
      reportDate: params.reportDate,
      activities: params.activities,
      meals: params.meals,
      sleep: params.sleep,
      health: params.health,
    );
  }
}
