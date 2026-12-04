import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/auth_entities.dart';

/// Mapper DTO xác thực kèm kiểm tra bất biến phiên fail-closed (HN-R05).
///
/// NOTE: `/auth/login` trả `token, tenant, user` ở top-level (không nằm trong
/// `data`), còn `/auth/me` trả `{data: user, tenant}`. Đã kiểm chứng runtime.
abstract final class AuthMapper {
  static const _blockedTenantStatuses = {'suspended', 'locked', 'inactive', 'disabled', 'terminated'};

  static AuthUser user(JsonMap json) {
    final profile = json.obj('profile') ?? const <String, Object?>{};
    final parentInfo = json.obj('parentInfo') ?? const <String, Object?>{};
    final employee = json.obj('employeeInfo') ?? const <String, Object?>{};
    final rawRole = json.strOr('role');
    final rawEmployeeId = employee.str('employeeId');
    final employeeCode = (rawEmployeeId != null && rawEmployeeId.isNotEmpty)
        ? rawEmployeeId
        : employee.strOr('employeeCode');
    return AuthUser(
      id: (json.id('_id') ?? json.strOr('id')).trim(),
      username: json.strOr('username'),
      role: UserRole.fromApi(rawRole),
      rawRole: rawRole,
      fullName: profile.strOr('fullName'),
      phone: profile.strOr('phone'),
      email: profile.strOr('email'),
      linkedStudentIds: parentInfo.strList('studentIds'),
      campus: employee.strOr('campus'),
      employeeCode: employeeCode,
      position: employee.strOr('position'),
      departmentName: employee.strOr('departmentName'),
    );
  }

  static Tenant tenant(JsonMap json) {
    final rawGate = json['moduleGateConfigured'];
    if (rawGate != null && rawGate is! bool) {
      throw const AppException(MalformedResponseFailure(message: 'Cấu hình phân quyền module không hợp lệ'));
    }
    final rawModules = json['enabledModules'];
    final enabledModules = <String>[];
    if (rawModules != null) {
      if (rawModules is! List<Object?>) {
        throw const AppException(MalformedResponseFailure(message: 'Danh sách module trường học không hợp lệ'));
      }
      for (final item in rawModules) {
        if (item is! String) {
          throw const AppException(MalformedResponseFailure(message: 'Phần tử module trường học không hợp lệ'));
        }
        final trimmed = item.trim();
        if (trimmed.isNotEmpty) enabledModules.add(trimmed);
      }
    }
    final rawStatus = json['status'];
    if (rawStatus != null && rawStatus is! String) {
      throw const AppException(MalformedResponseFailure(message: 'Trạng thái trường học không hợp lệ'));
    }
    final status = (rawStatus is String && rawStatus.trim().isNotEmpty) ? rawStatus.trim() : 'active';

    final rawCampuses = json['campuses'];
    final campuses = <String>[];
    if (rawCampuses is List<Object?>) {
      for (final item in rawCampuses) {
        if (item is String && item.trim().isNotEmpty) {
          campuses.add(item.trim());
        } else if (item is Map<String, Object?>) {
          final name = item.strOr('name').trim();
          if (name.isNotEmpty) campuses.add(name);
        }
      }
    }
    return Tenant(
      id: (json.id('_id') ?? json.strOr('id')).trim(),
      code: json.strOr('code').trim(),
      name: json.strOr('name').trim(),
      status: status,
      enabledModules: List<String>.unmodifiable(enabledModules),
      moduleGateConfigured: rawGate is bool && rawGate,
      campuses: List<String>.unmodifiable(campuses),
    );
  }

  /// Xây dựng và xác thực [AuthSession] dùng chung cho cả `/auth/login` và `/auth/me`.
  ///
  /// SECURITY (HN-R05): Không bao giờ dựng `Tenant` rỗng giả cho phụ huynh/giáo viên.
  /// Chỉ cho phép `tenant == null` khi vai trò là [UserRole.unsupported] (ví dụ
  /// `superadmin`) để đưa về `UnsupportedRolePage` an toàn.
  static AuthSession session({required JsonMap userMap, required JsonMap? tenantMap}) {
    final parsedUser = user(userMap);
    if (parsedUser.id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Thiếu mã định danh người dùng'));
    }
    if (parsedUser.role == UserRole.unsupported) {
      final parsedTenant = tenantMap == null
          ? const Tenant(id: '', code: '', name: '', status: 'active')
          : tenant(tenantMap);
      return AuthSession(user: parsedUser, tenant: parsedTenant);
    }
    if (tenantMap == null) {
      throw const AppException(MalformedResponseFailure(message: 'Thiếu thông tin trường học'));
    }
    final parsedTenant = tenant(tenantMap);
    if (parsedTenant.id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Thiếu mã định danh trường học'));
    }
    if (_blockedTenantStatuses.contains(parsedTenant.status.toLowerCase())) {
      throw const AppException(ForbiddenFailure(code: 'TENANT_SUSPENDED'));
    }
    return AuthSession(user: parsedUser, tenant: parsedTenant);
  }
}
