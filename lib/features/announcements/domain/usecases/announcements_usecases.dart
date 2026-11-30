import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/announcement.dart';
import '../repositories/announcements_repository.dart';

/// Giới hạn độ dài thông báo lớp theo backend (`classroomCommunicationController.createAnnouncement`).
abstract final class AnnouncementRules {
  static const int maxTitle = 160;
  static const int maxContent = 2000;

  static bool isValidTitle(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxTitle;
  }

  static bool isValidContent(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxContent;
  }
}

class GetAnnouncements {
  const GetAnnouncements(this._repo);
  final AnnouncementsRepository _repo;

  Future<Result<List<Announcement>>> call({String? classroomId, Cancellation? cancellation}) =>
      _repo.getAnnouncements(classroomId: classroomId, cancellation: cancellation);
}

class CreateAnnouncement {
  const CreateAnnouncement(this._repo);
  final AnnouncementsRepository _repo;

  Future<Result<Announcement>> call({required String classroomId, required String title, required String content}) =>
      _repo.createAnnouncement(classroomId: classroomId, title: title.trim(), content: content.trim());
}
