import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/profile_change_request.dart';

/// Hợp đồng đọc và gửi yêu cầu cập nhật hồ sơ học sinh.
abstract interface class ProfileRequestRepository {
  Future<Result<List<ProfileChangeRequest>>> getRequests({String? studentId, Cancellation? cancellation});

  Future<Result<ProfileChangeRequest>> createRequest({
    required String studentId,
    required Map<String, Object?> changes,
    Cancellation? cancellation,
  });
}
