import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/announcement.dart';

/// Truy cập `/class-communication/announcements`.
abstract interface class AnnouncementsRepository {
  Future<Result<List<Announcement>>> getAnnouncements({String? classroomId, Cancellation? cancellation});

  Future<Result<Announcement>> createAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  });

  /// Tải tập hợp các ngày `yyyy-MM-dd` đã có báo cáo Sổ bé trong lớp (`GET /class-communication/care-reports`).
  Future<Result<Set<String>>> getCareReportDateKeys({required String classroomId, Cancellation? cancellation});
}
