import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/personal_profile_entities.dart';

/// Hợp đồng truy cập hồ sơ cá nhân (`GET/PUT /auth/me/profile`).
abstract interface class PersonalProfileRepository {
  Future<Result<PersonalProfile>> getMyProfile({Cancellation? cancellation});

  Future<Result<PersonalProfile>> updateMyProfile(UpdatePersonalProfileInput input);
}
