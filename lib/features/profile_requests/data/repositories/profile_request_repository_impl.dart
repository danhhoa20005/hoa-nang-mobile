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
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.profileChangeRequests,
        query: {if (studentId != null && studentId.isNotEmpty) 'studentId': studentId},
        cancellation: cancellation,
      );
      return requireDataList(body).map(ProfileRequestMapper.fromJson).toList(growable: false);
    });
  }

  @override
  Future<Result<ProfileChangeRequest>> createRequest({
    required String studentId,
    required Map<String, Object?> changes,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.profileChangeRequests,
        body: {'studentId': studentId, 'changes': changes},
        cancellation: cancellation,
      );
      return ProfileRequestMapper.fromJson(requireDataMap(body));
    });
  }
}
