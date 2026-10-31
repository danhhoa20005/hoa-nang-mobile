import '../entities/profile_change_request.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Yêu cầu chỉnh sửa hồ sơ con (`profile_change`).
abstract interface class ProfileChangeRepository {
  /// Tải danh sách yêu cầu chỉnh sửa hồ sơ (`GET /api/student-profile-change-requests`).
  Future<List<ProfileChangeRequest>> getRequests({
    String? studentId,
    String? status,
  });

  /// Gửi yêu cầu chỉnh sửa hồ sơ học sinh (`POST /api/student-profile-change-requests`).
  Future<ProfileChangeRequest> createRequest({
    required String studentId,
    required Map<String, dynamic> changes,
  });
}
