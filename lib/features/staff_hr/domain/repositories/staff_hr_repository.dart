import '../entities/staff_leave_request.dart';
import '../entities/staff_payroll.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Nhân sự Cá nhân (`staff_hr` — `P3-02`).
abstract interface class StaffHrRepository {
  /// Tải thông tin nhân sự và danh sách đơn xin nghỉ phép của bản thân (`GET /api/hr/my-leave-requests`).
  Future<MyStaffLeaveOverview> getMyLeaveRequests();

  /// Gửi đơn xin nghỉ phép mới của nhân sự (`POST /api/hr/leave-requests`).
  Future<StaffLeaveRequestItem> createLeaveRequest({
    required String employeeId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  });

  /// Tải phiếu lương cá nhân chỉ đọc theo tháng/năm (`GET /api/hr/my-payroll`).
  Future<StaffPayrollSlip?> getMyPayroll({
    required int month,
    required int year,
  });
}
