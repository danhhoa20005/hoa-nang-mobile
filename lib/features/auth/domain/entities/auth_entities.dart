import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';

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
    this.employeeCode = '',
    this.position = '',
    this.departmentName = '',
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
  final String employeeCode;
  final String position;
  final String departmentName;

  String get displayName => fullName.isNotEmpty ? fullName : username;

  AuthUser copyWith({String? fullName, String? phone, String? email}) => AuthUser(
    id: id,
    username: username,
    role: role,
    rawRole: rawRole,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    linkedStudentIds: linkedStudentIds,
    campus: campus,
    employeeCode: employeeCode,
    position: position,
    departmentName: departmentName,
  );

  @override
  List<Object?> get props => [
    id,
    username,
    role,
    rawRole,
    fullName,
    phone,
    email,
    linkedStudentIds,
    campus,
    employeeCode,
    position,
    departmentName,
  ];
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
    this.campuses = const [],
  });

  final String id;
  final String code;
  final String name;
  final String status;
  final List<String> enabledModules;
  final bool moduleGateConfigured;
  final List<String> campuses;

  /// Module có được bật cho trường không. Khi trường chưa cấu hình gate thì
  /// backend cho phép mọi module (đối chiếu `schoolAuthMiddleware.js:229`).
  bool isModuleEnabled(String key) => !moduleGateConfigured || enabledModules.contains(key);

  /// Khớp quy tắc `{ anyOf: [...] }` của `schoolAuthMiddleware.js:50-58`.
  bool isAnyModuleEnabled(Iterable<String> keys) => !moduleGateConfigured || keys.any(enabledModules.contains);

  @override
  List<Object?> get props => [id, code, name, status, enabledModules, moduleGateConfigured, campuses];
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

/// Trạng thái thu hồi phiên trên máy chủ khi đăng xuất (HN-R02).
enum RemoteRevocationStatus {
  /// Không cần gọi máy chủ (ví dụ phiên đã bị thu hồi hoặc xóa cục bộ thuần).
  notRequested,

  /// Máy chủ xác nhận đã thu hồi phiên (hoặc toàn bộ thiết bị nếu `allDevices`).
  confirmed,

  /// Chưa xác định được kết quả phía máy chủ (mất mạng hoặc quá thời gian chờ).
  unconfirmed,

  /// Máy chủ báo lỗi khi xử lý thu hồi phiên.
  failed,
}

/// Kết quả trung thực của thao tác đăng xuất cục bộ và thu hồi phiên từ xa.
final class LogoutOutcome extends Equatable {
  const LogoutOutcome({
    required this.localSessionCleared,
    required this.remoteRevocation,
    this.allDevices = false,
    this.failure,
  });

  final bool localSessionCleared;
  final RemoteRevocationStatus remoteRevocation;
  final bool allDevices;
  final Failure? failure;

  bool get isFullyConfirmed => localSessionCleared && remoteRevocation == RemoteRevocationStatus.confirmed;

  @override
  List<Object?> get props => [localSessionCleared, remoteRevocation, allDevices, failure];
}
