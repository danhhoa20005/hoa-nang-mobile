import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/parent_home_entities.dart';

/// Repository dashboard riêng của `parent_home` để không phụ thuộc feature khác.
///
/// NOTE: Mỗi section là một lời gọi độc lập để lỗi ở một phân hệ (ví dụ học phí
/// hoặc dinh dưỡng) không làm hỏng toàn bộ trang chủ phụ huynh.
abstract interface class ParentHomeRepository {
  Future<Result<int>> getUnreadNotifications({Cancellation? cancellation});

  Future<Result<TodayAttendance?>> getTodayAttendance({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  });

  Future<Result<TodayPersonalCare?>> getTodayPersonalCare({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  });

  Future<Result<TodayClassCare?>> getTodayClassCare({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  });

  Future<Result<TodayPickupStatus?>> getTodayPickup({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  });

  Future<Result<TodayCareSummary?>> getTodayCareReport({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  });

  Future<Result<TodayMenuSummary?>> getTodayMenu({
    String? classroomId,
    required DateTime today,
    Cancellation? cancellation,
  });

  Future<Result<TuitionDueSummary>> getTuitionDue({required String studentId, Cancellation? cancellation});

  Future<Result<List<HomeAnnouncementItem>>> getRecentAnnouncements({
    String? classroomId,
    int limit = 2,
    Cancellation? cancellation,
  });
}
