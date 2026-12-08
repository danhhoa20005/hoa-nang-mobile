import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../../domain/repositories/parent_home_repository.dart';
import '../mappers/parent_home_mapper.dart';

class ParentHomeRepositoryImpl implements ParentHomeRepository {
  const ParentHomeRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<int>> getUnreadNotifications({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.notifications, query: {'limit': 1}, cancellation: cancellation);
      return ParentHomeMapper.unreadCount(body);
    });
  }

  @override
  Future<Result<TodayAttendance?>> getTodayAttendance({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) {
    final trimmedStudentId = studentId.trim();
    if (trimmedStudentId.isEmpty) return Future.value(const Result.success(null));
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByStudent(trimmedStudentId),
        query: {'startDate': todayKey, 'endDate': todayKey},
        cancellation: cancellation,
      );
      return ParentHomeMapper.todayAttendance(requireDataList(body), todayKey, studentId: trimmedStudentId);
    });
  }

  @override
  Future<Result<TodayPersonalCare?>> getTodayPersonalCare({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) {
    final trimmedStudentId = studentId.trim();
    if (trimmedStudentId.isEmpty) return Future.value(const Result.success(null));
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.studentDailyReports(trimmedStudentId), cancellation: cancellation);
      return ParentHomeMapper.todayPersonalCare(requireDataList(body), studentId: trimmedStudentId, todayKey: todayKey);
    });
  }

  @override
  Future<Result<TodayClassCare?>> getTodayClassCare({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  }) {
    // NOTE: Nếu học sinh chưa được xếp lớp thì không gửi classroomId rỗng lên server (400, P01-C).
    final trimmedClassId = classroomId?.trim();
    if (trimmedClassId == null || trimmedClassId.isEmpty) return Future.value(const Result.success(null));
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.careReports,
        query: {'classroomId': trimmedClassId},
        cancellation: cancellation,
      );
      return ParentHomeMapper.todayClassCare(
        requireDataList(body),
        studentId: studentId,
        classroomId: trimmedClassId,
        todayKey: todayKey,
      );
    });
  }

  @override
  Future<Result<TodayPickupStatus?>> getTodayPickup({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) {
    final trimmedStudentId = studentId.trim();
    if (trimmedStudentId.isEmpty || todayKey.trim().isEmpty) return Future.value(const Result.success(null));
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickups,
        query: {'studentId': trimmedStudentId, 'pickupDate': todayKey},
        cancellation: cancellation,
      );
      return ParentHomeMapper.todayPickup(requireDataList(body), studentId: trimmedStudentId, todayKey: todayKey);
    });
  }

  @override
  Future<Result<TodayCareSummary?>> getTodayCareReport({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  }) {
    // NOTE: Nếu học sinh chưa được xếp lớp thì không gửi classroomId rỗng lên server (400).
    if (classroomId == null || classroomId.isEmpty) return Future.value(const Result.success(null));
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.careReports,
        query: {'classroomId': classroomId},
        cancellation: cancellation,
      );
      return ParentHomeMapper.todayCareReport(requireDataList(body), studentId: studentId, todayKey: todayKey);
    });
  }

  @override
  Future<Result<TodayMenuSummary?>> getTodayMenu({
    String? classroomId,
    required DateTime today,
    Cancellation? cancellation,
  }) {
    final trimmedClassId = classroomId?.trim();
    if (trimmedClassId == null || trimmedClassId.isEmpty) {
      return Future.value(const Result.success(null));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.menus,
        query: {'classroomId': trimmedClassId},
        cancellation: cancellation,
      );
      return ParentHomeMapper.todayMenu(requireDataList(body), classroomId: trimmedClassId, today: today);
    });
  }

  @override
  Future<Result<TuitionDueSummary>> getTuitionDue({required String studentId, Cancellation? cancellation}) {
    final trimmedStudentId = studentId.trim();
    if (trimmedStudentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.tuitionByStudent(trimmedStudentId), cancellation: cancellation);
      return ParentHomeMapper.tuitionDue(requireDataList(body), studentId: trimmedStudentId);
    });
  }

  @override
  Future<Result<List<HomeAnnouncementItem>>> getRecentAnnouncements({
    String? classroomId,
    int limit = 2,
    Cancellation? cancellation,
  }) {
    final trimmedClassId = classroomId?.trim();
    if (trimmedClassId == null || trimmedClassId.isEmpty) {
      return Future.value(const Result.success(<HomeAnnouncementItem>[]));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.announcements,
        query: {'classroomId': trimmedClassId},
        cancellation: cancellation,
      );
      return ParentHomeMapper.announcements(requireDataList(body), limit: limit);
    });
  }
}
