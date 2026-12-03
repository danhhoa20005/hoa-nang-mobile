import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../mappers/hr_directory_mapper.dart';
import '../mappers/hr_drilldown_mapper.dart';

/// Nguồn dữ liệu API cho các drill-down HR (`HR03`, `HR10`, `HR13`).
class HrDrilldownRemote {
  const HrDrilldownRemote(this._client);

  final ApiClient _client;

  Future<Result<HrTimetableReport>> getStaffingTimetable({required String startDate, int days = 7}) =>
      guardResult(() async {
        final body = await _client.get(ApiEndpoints.hrStaffingTimetable, query: {'startDate': startDate, 'days': days});
        return HrDrilldownMapper.timetableFromJson(requireMap(body));
      });

  Future<Result<HrAuditDetail>> getAuditDetail({required String source, required String id}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrAuditDetail(source, id));
    return HrDrilldownMapper.auditDetailFromJson(requireDataMap(body));
  });

  Future<Result<HrEmployee>> getEmployeeById(String employeeId) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrEmployee(employeeId));
    return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
  });
}
