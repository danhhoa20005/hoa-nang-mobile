import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import 'app_paths.dart';

/// Quyết định chuyển hướng dựa trên phiên — hàm thuần để kiểm thử.
///
/// SECURITY: Chặn điều hướng trái vai trò (kể cả deep link): phụ huynh không
/// thể mở `/teacher/...` và ngược lại. Đây chỉ là lớp UI; backend vẫn kiểm
/// quyền từng request.
String? resolveRedirect(AuthState auth, String location, {bool needsOnboarding = false}) {
  final atSplash = location == AppPaths.splash;
  final atLogin = location == AppPaths.login;
  final atOnboarding = location == AppPaths.onboarding;
  final atBrandKit = location == AppPaths.brandKit;
  switch (auth.status) {
    case AuthStatus.unknown:
      return atSplash ? null : AppPaths.splash;
    case AuthStatus.unauthenticated:
      // Lỗi mạng khi khôi phục phiên: ở lại splash để thử lại, không đá về login.
      if (auth.restoreFailure != null) return atSplash ? null : AppPaths.splash;
      if (needsOnboarding && !atBrandKit) return atOnboarding ? null : AppPaths.onboarding;
      return (atLogin || atOnboarding || atBrandKit) ? null : AppPaths.login;
    case AuthStatus.authenticated:
      final role = auth.role ?? UserRole.unsupported;
      if (role == UserRole.unsupported) {
        return location == AppPaths.unsupportedRole ? null : AppPaths.unsupportedRole;
      }
      if (atSplash || atLogin || location == AppPaths.unsupportedRole) return AppPaths.homeFor(role);
      if (atOnboarding || atBrandKit || location == AppPaths.changePassword || location == AppPaths.personalProfile) {
        return null;
      }
      final ownPrefix = AppPaths.prefixFor(role);
      final isOwn = location == ownPrefix || location.startsWith('$ownPrefix/');
      return isOwn ? null : AppPaths.homeFor(role);
  }
}
