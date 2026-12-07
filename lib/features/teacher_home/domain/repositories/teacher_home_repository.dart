import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/teacher_home_entities.dart';

/// Kho dữ liệu dashboard tổng hợp riêng cho màn hình Hôm nay của giáo viên.
abstract interface class TeacherHomeRepository {
  Future<Result<int>> getUnreadNotificationCount({Cancellation? cancellation});

  Future<Result<ClassOverview>> getClassOverview(String classroomId, {Cancellation? cancellation});

  /// Dựng tổng quan chuyên cần trực tiếp từ `/attendance/class/:id` (kèm `/students` nếu
  /// [canReadStudents] bật) để phân hệ điểm danh hoạt động độc lập khi `reports=OFF` (`T-02`).
  Future<Result<ClassOverview>> getAttendanceClassOverview(
    String classroomId, {
    required String dateKey,
    bool canReadStudents = true,
    int? fallbackStudentCount,
    String className = '',
    Cancellation? cancellation,
  });

  Future<Result<TodayCareOverview>> getTodayCareOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  });

  Future<Result<PickupOverview>> getPickupOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  });

  Future<Result<List<PendingLeaveItem>>> getPendingLeaves(String classroomId, {Cancellation? cancellation});

  Future<Result<DietaryAlertsOverview>> getDietaryAlerts(String classroomId, {Cancellation? cancellation});

  Future<Result<List<OperationalAlert>>> getOperationalAlerts({Cancellation? cancellation});
}
