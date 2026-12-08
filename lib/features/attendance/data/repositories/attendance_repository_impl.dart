import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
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
/// SECURITY: không cache dữ liệu điểm danh xuống đĩa; không retry POST/PUT;
/// hỗ trợ hủy chiến dịch ghi theo lô (`AUD-07`) và kiểm tra phạm vi bản ghi trả về.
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
    final targetStudentId = studentId.trim();
    if (targetStudentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_STUDENT_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByStudent(targetStudentId),
        query: {'startDate': startDateKey, 'endDate': endDateKey},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
      for (final r in items) {
        if (r.studentId != targetStudentId) {
          throw const AppException(ForbiddenFailure(code: 'STUDENT_SCOPE_MISMATCH'));
        }
      }
      return items;
    });
  }

  @override
  Future<Result<List<AttendanceRecord>>> getClassAttendance(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) {
    final targetClassroomId = classroomId.trim();
    if (targetClassroomId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_CLASSROOM_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByClass(targetClassroomId),
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
      for (final r in items) {
        if ((r.classroomId.isNotEmpty && r.classroomId != targetClassroomId) || r.dateKey != dateKey) {
          throw const AppException(MalformedResponseFailure(message: 'Class attendance record scope mismatch'));
        }
      }
      return items;
    });
  }

  @override
  Future<Result<List<AttendanceRecord>>> createBulk({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.attendanceBulk,
        body: AttendanceMapper.bulkBody(classroomId, dateKey, changes),
        cancellation: cancellation,
      );
      // NOTE: 200 `{message, data: []}` khi mọi học sinh đã có bản ghi ⇒ danh sách rỗng hợp lệ.
      return requireDataList(body).map(AttendanceMapper.record).toList(growable: false);
    });
  }

  @override
  Future<Result<AttendanceRecord>> update(
    String recordId, {
    required AttendanceStatus status,
    required String note,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.attendance(recordId),
        body: AttendanceMapper.updateBody(status, note),
        cancellation: cancellation,
      );
      return AttendanceMapper.record(requireDataMap(body));
    });
  }
}
