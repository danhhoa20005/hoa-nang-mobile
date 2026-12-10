import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../mappers/guard_gate_mapper.dart';
import 'guard_ops_base.dart';

/// Các thao tác cổng đón trả trẻ, QR & OTP của `GuardOpsRepository`.
///
/// SECURITY:
/// - `POST /guard/gate-events` LUÔN cố định `direction: 'arrival'` (không bao giờ gửi `departure`).
/// - Không bao giờ gọi `GET /classrooms` hay `GET /students` (403 đối với `guard`).
mixin GuardGateOpsMixin on GuardOpsBaseRepository {
  Future<Result<List<GuardClassroom>>> getPickupClassrooms({Cancellation? cancellation}) => guardResult(() async {
    final body = await api.get(ApiEndpoints.pickupClassrooms, cancellation: cancellation);
    return readList(body).map(GuardGateMapper.classroom).toList(growable: false);
  });

  Future<Result<GuardPickupRoster>> getPickupRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  }) {
    final targetClass = classroomId.trim();
    final targetDate = pickupDate.trim();
    if (targetClass.isEmpty || !GuardGateMapper.isValidDateKey(targetDate)) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await api.get(
        ApiEndpoints.pickupRoster(targetClass),
        query: {'pickupDate': targetDate},
        cancellation: cancellation,
      );
      return GuardGateMapper.pickupRoster(
        requireDataMap(body),
        expectedClassroomId: targetClass,
        expectedPickupDate: targetDate,
      );
    });
  }

  Future<Result<List<GuardPickupRecord>>> getScheduledPickups({
    required String pickupDate,
    String? classroomId,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await api.get(
      ApiEndpoints.pickups,
      query: {'pickupDate': pickupDate, 'classroomId': classroomId},
      cancellation: cancellation,
    );
    return readList(body).map(GuardGateMapper.pickupRecord).toList(growable: false);
  });

  Future<Result<GuardPickupRecord>> confirmPickup(ConfirmGuardPickupParams params) => guardResult(() async {
    final body = await api.patch(
      ApiEndpoints.pickupConfirm(params.pickupId),
      body: {
        'identityVerified': params.identityVerified,
        'photoCompared': params.photoCompared,
        'vehicleCompared': params.vehicleCompared,
        'confirmationNote': params.confirmationNote.trim(),
        if (params.forceAbsentHandover) 'forceAbsentHandover': true,
      },
    );
    return GuardGateMapper.pickupRecord(requireDataMap(body), allowDefaultScheduledStatus: false);
  });

  Future<Result<GuardPickupRecord>> directHandover(GuardDirectHandoverParams params) => guardResult(() async {
    final payload = <String, Object?>{
      'studentId': params.studentId,
      'pickupDate': params.pickupDate,
      'identityVerified': params.identityVerified,
      'photoCompared': params.photoCompared,
      'vehicleCompared': params.vehicleCompared,
      'note': params.note.trim(),
      if (params.pickerKey.isNotEmpty) 'pickerKey': params.pickerKey,
      if (params.pickerId.isNotEmpty) 'pickerId': params.pickerId,
      if (params.pickerFullName.trim().isNotEmpty) 'pickerFullName': params.pickerFullName.trim(),
      if (params.pickerPhone.trim().isNotEmpty) 'pickerPhone': params.pickerPhone.trim(),
      if (params.pickerRelationship.trim().isNotEmpty) 'pickerRelationship': params.pickerRelationship.trim(),
      if (params.otpId.trim().isNotEmpty) 'otpId': params.otpId.trim(),
      if (params.forceAbsentHandover) 'forceAbsentHandover': true,
    };
    final body = await api.post(ApiEndpoints.directHandover, body: payload);
    return GuardGateMapper.pickupRecord(requireDataMap(body), allowDefaultScheduledStatus: false);
  });

  Future<Result<GuardPickupRecord>> undoHandover({required String pickupId, required String reason}) =>
      guardResult(() async {
        final body = await api.post(ApiEndpoints.pickupUndo(pickupId), body: {'reason': reason.trim()});
        return GuardGateMapper.pickupRecord(requireDataMap(body), allowDefaultScheduledStatus: false);
      });

  Future<Result<List<GuardStudentSummary>>> searchGuardStudents({
    String search = '',
    int page = 1,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await api.get(
      ApiEndpoints.guardStudents,
      query: {'search': search.trim(), 'page': page},
      cancellation: cancellation,
    );
    return readList(body).map(GuardGateMapper.studentSummary).toList(growable: false);
  });

  Future<Result<List<GuardGateEvent>>> getGateEvents({required String dateKey, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await api.get(ApiEndpoints.guardGateEvents, query: {'date': dateKey}, cancellation: cancellation);
        return readList(body).map(GuardGateMapper.gateEvent).toList(growable: false);
      });

  /// Ghi nhận học sinh ĐẾN cổng trường (`direction: 'arrival'` cứng).
  ///
  /// SECURITY (`guardController.js:192`): Bảo vệ gửi `'departure'` bị 403;
  /// trẻ rời trường BẮT BUỘC qua `confirmPickup` hoặc `directHandover`.
  Future<Result<GuardGateEvent>> recordStudentArrival({
    required String studentId,
    String method = 'manual',
    String note = '',
  }) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.guardGateEvents,
      body: {
        'studentId': studentId,
        'direction': 'arrival',
        'method': method,
        'note': note.trim(),
        'clientEventId': nextClientEventId('gate'),
        'occurredAt': nowIsoUtc(),
      },
    );
    return GuardGateMapper.gateEvent(requireDataMap(body));
  });

  Future<Result<GuardQrResolveResult>> resolveQrCode(String code) => guardResult(() async {
    final body = await api.post(ApiEndpoints.guardQrResolve, body: {'code': code.trim()});
    return GuardGateMapper.qrResolve(requireDataMap(body));
  });

  Future<Result<GuardPickupOtpChallenge>> requestPickupOtp(GuardRequestOtpParams params) => guardResult(() async {
    final body = await api.post(
      ApiEndpoints.pickupOtp,
      body: {
        'studentId': params.studentId,
        'fullName': params.fullName.trim(),
        'phone': params.phone.trim(),
        'relationship': params.relationship.trim(),
        'identityCardLast4': params.identityCardLast4.trim(),
        'vehicleType': params.vehicleType.trim(),
        'vehiclePlate': params.vehiclePlate.trim().toUpperCase(),
      },
    );
    return GuardGateMapper.otpChallenge(requireMap(body));
  });

  Future<Result<GuardPickupRecord>> verifyPickupOtp({required String challengeId, required String otp}) =>
      guardResult(() async {
        final body = await api.post(ApiEndpoints.pickupOtpVerify(challengeId), body: {'otp': otp.trim()});
        return GuardGateMapper.pickupRecord(requireDataMap(body));
      });
}
