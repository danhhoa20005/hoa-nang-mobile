import '../entities/student_daily_report.dart';
import '../repositories/daily_care_repository.dart';

/// Tác vụ nghiệp vụ lấy danh sách sổ chăm sóc hằng ngày của một học sinh.
///
/// Ủy quyền cho [DailyCareRepository.getStudentDailyReports] tới
/// `GET /api/students/:id/daily-reports`.
class GetStudentDailyReportsUseCase {
  const GetStudentDailyReportsUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi truy vấn sổ chăm sóc cá nhân theo [studentId].
  Future<List<StudentDailyReport>> call(String studentId) {
    return _repository.getStudentDailyReports(studentId);
  }
}
