import 'package:equatable/equatable.dart';
import '../entities/classroom_announcement.dart';
import '../repositories/daily_care_repository.dart';

/// Tham số đầu vào khi giáo viên tạo mới thông báo lớp học.
class CreateClassAnnouncementParams extends Equatable {
  const CreateClassAnnouncementParams({
    required this.classroomId,
    required this.title,
    required this.content,
  });

  /// Định danh lớp học nhận thông báo.
  final String classroomId;

  /// Tiêu đề thông báo (tối đa 160 ký tự).
  final String title;

  /// Nội dung thông báo (tối đa 2000 ký tự).
  final String content;

  @override
  List<Object?> get props => [classroomId, title, content];
}

/// Tác vụ nghiệp vụ tạo mới thông báo lớp học.
///
/// Ủy quyền cho [DailyCareRepository.createClassAnnouncement] tới
/// `POST /api/class-communication/announcements`.
class CreateClassAnnouncementUseCase {
  const CreateClassAnnouncementUseCase(this._repository);

  final DailyCareRepository _repository;

  /// Thực thi tạo thông báo lớp theo [params].
  Future<ClassroomAnnouncement> call(CreateClassAnnouncementParams params) {
    return _repository.createClassAnnouncement(
      classroomId: params.classroomId,
      title: params.title,
      content: params.content,
    );
  }
}
