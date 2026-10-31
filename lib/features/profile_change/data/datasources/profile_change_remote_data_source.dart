import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/profile_change_request_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Yêu cầu chỉnh sửa hồ sơ (`profile_change`).
abstract interface class ProfileChangeRemoteDataSource {
  Future<List<ProfileChangeRequestModel>> getRequests({
    String? studentId,
    String? status,
  });

  Future<ProfileChangeRequestModel> createRequest({
    required String studentId,
    required Map<String, dynamic> changes,
  });
}

/// Triển khai [ProfileChangeRemoteDataSource] gọi [ApiClient].
class ProfileChangeRemoteDataSourceImpl
    implements ProfileChangeRemoteDataSource {
  const ProfileChangeRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ProfileChangeRequestModel>> getRequests({
    String? studentId,
    String? status,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.studentProfileChangeRequests,
      queryParameters: {
        if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ProfileChangeRequestModel.fromJson)
        .toList();
  }

  @override
  Future<ProfileChangeRequestModel> createRequest({
    required String studentId,
    required Map<String, dynamic> changes,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.studentProfileChangeRequests,
      data: {'studentId': studentId, 'changes': changes},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi yêu cầu cập nhật hồ sơ không hợp lệ.',
      );
    }
    return ProfileChangeRequestModel.fromJson(data);
  }
}
