import '../../domain/entities/staff_leave_request.dart';
import '../../domain/entities/staff_payroll.dart';
import '../../domain/repositories/staff_hr_repository.dart';
import '../datasources/staff_hr_remote_data_source.dart';

/// Triển khai kho dữ liệu Nhân sự Cá nhân (`StaffHrRepositoryImpl`).
class StaffHrRepositoryImpl implements StaffHrRepository {
  const StaffHrRepositoryImpl({required this.remoteDataSource});

  final StaffHrRemoteDataSource remoteDataSource;

  @override
  Future<MyStaffLeaveOverview> getMyLeaveRequests() {
    return remoteDataSource.getMyLeaveRequests();
  }

  @override
  Future<StaffLeaveRequestItem> createLeaveRequest({
    required String employeeId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final model = await remoteDataSource.createLeaveRequest(
      employeeId: employeeId,
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
    );
    return model.toEntity();
  }

  @override
  Future<StaffPayrollSlip?> getMyPayroll({
    required int month,
    required int year,
  }) async {
    final model = await remoteDataSource.getMyPayroll(month: month, year: year);
    return model?.toEntity();
  }
}
