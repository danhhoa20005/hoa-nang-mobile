import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../mappers/hr_attendance_mapper.dart';

/// Nguồn dữ liệu API cho chấm công toàn trường, nghỉ phép (chỉ xem) và sinh trắc học.
class HrAttendanceRemote {
  const HrAttendanceRemote(this._client);

  final ApiClient _client;

  Future<Result<DailyTimekeepingReport>> getDailyTimekeeping(String date) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingDaily, query: {'date': date});
    return HrAttendanceMapper.dailyReportFromJson(requireDataMap(body));
  });

  Future<Result<List<PendingCorrectionItem>>> getPendingCorrections() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingCorrectionsPending);
    return requireDataList(body).map(HrAttendanceMapper.pendingCorrectionFromJson).toList(growable: false);
  });

  Future<Result<List<LiveScanEvent>>> getLiveScanEvents({int limit = 15}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingLiveEvents, query: {'limit': limit});
    return requireDataList(body).map(HrAttendanceMapper.liveScanEventFromJson).toList(growable: false);
  });

  Future<Result<LeaveOverviewReport>> getLeaveOverview({required int year, required String date}) =>
      guardResult(() async {
        final body = await _client.get(ApiEndpoints.staffLeaveRequestsOverview, query: {'year': year, 'date': date});
        return HrAttendanceMapper.leaveOverviewFromJson(requireDataMap(body));
      });

  Future<Result<List<HrLeaveRequestItem>>> getLeaveRequests({int? year}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.staffLeaveRequests, query: {'year': year, 'limit': 50});
    return requireDataList(body).map(HrAttendanceMapper.leaveRequestFromJson).toList(growable: false);
  });

  Future<Result<BiometricOverview>> getBiometricOverview() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.biometricOverview, query: {'limit': 60});
    return HrAttendanceMapper.biometricOverviewFromJson(requireDataMap(body));
  });

  Future<Result<List<BiometricDevice>>> getBiometricDevices() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingDevices);
    return requireDataList(body).map(HrAttendanceMapper.deviceFromJson).toList(growable: false);
  });

  Future<Result<List<UnmappedScanEvent>>> getUnmappedEvents() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.timekeepingDevicesUnmapped);
    return requireDataList(body).map(HrAttendanceMapper.unmappedEventFromJson).toList(growable: false);
  });

  Future<Result<List<DevicePersonMapping>>> getDevicePersonMappings(String deviceId) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.devicePersonMappings(deviceId));
    return requireDataList(body).map(HrAttendanceMapper.personMappingFromJson).toList(growable: false);
  });

  Future<Result<DevicePersonMapping>> upsertDevicePersonMapping(
    String deviceId, {
    required String externalPersonId,
    required String subjectType,
    required String subjectId,
    String displayName = '',
    String note = '',
  }) => guardResult(() async {
    final body = await _client.post(
      ApiEndpoints.devicePersonMappings(deviceId),
      body: <String, Object?>{
        'externalPersonId': externalPersonId.trim(),
        'subjectType': subjectType,
        'subjectId': subjectId,
        'metadata': <String, Object?>{'displayName': displayName.trim(), 'note': note.trim()},
      },
    );
    return HrAttendanceMapper.personMappingFromJson(requireDataMap(body));
  });

  Future<Result<void>> deleteDevicePersonMapping(String deviceId, String mappingId) => guardResult(() async {
    await _client.delete(ApiEndpoints.devicePersonMapping(deviceId, mappingId));
  });
}
