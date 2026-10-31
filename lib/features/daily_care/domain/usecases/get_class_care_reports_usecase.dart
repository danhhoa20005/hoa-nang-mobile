import '../entities/class_care_report.dart';
import '../repositories/daily_care_repository.dart';

/// Tác vụ nghiệp vụ lấy danh sách sổ chăm sóc chung của lớp học.
///
/// Ủy quyền cho [DailyCareRepository.getClassCareReports] tới
/// `GET /api/class-communication/care-reports`.
class GetClassCareReportsUseCase {
  const GetClassCareReportsUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi truy vấn sổ chăm sóc lớp (lọc theo [classroomId] nếu có).
  Future<List<ClassCareReport>> call({String? classroomId}) {
    return _repository.getClassCareReports(classroomId: classroomId);
  }
}
