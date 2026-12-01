import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/repositories/pickup_repository.dart';
import '../mappers/pickup_mapper.dart';
import '../mappers/pickup_otp_mapper.dart';

/// Triển khai [PickupRepository] qua REST.
///
/// SECURITY: không cache danh sách đón trả xuống đĩa; không retry mutation.
class PickupRepositoryImpl implements PickupRepository {
  const PickupRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<PickupRecord>>> getPickups({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickups,
        query: {'studentId': studentId, if (pickupDate != null && pickupDate.isNotEmpty) 'pickupDate': pickupDate},
        cancellation: cancellation,
      );
      return requireDataList(body).map(PickupMapper.record).toList(growable: false);
    });
  }

  @override
  Future<Result<PickupRecord>> createPickup(CreatePickupParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickups, body: PickupMapper.createBody(params));
      return PickupMapper.record(requireDataMap(body));
    });
  }

  @override
  Future<Result<String?>> cancelPickup({required String pickupId, required String reason}) {
    return guardResult(() async {
      final body = await _client.patch(ApiEndpoints.pickupCancel(pickupId), body: {'reason': reason});
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<PickupClassRoster>> getClassRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickupRoster(classroomId),
        query: {'pickupDate': pickupDate},
        cancellation: cancellation,
      );
      return PickupMapper.classRoster(requireDataMap(body), fallbackClassroomId: classroomId);
    });
  }

  @override
  Future<Result<String?>> confirmPickup(ConfirmPickupParams params) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.pickupConfirm(params.pickupId),
        body: PickupMapper.confirmBody(params),
      );
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<String?>> directHandover(DirectHandoverParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.directHandover, body: PickupMapper.directHandoverBody(params));
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<String?>> undoHandover({required String pickupId, required String reason}) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupUndo(pickupId), body: {'reason': reason});
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<PickupStudentSearchPage>> searchStudents({
    required String search,
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      // NOTE: Khoa `guardController.searchStudents` dùng query `search` (KHÔNG phải `q`).
      final body = await _client.get(
        ApiEndpoints.pickupStudentsSearch,
        query: {'search': search, 'page': page},
        cancellation: cancellation,
      );
      return PickupOtpMapper.searchPage(requireMap(body));
    });
  }

  @override
  Future<Result<PickupOtpChallenge>> requestPickupOtp(RequestPickupOtpParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupOtp, body: PickupOtpMapper.requestOtpBody(params));
      return PickupOtpMapper.challenge(requireMap(body));
    });
  }

  @override
  Future<Result<PickupRecord>> verifyPickupOtp({required String challengeId, required String otp}) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupOtpVerify(challengeId), body: {'otp': otp});
      return PickupMapper.record(requireDataMap(body));
    });
  }
}
