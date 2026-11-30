import 'package:equatable/equatable.dart';

/// Vai trò được ứng dụng mobile hỗ trợ.
///
/// SECURITY: Vai trò luôn lấy từ server (`/auth/login`, `/auth/me`), không bao
/// giờ từ lựa chọn trên UI.
enum UserRole {
  parent,
  teacher,
  unsupported;

  static UserRole fromApi(String? value) => switch (value) {
    'parent' => UserRole.parent,
    'teacher' => UserRole.teacher,
    _ => UserRole.unsupported,
  };
}

/// Người dùng đã xác thực.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.username,
    required this.role,
    required this.rawRole,
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.linkedStudentIds = const [],
    this.campus = '',
  });

  final String id;
  final String username;
  final UserRole role;

  /// Vai trò gốc từ server (để thông báo vai trò không được hỗ trợ).
  final String rawRole;
  final String fullName;
  final String phone;
  final String email;

  /// Danh sách ID con đã liên kết (chỉ phụ huynh). Chỉ dùng để hiển thị —
  /// backend vẫn tự kiểm quyền từng request.
  final List<String> linkedStudentIds;
  final String campus;

  String get displayName => fullName.isNotEmpty ? fullName : username;

  @override
  List<Object?> get props => [id, username, role, rawRole, fullName, phone, email, linkedStudentIds, campus];
}

/// Trường (tenant) của phiên đăng nhập.
class Tenant extends Equatable {
  const Tenant({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    this.enabledModules = const [],
    this.moduleGateConfigured = false,
  });

  final String id;
  final String code;
  final String name;
  final String status;
  final List<String> enabledModules;
  final bool moduleGateConfigured;

  /// Module có được bật cho trường không. Khi trường chưa cấu hình gate thì
  /// backend cho phép mọi module (đối chiếu schoolAuthMiddleware).
  bool isModuleEnabled(String key) => !moduleGateConfigured || enabledModules.contains(key);

  @override
  List<Object?> get props => [id, code, name, status, enabledModules, moduleGateConfigured];
}

/// Phiên đăng nhập trong bộ nhớ (không chứa token).
class AuthSession extends Equatable {
  const AuthSession({required this.user, required this.tenant});

  final AuthUser user;
  final Tenant tenant;

  @override
  List<Object?> get props => [user, tenant];
}

/// Thông tin đăng nhập do người dùng nhập. Không bao giờ được lưu trữ.
class LoginCredentials extends Equatable {
  const LoginCredentials({required this.username, required this.password, this.schoolCode});

  final String username;
  final String password;
  final String? schoolCode;

  @override
  List<Object?> get props => [username, schoolCode];
}
