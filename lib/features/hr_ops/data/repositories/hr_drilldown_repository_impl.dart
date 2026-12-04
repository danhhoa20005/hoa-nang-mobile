import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../../domain/repositories/hr_drilldown_repository.dart';
import '../mappers/hr_directory_mapper.dart';
import '../mappers/hr_drilldown_mapper.dart';

/// Triển khai kho dữ liệu đọc chi tiết cho lịch phân công 7 ngày (`HR10`),
/// audit diff (`HR13`) và hồ sơ nhân sự (`HR03`) gọi trực tiếp [ApiClient] (CODE-02).
class HrDrilldownRepositoryImpl implements HrDrilldownRepository {
  const HrDrilldownRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<HrTimetableReport>> getStaffingTimetable({
    required String startDate,
    int days = 7,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.hrStaffingTimetable,
      query: {'startDate': startDate, 'days': days},
      cancellation: cancellation,
    );
    return HrDrilldownMapper.timetableFromJson(requireMap(body));
  });

  @override
  Future<Result<HrAuditDetail>> getAuditDetail({
    required String source,
    required String id,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrAuditDetail(source, id), cancellation: cancellation);
    return HrDrilldownMapper.auditDetailFromJson(requireDataMap(body));
  });

  @override
  Future<Result<HrEmployee>> getEmployeeById(String employeeId, {Cancellation? cancellation}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrEmployee(employeeId), cancellation: cancellation);
    return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
  });
}
