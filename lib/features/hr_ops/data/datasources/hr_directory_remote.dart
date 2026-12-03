import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../mappers/hr_directory_mapper.dart';

/// Nguồn dữ liệu API cho hồ sơ nhân sự và tài khoản nội bộ.
class HrDirectoryRemote {
  const HrDirectoryRemote(this._client);

  final ApiClient _client;

  Future<Result<List<HrDepartment>>> getDepartments() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrDepartments);
    return requireDataList(body).map(HrDirectoryMapper.departmentFromJson).toList(growable: false);
  });

  Future<Result<List<HrEmployee>>> getEmployees({String? status, String? departmentId, String? search}) =>
      guardResult(() async {
        final body = await _client.get(
          ApiEndpoints.hrEmployees,
          query: {'status': status, 'departmentId': departmentId, 'search': search},
        );
        return requireDataList(body).map(HrDirectoryMapper.employeeFromJson).toList(growable: false);
      });

  Future<Result<HrEmployee>> createEmployee(EmployeeDraftInput input) async {
    if (!HrHierarchyGuard.canHrAssignEmployeePosition(input.position)) {
      return const Result.failure(
        ForbiddenFailure(message: 'Nhân sự (HR) không có quyền bổ nhiệm chức vụ Hiệu trưởng hoặc Quản trị trường.'),
      );
    }
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.hrEmployees, body: HrDirectoryMapper.employeeDraftToJson(input));
      return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
    });
  }

  Future<Result<HrEmployee>> updateEmployee(String employeeId, EmployeeDraftInput input) async {
    if (!HrHierarchyGuard.canHrAssignEmployeePosition(input.position)) {
      return const Result.failure(
        ForbiddenFailure(message: 'Nhân sự (HR) không có quyền bổ nhiệm chức vụ Hiệu trưởng hoặc Quản trị trường.'),
      );
    }
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.hrEmployee(employeeId),
        body: HrDirectoryMapper.employeeDraftToJson(input),
      );
      return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
    });
  }

  Future<Result<HrEmployee>> resignEmployee(String employeeId, {String reason = ''}) => guardResult(() async {
    // SECURITY/CONTRACT: DELETE /hr/employees/:id luôn trả 409; bắt buộc dùng PUT status='resigned'.
    final body = await _client.put(
      ApiEndpoints.hrEmployee(employeeId),
      body: <String, Object?>{'status': 'resigned', if (reason.trim().isNotEmpty) 'notes': reason.trim()},
    );
    return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
  });

  Future<Result<List<EmployeeHistoryEntry>>> getEmployeeHistory(String employeeId) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrEmployeeHistory(employeeId));
    return requireDataList(body).map(HrDirectoryMapper.historyFromJson).toList(growable: false);
  });

  Future<Result<List<InternalAccount>>> getInternalAccounts({String? search, String? role, String? status}) =>
      guardResult(() async {
        final body = await _client.get(
          ApiEndpoints.systemAccounts,
          query: {'limit': 50, 'search': search, 'role': role, 'status': status},
        );
        return requireDataList(body).map(HrDirectoryMapper.internalAccountFromJson).toList(growable: false);
      });

  Future<Result<StaffAccountSyncResult>> syncStaffAccounts() => guardResult(() async {
    final body = await _client.post(ApiEndpoints.hrStaffAccountsSync);
    return HrDirectoryMapper.syncResultFromJson(requireMap(body));
  });

  Future<Result<InternalAccount>> createInternalAccount(InternalAccountCreateInput input) async {
    if (!HrHierarchyGuard.canHrAssignRole(input.role, position: input.position)) {
      return const Result.failure(
        ForbiddenFailure(message: 'Nhân sự (HR) không có quyền tạo tài khoản Admin hoặc Hiệu trưởng.'),
      );
    }
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.systemAccounts,
        body: <String, Object?>{
          'username': input.username.trim(),
          'password': input.password,
          'role': input.role,
          'position': input.position,
          if (input.campus.trim().isNotEmpty) 'campus': input.campus.trim(),
          'profile': <String, Object?>{
            'fullName': input.fullName.trim(),
            'phone': input.phone.trim(),
            'email': input.email.trim().toLowerCase(),
          },
        },
      );
      return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
    });
  }

  Future<Result<InternalAccount>> updateInternalAccount(String accountId, InternalAccountUpdateInput input) =>
      guardResult(() async {
        final body = await _client.patch(
          ApiEndpoints.systemAccount(accountId),
          body: <String, Object?>{
            'profile': <String, Object?>{
              'fullName': input.fullName.trim(),
              'phone': input.phone.trim(),
              'email': input.email.trim().toLowerCase(),
            },
            if (input.status != null && input.status!.isNotEmpty) 'status': input.status,
            if (input.password != null && input.password!.isNotEmpty) 'password': input.password,
          },
        );
        return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
      });

  Future<Result<InternalAccount>> updateInternalAccountRole(
    String accountId, {
    required String role,
    required String position,
    bool releaseClassroomAssignments = false,
  }) async {
    if (!HrHierarchyGuard.canHrAssignRole(role, position: position)) {
      return const Result.failure(
        ForbiddenFailure(message: 'Nhân sự (HR) không có quyền gán vai trò Admin hoặc Hiệu trưởng.'),
      );
    }
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.systemAccountRole(accountId),
        body: <String, Object?>{
          'role': role,
          'position': position,
          if (releaseClassroomAssignments) 'releaseClassroomAssignments': true,
        },
      );
      return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
    });
  }

  Future<Result<InternalAccount>> deactivateInternalAccount(String accountId) => guardResult(() async {
    final body = await _client.delete(ApiEndpoints.systemAccount(accountId));
    return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
  });
}
