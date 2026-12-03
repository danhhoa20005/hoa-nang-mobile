import '../../../../core/network/api_client.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../../domain/repositories/hr_drilldown_repository.dart';
import '../datasources/hr_drilldown_remote.dart';

/// Triển khai kho dữ liệu đọc chi tiết cho lịch phân công 7 ngày, audit diff và hồ sơ nhân sự.
class HrDrilldownRepositoryImpl implements HrDrilldownRepository {
  HrDrilldownRepositoryImpl(ApiClient client) : _remote = HrDrilldownRemote(client);

  final HrDrilldownRemote _remote;

  @override
  Future<Result<HrTimetableReport>> getStaffingTimetable({required String startDate, int days = 7}) =>
      _remote.getStaffingTimetable(startDate: startDate, days: days);

  @override
  Future<Result<HrAuditDetail>> getAuditDetail({required String source, required String id}) =>
      _remote.getAuditDetail(source: source, id: id);

  @override
  Future<Result<HrEmployee>> getEmployeeById(String employeeId) => _remote.getEmployeeById(employeeId);
}
