import '../entities/classroom_announcement.dart';
import '../repositories/daily_care_repository.dart';

/// Tác vụ nghiệp vụ lấy danh sách thông báo lớp học.
///
/// Ủy quyền cho [DailyCareRepository.getClassAnnouncements] tới
/// `GET /api/class-communication/announcements`.
class GetClassAnnouncementsUseCase {
  const GetClassAnnouncementsUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi truy vấn danh sách thông báo lớp (lọc theo [classroomId] nếu có).
  Future<List<ClassroomAnnouncement>> call({String? classroomId}) {
    return _repository.getClassAnnouncements(classroomId: classroomId);
  }
}
