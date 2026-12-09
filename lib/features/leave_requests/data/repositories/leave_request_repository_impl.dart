import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_request_repository.dart';
import '../mappers/leave_request_mapper.dart';

class LeaveRequestRepositoryImpl implements LeaveRequestRepository {
  const LeaveRequestRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<LeaveRequest>>> getLeaveRequests({String? status, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.leaveRequests, query: {'status': status}, cancellation: cancellation);
      return requireDataList(body).map(LeaveRequestMapper.fromJson).toList(growable: false);
    });
  }

  @override
  Future<Result<LeaveRequest>> submitLeaveRequest(LeaveRequestDraft draft) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.leaveRequests, body: LeaveRequestMapper.toJson(draft));
      return LeaveRequestMapper.fromJson(requireDataMap(body));
    });
  }

  @override
  Future<Result<void>> cancelLeaveRequest(String id) {
    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'INVALID_LEAVE_ID')));
    }
    return guardResult(() async {
      await _client.patch(ApiEndpoints.leaveRequestCancel(cleanId));
    });
  }

  @override
  Future<Result<Map<String, String>>> getClassAttendanceStatuses({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  }) {
    final cleanClassroomId = classroomId.trim();
    if (cleanClassroomId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'INVALID_CLASSROOM_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceByClass(cleanClassroomId),
        query: {'date': dateKey},
        cancellation: cancellation,
      );
      final rows = requireStrictDataList(body);
      final statuses = <String, String>{};
      for (final row in rows) {
        final studentId = row.id('studentId') ?? '';
        final status = row.strOr('status').trim();
        if (studentId.isNotEmpty && status.isNotEmpty) {
          statuses[studentId] = status;
        }
      }
      return statuses;
    });
  }
}
