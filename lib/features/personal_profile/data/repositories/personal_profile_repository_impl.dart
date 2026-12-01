import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/personal_profile_entities.dart';
import '../../domain/repositories/personal_profile_repository.dart';
import '../mappers/personal_profile_mapper.dart';

/// Triển khai [PersonalProfileRepository] qua `/auth/me/profile`.
///
/// SECURITY: Không lưu hồ sơ cá nhân/CCCD/lương xuống đĩa; không tự động retry mutation.
class PersonalProfileRepositoryImpl implements PersonalProfileRepository {
  const PersonalProfileRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<PersonalProfile>> getMyProfile({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.meProfile, cancellation: cancellation);
      return PersonalProfileMapper.fromData(requireDataMap(body));
    });
  }

  @override
  Future<Result<PersonalProfile>> updateMyProfile(UpdatePersonalProfileInput input) {
    return guardResult(() async {
      final body = await _client.put(ApiEndpoints.meProfile, body: PersonalProfileMapper.toUpdateBody(input));
      return PersonalProfileMapper.fromData(requireDataMap(body));
    });
  }
}
