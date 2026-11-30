import '../../features/auth/domain/entities/auth_entities.dart';

/// Đường dẫn điều hướng cấp ứng dụng.
///
/// NOTE: Route của feature nằm trong `features/<f>/<f>_routes.dart` và luôn
/// bắt đầu bằng tiền tố vai trò `/parent` hoặc `/teacher` để router kiểm tra
/// quyền khi mở deep link.
abstract final class AppPaths {
  static const splash = '/';
  static const login = '/login';
  static const unsupportedRole = '/unsupported';
  static const changePassword = '/account/password';

  static const parentPrefix = '/parent';
  static const teacherPrefix = '/teacher';

  static const parentHome = '/parent/home';
  static const parentCare = '/parent/care';
  static const parentPickup = '/parent/pickup';
  static const parentMessages = '/parent/messages';
  static const parentAccount = '/parent/account';

  static const teacherHome = '/teacher/home';
  static const teacherClass = '/teacher/class';
  static const teacherCare = '/teacher/care';
  static const teacherMessages = '/teacher/messages';
  static const teacherAccount = '/teacher/account';

  static String prefixFor(UserRole role) => role == UserRole.teacher ? teacherPrefix : parentPrefix;

  static String homeFor(UserRole role) => role == UserRole.teacher ? teacherHome : parentHome;

  /// Ghép đường dẫn theo vai trò: `forRole(parent, '/notifications')` → `/parent/notifications`.
  static String forRole(UserRole role, String suffix) => '${prefixFor(role)}$suffix';
}
