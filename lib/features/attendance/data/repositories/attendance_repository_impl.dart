import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../mappers/attendance_mapper.dart';

/// Triển khai [AttendanceRepository] qua `/attendance/*`.
///
/// SECURITY: không cache dữ liệu điểm danh xuống đĩa; không retry POST/PUT.
class AttendanceRepositoryImpl implements AttendanceRepository {
  const AttendanceRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<AttendanceRecord>>> getStudentAttendance(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByStudent(studentId),
        query: {'startDate': startDateKey, 'endDate': endDateKey},
        cancellation: cancellation,
      );
      return requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
    });
  }

  @override
  Future<Result<List<AttendanceRecord>>> getClassAttendance(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByClass(classroomId),
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      return requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
    });
  }

  @override
  Future<Result<List<AttendanceRecord>>> createBulk({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.attendanceBulk,
        body: AttendanceMapper.bulkBody(classroomId, dateKey, changes),
      );
      // NOTE: 200 `{message, data: []}` khi mọi học sinh đã có bản ghi ⇒ danh sách rỗng hợp lệ.
      return requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
    });
  }

  @override
  Future<Result<AttendanceRecord>> update(String recordId, {required AttendanceStatus status, required String note}) {
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.attendance(recordId),
        body: AttendanceMapper.updateBody(status, note),
      );
      return AttendanceMapper.record(requireDataMap(body));
    });
  }
}
