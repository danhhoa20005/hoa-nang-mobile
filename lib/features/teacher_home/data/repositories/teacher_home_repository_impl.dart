import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../domain/repositories/teacher_home_repository.dart';
import '../mappers/teacher_home_mapper.dart';

/// Triển khai [TeacherHomeRepository] gọi các endpoint độc lập cho từng khối.
///
/// SECURITY: Không cache dữ liệu lớp/sức khỏe xuống đĩa; mọi request nhận
/// [Cancellation] để hủy ngay khi đổi lớp hoặc đăng xuất.
class TeacherHomeRepositoryImpl implements TeacherHomeRepository {
  const TeacherHomeRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<int>> getUnreadNotificationCount({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.notifications, query: {'limit': 1}, cancellation: cancellation);
      return TeacherHomeMapper.unreadCount(body);
    });
  }

  @override
  Future<Result<ClassOverview>> getClassOverview(String classroomId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.classReport(classroomId), cancellation: cancellation);
      return TeacherHomeMapper.classOverview(requireDataMap(body));
    });
  }

  @override
  Future<Result<PickupOverview>> getPickupOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickupRoster(classroomId),
        query: {'pickupDate': dateKey},
        cancellation: cancellation,
      );
      return TeacherHomeMapper.pickupOverview(requireDataMap(body));
    });
  }

  @override
  Future<Result<List<PendingLeaveItem>>> getPendingLeaves(String classroomId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.leaveRequests,
        query: {'status': 'pending'},
        cancellation: cancellation,
      );
      return TeacherHomeMapper.pendingLeaves(requireDataList(body), classroomId: classroomId);
    });
  }

  @override
  Future<Result<DietaryAlertsOverview>> getDietaryAlerts(String classroomId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.dietaryAlerts(classroomId), cancellation: cancellation);
      return TeacherHomeMapper.dietaryAlerts(requireMap(body));
    });
  }

  @override
  Future<Result<List<OperationalAlert>>> getOperationalAlerts({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.dashboard, cancellation: cancellation);
      return TeacherHomeMapper.operationalAlerts(requireDataMap(body));
    });
  }
}
