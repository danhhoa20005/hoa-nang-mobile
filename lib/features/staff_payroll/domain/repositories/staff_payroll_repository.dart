import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/staff_payroll_entities.dart';

/// Hợp đồng đọc phiếu lương và quản lý đơn xin nghỉ phép cá nhân.
abstract interface class StaffPayrollRepository {
  Future<Result<MyPayrollData>> getMyPayroll({required int month, required int year, Cancellation? cancellation});

  Future<Result<MyStaffLeaveData>> getMyLeaveRequests({Cancellation? cancellation});

  Future<Result<StaffLeaveRequest>> createLeaveRequest(CreateStaffLeaveInput input, {Cancellation? cancellation});
}
