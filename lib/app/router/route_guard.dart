import 'package:flutter/foundation.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import 'app_paths.dart';

const _rolePrefixes = <String>[
  AppPaths.parentPrefix,
  AppPaths.teacherPrefix,
  AppPaths.principalPrefix,
  AppPaths.chefPrefix,
  AppPaths.accountantPrefix,
  AppPaths.hrPrefix,
  AppPaths.guardPrefix,
];

const _guardSecurityOnlyPaths = <String>{AppPaths.guardGate, AppPaths.guardLogs, AppPaths.guardSafety};

/// Các tab gốc trong 7 `StatefulShellRoute` vốn đã bọc `TenantModuleGate` bên trong
/// để giữ nguyên thanh điều hướng đáy khi phân hệ bị tắt.
const _shellTabPaths = <String>{
  AppPaths.parentHome,
  AppPaths.parentCare,
  AppPaths.parentPickup,
  AppPaths.parentMessages,
  AppPaths.parentAccount,
  AppPaths.teacherHome,
  AppPaths.teacherClass,
  AppPaths.teacherCare,
  AppPaths.teacherMessages,
  AppPaths.teacherAccount,
  AppPaths.principalHome,
  AppPaths.principalApprovals,
  AppPaths.principalOperations,
  AppPaths.principalReports,
  AppPaths.principalAccount,
  AppPaths.chefHome,
  AppPaths.chefMenus,
  AppPaths.chefInventory,
  AppPaths.chefTasks,
  AppPaths.chefAccount,
  AppPaths.accountantHome,
  AppPaths.accountantTuition,
  AppPaths.accountantExpenses,
  AppPaths.accountantCashbook,
  AppPaths.accountantAccount,
  AppPaths.hrHome,
  AppPaths.hrStaffing,
  AppPaths.hrAttendance,
  AppPaths.hrPayroll,
  AppPaths.hrAccount,
  AppPaths.guardHome,
  AppPaths.guardGate,
  AppPaths.guardLogs,
  AppPaths.guardSafety,
  AppPaths.guardAccount,
};

/// Trả về danh sách khóa `TenantModules` (quy tắc `anyOf`) bắt buộc phải bật cho [path],
/// hoặc `null` nếu đường dẫn không phụ thuộc phân hệ cụ thể.
///
/// Khớp 100% với cấu hình module trong 7 shell và Facebook Menu để chặn deep link / push
/// thẳng vào màn hình feature độc lập khi SuperAdmin tắt phân hệ (tránh gọi API 403 thừa).
List<String>? requiredModulesForPath(String path) {
  final rawPath = (Uri.tryParse(path)?.path ?? path).trim().toLowerCase();
  if (rawPath.isEmpty) return null;
  final clean = rawPath.length > 1 && rawPath.endsWith('/') ? rawPath.substring(0, rawPath.length - 1) : rawPath;

  if (clean.startsWith('/account/')) return null;
  if (clean == AppPaths.hrAttendance) return const [TenantModules.timekeeping, TenantModules.hr];
  if (clean == AppPaths.hrPayroll) return TenantModules.hrInternalAnyOf;

  final suffix = _stripRolePrefix(clean);
  if (_matches(suffix, '/attendance') || _matches(suffix, '/leave-requests')) return const [TenantModules.attendance];
  if (_matches(suffix, '/pickups') || suffix == '/pickup') return const [TenantModules.pickups];
  if (_matches(suffix, '/feedback')) return const [TenantModules.feedback];
  if (_matches(suffix, '/tuition')) return const [TenantModules.finance];
  if (_matches(suffix, '/profile-requests')) return TenantModules.profileRequestsAnyOf;
  if (_matches(suffix, '/announcements')) return TenantModules.announcementsAnyOf;
  if (_matches(suffix, '/notifications')) return const [TenantModules.notifications];
  if (_matches(suffix, '/menu')) return const [TenantModules.nutrition];
  if (_matches(suffix, '/health') || _matches(suffix, '/profile') || _matches(suffix, '/students')) {
    return const [TenantModules.students];
  }
  if (_matches(suffix, '/care/history')) return const [TenantModules.dailyCare];
  if (_matches(suffix, '/timekeeping')) return const [TenantModules.timekeeping];
  if (_matches(suffix, '/schedule') ||
      _matches(suffix, '/payroll') ||
      _matches(suffix, '/my-payroll') ||
      _matches(suffix, '/staff-leave')) {
    return const [TenantModules.hr];
  }
  if (_matches(suffix, '/timesheets') || _matches(suffix, '/internal-notices')) {
    return TenantModules.hrInternalAnyOf;
  }
  if (_matches(suffix, '/tasks')) return const [TenantModules.reports];
  if (_matches(suffix, '/chat') || _matches(suffix, '/contacts') || suffix.startsWith('/messages/')) {
    return const [TenantModules.chat];
  }
  return null;
}

String _stripRolePrefix(String clean) {
  for (final prefix in _rolePrefixes) {
    if (clean.startsWith('$prefix/')) return clean.substring(prefix.length);
  }
  return clean;
}

bool _matches(String path, String segment) => path == segment || path.startsWith('$segment/');

/// Quyết định chuyển hướng dựa trên phiên — hàm thuần để kiểm thử.
///
/// SECURITY: Chặn điều hướng trái vai trò (kể cả deep link), chặn nhân viên hỗ trợ
/// vào màn an ninh cổng và chặn mở trực tiếp các route feature thuộc phân hệ đang tắt.
/// Đây chỉ là lớp UI; backend vẫn kiểm quyền từng request.
String? resolveRedirect(AuthState auth, String location, {bool needsOnboarding = false, bool debugMode = kDebugMode}) {
  final atSplash = location == AppPaths.splash;
  final atLogin = location == AppPaths.login;
  final atOnboarding = location == AppPaths.onboarding;
  final atBrandKit = debugMode && location == AppPaths.brandKit;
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
      if (atOnboarding ||
          atBrandKit ||
          location == AppPaths.changePassword ||
          location == AppPaths.personalProfile ||
          location == AppPaths.personalProfileEdit ||
          location == AppPaths.moduleUnavailable) {
        return null;
      }
      final ownPrefix = AppPaths.prefixFor(role);
      final isOwn = location == ownPrefix || location.startsWith('$ownPrefix/');
      if (!isOwn) return AppPaths.homeFor(role);
      if (auth.session?.user.isNonSecuritySupportStaff == true && _guardSecurityOnlyPaths.contains(location)) {
        return AppPaths.guardHome;
      }
      if (!_shellTabPaths.contains(location)) {
        final requiredModules = requiredModulesForPath(location);
        final tenant = auth.session?.tenant;
        if (requiredModules != null && tenant != null && !tenant.isAnyModuleEnabled(requiredModules)) {
          return AppPaths.moduleUnavailable;
        }
      }
      return null;
  }
}
