import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/teacher_home_entities.dart';

/// Kho dữ liệu dashboard tổng hợp riêng cho màn hình Hôm nay của giáo viên.
abstract interface class TeacherHomeRepository {
  Future<Result<int>> getUnreadNotificationCount({Cancellation? cancellation});

  Future<Result<ClassOverview>> getClassOverview(String classroomId, {Cancellation? cancellation});

  Future<Result<PickupOverview>> getPickupOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  });

  Future<Result<List<PendingLeaveItem>>> getPendingLeaves(String classroomId, {Cancellation? cancellation});

  Future<Result<DietaryAlertsOverview>> getDietaryAlerts(String classroomId, {Cancellation? cancellation});

  Future<Result<List<OperationalAlert>>> getOperationalAlerts({Cancellation? cancellation});
}
