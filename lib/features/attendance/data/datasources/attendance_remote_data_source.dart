import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/idempotency_key_generator.dart';
import '../models/attendance_record_model.dart';
import '../models/bulk_attendance_request_model.dart';
import '../models/create_leave_request_model.dart';
import '../models/leave_request_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Điểm danh và Đơn xin nghỉ (`attendance`).
abstract interface class AttendanceRemoteDataSource {
  /// Gọi `GET /api/attendance/student/:studentId`.
  Future<List<AttendanceRecordModel>> getStudentAttendance({
    required String studentId,
    String? startDate,
    String? endDate,
  });

  /// Gọi `GET /api/attendance/class/:classroomId`.
  Future<List<AttendanceRecordModel>> getClassAttendance({
    required String classroomId,
    String? date,
  });

  /// Gọi `POST /api/attendance/bulk`.
  Future<List<AttendanceRecordModel>> submitBulkAttendance(
    BulkAttendanceRequestModel request,
  );

  /// Gọi `PUT /api/attendance/:id`.
  Future<AttendanceRecordModel> updateAttendanceRecord({
    required String recordId,
    required String status,
    String? note,
  });

  /// Gọi `GET /api/attendance/leave-requests`.
  Future<List<LeaveRequestModel>> getLeaveRequests({String? status});

  /// Gọi `POST /api/attendance/leave-requests`.
  Future<LeaveRequestModel> createLeaveRequest(CreateLeaveRequestModel request);
}

/// Triển khai [AttendanceRemoteDataSource] thông qua [ApiClient].
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  const AttendanceRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AttendanceRecordModel>> getStudentAttendance({
    required String studentId,
    String? startDate,
    String? endDate,
  }) async {
    final query = <String, dynamic>{
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
    };
    final data = await _apiClient.get(
      ApiEndpoints.attendanceByStudent(studentId),
      queryParameters: query.isEmpty ? null : query,
    );
    return _extractList(data).map(AttendanceRecordModel.fromJson).toList();
  }

  @override
  Future<List<AttendanceRecordModel>> getClassAttendance({
    required String classroomId,
    String? date,
  }) async {
    final data = await _apiClient.get(
      ApiEndpoints.attendanceByClass(classroomId),
      queryParameters: (date != null && date.isNotEmpty)
          ? {'date': date}
          : null,
    );
    return _extractList(data).map(AttendanceRecordModel.fromJson).toList();
  }

  @override
  Future<List<AttendanceRecordModel>> submitBulkAttendance(
    BulkAttendanceRequestModel request,
  ) async {
    final data = await _apiClient.post(
      ApiEndpoints.bulkAttendance,
      data: request.toJson(),
      idempotencyKey: IdempotencyKeyGenerator.generate(prefix: 'att_bulk'),
    );
    return _extractList(data).map(AttendanceRecordModel.fromJson).toList();
  }

  @override
  Future<AttendanceRecordModel> updateAttendanceRecord({
    required String recordId,
    required String status,
    String? note,
  }) async {
    final data = await _apiClient.put(
      ApiEndpoints.attendanceById(recordId),
      data: <String, dynamic>{
        'status': status,
        if (note != null) 'note': note.trim(),
      },
    );
    return AttendanceRecordModel.fromJson(_extractMap(data));
  }

  @override
  Future<List<LeaveRequestModel>> getLeaveRequests({String? status}) async {
    final data = await _apiClient.get(
      ApiEndpoints.leaveRequests,
      queryParameters: (status != null && status.isNotEmpty)
          ? {'status': status}
          : null,
    );
    return _extractList(data).map(LeaveRequestModel.fromJson).toList();
  }

  @override
  Future<LeaveRequestModel> createLeaveRequest(
    CreateLeaveRequestModel request,
  ) async {
    final data = await _apiClient.post(
      ApiEndpoints.leaveRequests,
      data: request.toJson(),
      idempotencyKey: IdempotencyKeyGenerator.generate(prefix: 'leave'),
    );
    return LeaveRequestModel.fromJson(_extractMap(data));
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    final Object? listCandidate = raw is Map<String, dynamic>
        ? (raw['data'] ??
              raw['records'] ??
              raw['items'] ??
              raw['leaveRequests'])
        : raw;
    if (listCandidate is! List) return const [];
    return listCandidate.whereType<Map<String, dynamic>>().toList();
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final inner = raw['data'] ?? raw['record'] ?? raw['leaveRequest'];
      if (inner is Map<String, dynamic>) return inner;
      return raw;
    }
    throw const AppException(
      code: AppErrorCode.server,
      userMessage: 'Phản hồi dữ liệu điểm danh từ máy chủ không hợp lệ.',
    );
  }
}
