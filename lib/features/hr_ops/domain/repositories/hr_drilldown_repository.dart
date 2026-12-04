import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/hr_directory_entities.dart';
import '../entities/hr_drilldown_entities.dart';

/// Kho dữ liệu đọc chi tiết (drill-down) cho lịch nhiều ngày (`HR10`),
/// nhật ký kiểm toán chi tiết (`HR13`) và hồ sơ nhân sự (`HR03`).
///
/// NOTE: Tách khỏi `HrOpsRepository` để tránh phình God Class trên `HrOpsRepositoryImpl`.
abstract interface class HrDrilldownRepository {
  /// Lấy lịch phân công & ca trực nhiều ngày (`GET /hr/staffing/timetable`).
  Future<Result<HrTimetableReport>> getStaffingTimetable({
    required String startDate,
    int days = 7,
    Cancellation? cancellation,
  });

  /// Lấy chi tiết diff `before`/`after` của một bản ghi kiểm toán (`GET /hr/audit/:source/:id`).
  Future<Result<HrAuditDetail>> getAuditDetail({
    required String source,
    required String id,
    Cancellation? cancellation,
  });

  /// Lấy thông tin chi tiết một hồ sơ nhân sự (`GET /hr/employees/:id`).
  Future<Result<HrEmployee>> getEmployeeById(String employeeId, {Cancellation? cancellation});
}
