import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../mappers/hr_attendance_mapper.dart';
import '../repositories/hr_ops_base.dart';

/// Nguồn dữ liệu API cho chấm công toàn trường, nghỉ phép (chỉ xem) và sinh trắc học.
mixin HrAttendanceRemote on HrOpsBaseRepository {
  Future<Result<DailyTimekeepingReport>> getDailyTimekeeping(String date, {Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(ApiEndpoints.timekeepingDaily, query: {'date': date}, cancellation: cancellation);
        return HrAttendanceMapper.dailyReportFromJson(requireDataMap(body));
      });

  Future<Result<List<PendingCorrectionItem>>> getPendingCorrections({Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(ApiEndpoints.timekeepingCorrectionsPending, cancellation: cancellation);
        return requireDataList(body).map(HrAttendanceMapper.pendingCorrectionFromJson).toList(growable: false);
      });

  Future<Result<List<LiveScanEvent>>> getLiveScanEvents({int limit = 15, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(
          ApiEndpoints.timekeepingLiveEvents,
          query: {'limit': limit},
          cancellation: cancellation,
        );
        return requireDataList(body).map(HrAttendanceMapper.liveScanEventFromJson).toList(growable: false);
      });

  Future<Result<LeaveOverviewReport>> getLeaveOverview({
    required int year,
    required String date,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await client.get(
      ApiEndpoints.staffLeaveRequestsOverview,
      query: {'year': year, 'date': date},
      cancellation: cancellation,
    );
    return HrAttendanceMapper.leaveOverviewFromJson(requireDataMap(body));
  });

  Future<Result<List<HrLeaveRequestItem>>> getLeaveRequests({int? year, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(
          ApiEndpoints.staffLeaveRequests,
          query: {'year': year, 'limit': 50},
          cancellation: cancellation,
        );
        return requireDataList(body).map(HrAttendanceMapper.leaveRequestFromJson).toList(growable: false);
      });

  Future<Result<BiometricOverview>> getBiometricOverview({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.biometricOverview, query: {'limit': 60}, cancellation: cancellation);
    return HrAttendanceMapper.biometricOverviewFromJson(requireDataMap(body));
  });

  Future<Result<List<BiometricDevice>>> getBiometricDevices({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.timekeepingDevices, cancellation: cancellation);
    return requireDataList(body).map(HrAttendanceMapper.deviceFromJson).toList(growable: false);
  });

  Future<Result<List<UnmappedScanEvent>>> getUnmappedEvents({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.timekeepingDevicesUnmapped, cancellation: cancellation);
    return requireDataList(body).map(HrAttendanceMapper.unmappedEventFromJson).toList(growable: false);
  });

  Future<Result<List<DevicePersonMapping>>> getDevicePersonMappings(String deviceId, {Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(ApiEndpoints.devicePersonMappings(deviceId), cancellation: cancellation);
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
    final body = await client.post(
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
    await client.delete(ApiEndpoints.devicePersonMapping(deviceId, mappingId));
  });
}
