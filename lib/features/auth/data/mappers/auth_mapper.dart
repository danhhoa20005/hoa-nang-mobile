import '../../../../core/network/api_response.dart';
import '../../domain/entities/auth_entities.dart';

/// Mapper DTO xác thực.
///
/// NOTE: `/auth/login` trả `token, tenant, user` ở top-level (không nằm trong
/// `data`), còn `/auth/me` trả `{data: user, tenant}`. Đã kiểm chứng runtime.
abstract final class AuthMapper {
  static AuthUser user(JsonMap json) {
    final profile = json.obj('profile') ?? const <String, Object?>{};
    final parentInfo = json.obj('parentInfo') ?? const <String, Object?>{};
    final employee = json.obj('employeeInfo') ?? const <String, Object?>{};
    final rawRole = json.strOr('role');
    return AuthUser(
      id: json.id('_id') ?? json.strOr('id'),
      username: json.strOr('username'),
      role: UserRole.fromApi(rawRole),
      rawRole: rawRole,
      fullName: profile.strOr('fullName'),
      phone: profile.strOr('phone'),
      email: profile.strOr('email'),
      linkedStudentIds: parentInfo.strList('studentIds'),
      campus: employee.strOr('campus'),
      employeeCode: employee.strOr('employeeCode'),
      position: employee.strOr('position'),
      departmentName: employee.strOr('departmentName'),
    );
  }

  static Tenant tenant(JsonMap json) {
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
      id: json.id('_id') ?? json.strOr('id'),
      code: json.strOr('code'),
      name: json.strOr('name'),
      status: json.strOr('status', 'active'),
      enabledModules: json.strList('enabledModules'),
      moduleGateConfigured: json.boolOr('moduleGateConfigured'),
      campuses: List<String>.unmodifiable(campuses),
    );
  }
}
