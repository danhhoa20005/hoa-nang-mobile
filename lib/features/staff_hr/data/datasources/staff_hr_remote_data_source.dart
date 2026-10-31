import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/staff_leave_request.dart';
import '../models/staff_leave_request_model.dart';
import '../models/staff_payroll_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Nhân sự Cá nhân (`staff_hr`).
abstract interface class StaffHrRemoteDataSource {
  Future<MyStaffLeaveOverview> getMyLeaveRequests();

  Future<StaffLeaveRequestModel> createLeaveRequest({
    required String employeeId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  });

  Future<StaffPayrollModel?> getMyPayroll({
    required int month,
    required int year,
  });
}

/// Triển khai [StaffHrRemoteDataSource] gọi [ApiClient].
class StaffHrRemoteDataSourceImpl implements StaffHrRemoteDataSource {
  const StaffHrRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<MyStaffLeaveOverview> getMyLeaveRequests() async {
    final response = await _apiClient.get(ApiEndpoints.myStaffLeaveRequests);
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawEmployee = data['employee'];
    final employee = rawEmployee is Map<String, dynamic>
        ? StaffLeaveRequestModel.parseEmployee(rawEmployee)
        : const StaffEmployeeSummary(
            id: '',
            employeeCode: '',
            fullName: 'Nhân sự',
          );

    final rawRequests = data['requests'];
    final requests = rawRequests is List
        ? rawRequests
              .whereType<Map<String, dynamic>>()
              .map((e) => StaffLeaveRequestModel.fromJson(e).toEntity())
              .toList()
        : const <StaffLeaveRequestItem>[];

    return MyStaffLeaveOverview(employee: employee, requests: requests);
  }

  @override
  Future<StaffLeaveRequestModel> createLeaveRequest({
    required String employeeId,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.createStaffLeaveRequest,
      data: {
        'employeeId': employeeId,
        'leaveType': leaveType,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason.trim(),
      },
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi đơn nghỉ phép nhân sự không hợp lệ.',
      );
    }
    return StaffLeaveRequestModel.fromJson(data);
  }

  @override
  Future<StaffPayrollModel?> getMyPayroll({
    required int month,
    required int year,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.myPayroll,
      queryParameters: {'month': month, 'year': year},
    );
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawPayroll = data['payroll'];
    if (rawPayroll is! Map<String, dynamic>) return null;
    return StaffPayrollModel.fromJson(rawPayroll);
  }
}
