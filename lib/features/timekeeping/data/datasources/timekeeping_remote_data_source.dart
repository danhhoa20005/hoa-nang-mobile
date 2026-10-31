import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/timekeeping_record.dart';
import '../models/timekeeping_record_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Chấm công nội bộ (`timekeeping`).
abstract interface class TimekeepingRemoteDataSource {
  Future<MyTimekeepingOverview> getMyTimekeeping();
  Future<StaffAttendanceRecord> manualCheckIn({String note = ''});
  Future<TimekeepingCorrection> createCorrectionRequest({
    required String workDate,
    required String reason,
    String? requestedCheckInTime,
    String? requestedCheckOutTime,
  });
}

/// Triển khai [TimekeepingRemoteDataSource] gọi [ApiClient].
class TimekeepingRemoteDataSourceImpl implements TimekeepingRemoteDataSource {
  const TimekeepingRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<MyTimekeepingOverview> getMyTimekeeping() async {
    final response = await _apiClient.get(ApiEndpoints.myTimekeeping);
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawRecords = data['records'];
    final records = rawRecords is List
        ? rawRecords
              .whereType<Map<String, dynamic>>()
              .map(TimekeepingRecordModel.parseRecord)
              .toList()
        : const <StaffAttendanceRecord>[];

    final rawCorrections = data['corrections'];
    final corrections = rawCorrections is List
        ? rawCorrections
              .whereType<Map<String, dynamic>>()
              .map(TimekeepingRecordModel.parseCorrection)
              .toList()
        : const <TimekeepingCorrection>[];

    return MyTimekeepingOverview(records: records, corrections: corrections);
  }

  @override
  Future<StaffAttendanceRecord> manualCheckIn({String note = ''}) async {
    final response = await _apiClient.post(
      ApiEndpoints.manualCheckIn,
      data: {if (note.trim().isNotEmpty) 'note': note.trim()},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi chấm công không hợp lệ.',
      );
    }
    return TimekeepingRecordModel.parseRecord(data);
  }

  @override
  Future<TimekeepingCorrection> createCorrectionRequest({
    required String workDate,
    required String reason,
    String? requestedCheckInTime,
    String? requestedCheckOutTime,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.timekeepingCorrections,
      data: {
        'workDate': workDate,
        'reason': reason.trim(),
        if (requestedCheckInTime != null &&
            requestedCheckInTime.trim().isNotEmpty)
          'requestedCheckInTime': requestedCheckInTime.trim(),
        if (requestedCheckOutTime != null &&
            requestedCheckOutTime.trim().isNotEmpty)
          'requestedCheckOutTime': requestedCheckOutTime.trim(),
      },
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi đơn chấm công bù không hợp lệ.',
      );
    }
    return TimekeepingRecordModel.parseCorrection(data);
  }
}
