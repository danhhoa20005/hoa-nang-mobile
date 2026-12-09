import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/profile_change_request.dart';
import '../../domain/repositories/profile_request_repository.dart';
import '../mappers/profile_request_mapper.dart';

/// Triển khai [ProfileRequestRepository] gọi `/student-profile-change-requests`.
class ProfileRequestRepositoryImpl implements ProfileRequestRepository {
  const ProfileRequestRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<ProfileChangeRequest>>> getRequests({String? studentId, Cancellation? cancellation}) {
    final targetId = studentId?.trim();
    if (studentId != null && (targetId == null || targetId.isEmpty)) {
      return Future.value(const Result.failure(ValidationFailure(code: 'INVALID_STUDENT_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.profileChangeRequests,
        query: {if (targetId != null && targetId.isNotEmpty) 'studentId': targetId},
        cancellation: cancellation,
      );
      final items = requireStrictDataList(body).map(ProfileRequestMapper.fromJson).toList(growable: false);
      if (targetId != null && items.any((item) => item.studentId != targetId)) {
        throw const AppException(ForbiddenFailure(code: 'STUDENT_SCOPE_MISMATCH'));
      }
      return items;
    });
  }

  @override
  Future<Result<ProfileChangeRequest>> createRequest({
    required String studentId,
    required Map<String, Object?> changes,
    Cancellation? cancellation,
  }) {
    final targetId = studentId.trim();
    if (targetId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'INVALID_STUDENT_ID')));
    }
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.profileChangeRequests,
        body: {'studentId': targetId, 'changes': changes},
        cancellation: cancellation,
      );
      final created = ProfileRequestMapper.fromJson(requireDataMap(body));
      if (created.studentId.isNotEmpty && created.studentId != targetId) {
        throw const AppException(ForbiddenFailure(code: 'STUDENT_SCOPE_MISMATCH'));
      }
      return created;
    });
  }
}
