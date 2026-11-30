import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../../domain/repositories/staff_payroll_repository.dart';
import '../mappers/staff_payroll_mapper.dart';

/// Triển khai [StaffPayrollRepository].
///
/// SECURITY: Phiếu lương chỉ giữ trong bộ nhớ, không lưu cache xuống đĩa.
class StaffPayrollRepositoryImpl implements StaffPayrollRepository {
  const StaffPayrollRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<MyPayrollData>> getMyPayroll({required int month, required int year, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.myPayroll,
        query: {'month': month, 'year': year},
        cancellation: cancellation,
      );
      return StaffPayrollMapper.myPayroll(requireDataMap(body));
    });
  }

  @override
  Future<Result<MyStaffLeaveData>> getMyLeaveRequests({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.myStaffLeaveRequests, cancellation: cancellation);
      return StaffPayrollMapper.myLeaveData(requireDataMap(body));
    });
  }

  @override
  Future<Result<StaffLeaveRequest>> createLeaveRequest(CreateStaffLeaveInput input, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.staffLeaveRequests,
        body: {
          'employeeId': input.employeeId,
          'leaveType': input.leaveType.apiValue,
          'startDate': input.startDate,
          'endDate': input.endDate,
          'reason': input.reason.trim(),
        },
        cancellation: cancellation,
      );
      return StaffPayrollMapper.leaveRequest(requireDataMap(body));
    });
  }
}
