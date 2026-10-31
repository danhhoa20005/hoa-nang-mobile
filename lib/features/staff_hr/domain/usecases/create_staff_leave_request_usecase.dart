import '../entities/staff_leave_request.dart';
import '../repositories/staff_hr_repository.dart';

/// Tham số tạo đơn xin nghỉ phép nhân sự.
class CreateStaffLeaveParams {
  const CreateStaffLeaveParams({
    required this.employeeId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  final String employeeId;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String reason;
}

/// UseCase gửi đơn xin nghỉ phép của nhân sự (`POST /api/hr/leave-requests`).
class CreateStaffLeaveRequestUseCase {
  const CreateStaffLeaveRequestUseCase(this._repository);

  final StaffHrRepository _repository;

  Future<StaffLeaveRequestItem> call(CreateStaffLeaveParams params) {
    return _repository.createLeaveRequest(
      employeeId: params.employeeId,
      leaveType: params.leaveType,
      startDate: params.startDate,
      endDate: params.endDate,
      reason: params.reason,
    );
  }
}
