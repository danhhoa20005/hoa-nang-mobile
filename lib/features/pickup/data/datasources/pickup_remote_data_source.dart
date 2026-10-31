import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/idempotency_key_generator.dart';
import '../models/create_pickup_request_model.dart';
import '../models/pickup_record_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Đón trẻ (`pickup`).
abstract interface class PickupRemoteDataSource {
  /// Gọi `GET /api/pickups` theo bộ lọc.
  Future<List<PickupRecordModel>> getPickupRecords({
    String? pickupDate,
    String? studentId,
    String? classroomId,
  });

  /// Gọi `POST /api/pickups` để đăng ký lịch đón mới.
  Future<PickupRecordModel> createPickupRecord(
    CreatePickupRequestModel request,
  );

  /// Gọi `PATCH /api/pickups/:id/cancel` để hủy lịch đón.
  Future<PickupRecordModel> cancelPickupRecord({
    required String pickupId,
    String reason = '',
  });

  /// Gọi `PATCH /api/pickups/:id/confirm` để xác nhận bàn giao trẻ.
  Future<PickupRecordModel> confirmPickupRecord({
    required String pickupId,
    String confirmationNote = '',
    bool photoCompared = true,
    bool vehicleCompared = true,
  });
}

/// Triển khai [PickupRemoteDataSource] thông qua [ApiClient].
class PickupRemoteDataSourceImpl implements PickupRemoteDataSource {
  const PickupRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<PickupRecordModel>> getPickupRecords({
    String? pickupDate,
    String? studentId,
    String? classroomId,
  }) async {
    final query = <String, dynamic>{
      if (pickupDate != null && pickupDate.trim().isNotEmpty)
        'pickupDate': pickupDate.trim(),
      if (studentId != null && studentId.trim().isNotEmpty)
        'studentId': studentId.trim(),
      if (classroomId != null && classroomId.trim().isNotEmpty)
        'classroomId': classroomId.trim(),
    };
    final response = await _apiClient.get(
      ApiEndpoints.pickups,
      queryParameters: query.isEmpty ? null : query,
    );
    final rawList = _extractList(response);
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(PickupRecordModel.fromJson)
        .toList();
  }

  @override
  Future<PickupRecordModel> createPickupRecord(
    CreatePickupRequestModel request,
  ) async {
    final response = await _apiClient.post(
      ApiEndpoints.pickups,
      data: request.toJson(),
      idempotencyKey: IdempotencyKeyGenerator.generate(prefix: 'pickup'),
    );
    return PickupRecordModel.fromJson(_extractMap(response));
  }

  @override
  Future<PickupRecordModel> cancelPickupRecord({
    required String pickupId,
    String reason = '',
  }) async {
    final response = await _apiClient.patch(
      ApiEndpoints.cancelPickup(pickupId),
      data: {if (reason.trim().isNotEmpty) 'reason': reason.trim()},
    );
    return PickupRecordModel.fromJson(_extractMap(response));
  }

  @override
  Future<PickupRecordModel> confirmPickupRecord({
    required String pickupId,
    String confirmationNote = '',
    bool photoCompared = true,
    bool vehicleCompared = true,
  }) async {
    final response = await _apiClient.patch(
      ApiEndpoints.confirmPickup(pickupId),
      data: {
        if (confirmationNote.trim().isNotEmpty)
          'confirmationNote': confirmationNote.trim(),
        'photoCompared': photoCompared,
        'vehicleCompared': vehicleCompared,
      },
    );
    return PickupRecordModel.fromJson(_extractMap(response));
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic>) {
      if (data['data'] is List<dynamic>) return data['data'] as List<dynamic>;
      if (data['pickups'] is List<dynamic>) {
        return data['pickups'] as List<dynamic>;
      }
      if (data['items'] is List<dynamic>) return data['items'] as List<dynamic>;
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      if (data['pickup'] is Map<String, dynamic>) {
        return data['pickup'] as Map<String, dynamic>;
      }
      return data;
    }
    throw const AppException(
      code: AppErrorCode.server,
      userMessage: 'Phản hồi dữ liệu đón trẻ từ máy chủ không hợp lệ.',
    );
  }
}
