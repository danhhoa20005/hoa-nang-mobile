import 'package:equatable/equatable.dart';

import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../entities/notification_item.dart';
import '../repositories/notifications_repository.dart';

class GetNotifications {
  const GetNotifications(this._repo);
  final NotificationsRepository _repo;

  static const int pageSize = 20;

  Future<Result<NotificationPage>> call({int page = 1, bool unreadOnly = false, Cancellation? cancellation}) =>
      _repo.getNotifications(page: page, limit: pageSize, unreadOnly: unreadOnly, cancellation: cancellation);
}

class MarkNotificationRead {
  const MarkNotificationRead(this._repo);
  final NotificationsRepository _repo;

  Future<Result<void>> call(String id) => _repo.markRead(id);
}

class MarkAllNotificationsRead {
  const MarkAllNotificationsRead(this._repo);
  final NotificationsRepository _repo;

  Future<Result<void>> call() => _repo.markAllRead();
}

/// Kiểu điều hướng go_router tương ứng cho đường dẫn đích.
enum NotificationNavAction { go, push }

/// Đích điều hướng nội bộ an toàn sau khi ánh xạ trường `link` của thông báo.
final class NotificationNavTarget extends Equatable {
  const NotificationNavTarget({required this.path, required this.action});

  final String path;
  final NotificationNavAction action;

  @override
  List<Object?> get props => [path, action];
}

typedef _LinkMatch = ({NotificationNavTarget target, List<String> anyOf});

const _nonSecuritySupportPositions = {'nurse', 'cleaner', 'maintenance', 'driver'};

/// Ánh xạ `notification.link` sang route nội bộ theo danh sách cho phép (allowlist).
///
/// SECURITY: Không bao giờ mở URL web ngoài, scheme lạ, path ngoài quyền vai trò,
/// chức danh (`vice_principal`, nhân viên hỗ trợ không trực cổng), phân hệ đang tắt
/// hoặc route chưa hỗ trợ trên mobile. Link không hợp lệ trả `null`.
NotificationNavTarget? resolveNotificationLink(
  AppNotification notification,
  UserRole role, {
  String position = '',
  bool isVicePrincipal = false,
  bool isNonSecuritySupportStaff = false,
  bool Function(String moduleKey)? isModuleEnabled,
}) {
  if (role == UserRole.unsupported) return null;
  final raw = notification.link.trim();
  if (raw.isEmpty || !raw.startsWith('/') || raw.startsWith('//') || raw.contains('://')) {
    return null;
  }

  final uri = Uri.tryParse(raw);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;

  final normalized = uri.path.toLowerCase();
  final clean = normalized.length > 1 && normalized.endsWith('/')
      ? normalized.substring(0, normalized.length - 1)
      : normalized;
  final effectiveIsVp = isVicePrincipal || (role == UserRole.principal && position == 'vice_principal');
  final effectiveIsSupport =
      isNonSecuritySupportStaff || (role == UserRole.guard && _nonSecuritySupportPositions.contains(position));

  final match =
      _resolveCareAndAcademic(
        clean,
        role,
        isVp: effectiveIsVp,
        isSupport: effectiveIsSupport,
        notification: notification,
        uri: uri,
      ) ??
      _resolveStaffAndOps(
        clean,
        role,
        isVp: effectiveIsVp,
        isSupport: effectiveIsSupport,
        notification: notification,
        tab: uri.queryParameters['tab']?.toLowerCase(),
      );
  if (match == null) return null;
  if (isModuleEnabled != null && match.anyOf.isNotEmpty && !match.anyOf.any(isModuleEnabled)) {
    return null;
  }
  return match.target;
}

String _rolePrefix(UserRole role) => switch (role) {
  UserRole.parent => '/parent',
  UserRole.teacher => '/teacher',
  UserRole.principal => '/principal',
  UserRole.chef => '/chef',
  UserRole.accountant => '/accountant',
  UserRole.hr => '/hr',
  UserRole.guard => '/guard',
  UserRole.unsupported => '',
};

_LinkMatch _go(String path, [List<String> anyOf = const []]) =>
    (target: NotificationNavTarget(path: path, action: NotificationNavAction.go), anyOf: anyOf);

_LinkMatch _push(String path, [List<String> anyOf = const []]) =>
    (target: NotificationNavTarget(path: path, action: NotificationNavAction.push), anyOf: anyOf);

_LinkMatch? _resolveCareAndAcademic(
  String clean,
  UserRole role, {
  required bool isVp,
  required bool isSupport,
  required AppNotification notification,
  required Uri uri,
}) {
  if (clean == '/pickups' || clean.startsWith('/pickups/')) {
    return _resolvePickups(role, isSupport: isSupport);
  }
  if (clean == '/attendance/leave-requests' || clean == '/attendance/leaves') {
    return switch (role) {
      UserRole.parent => _push('/parent/leave-requests', const [TenantModules.attendance]),
      UserRole.teacher => _push('/teacher/leave-requests', const [TenantModules.attendance]),
      UserRole.principal => _go(isVp ? '/principal/approvals' : '/principal/operations', const [
        TenantModules.attendance,
      ]),
      _ => null,
    };
  }
  if ((clean == '/chat' || clean.startsWith('/chat/')) && role.canUseChat) {
    final prefix = role == UserRole.teacher ? '/teacher/messages' : '/parent/messages';
    final metaConvId = (notification.metadata['conversationId']?.toString() ?? '').trim();
    final pathConvId = clean.startsWith('/chat/conversations/')
        ? uri.pathSegments.last.trim()
        : (clean.startsWith('/chat/') && uri.pathSegments.length == 2 ? uri.pathSegments.last.trim() : '');
    final convId = metaConvId.isNotEmpty ? metaConvId : pathConvId;
    if (convId.isNotEmpty && RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(convId)) {
      return _push('$prefix/$convId', const [TenantModules.chat]);
    }
    return _go(prefix, const [TenantModules.chat]);
  }
  if (clean == '/attendance') {
    return switch (role) {
      UserRole.parent => _push('/parent/attendance', const [TenantModules.attendance]),
      UserRole.teacher => _push('/teacher/attendance', const [TenantModules.attendance]),
      UserRole.principal => _go('/principal/operations', const [TenantModules.attendance]),
      UserRole.hr => _go('/hr/attendance', const [TenantModules.timekeeping, TenantModules.hr]),
      _ => null,
    };
  }
  if (clean == '/nutrition' || clean.startsWith('/nutrition/')) {
    return switch (role) {
      UserRole.parent => _push('/parent/menu', const [TenantModules.nutrition]),
      UserRole.teacher => _push('/teacher/menu', const [TenantModules.nutrition]),
      UserRole.chef => _go('/chef/home', const [TenantModules.nutrition]),
      UserRole.principal => _go('/principal/approvals', const [TenantModules.nutrition]),
      _ => null,
    };
  }
  return _resolveParentCommunity(clean, role, isVp: isVp, notification: notification, uri: uri);
}

_LinkMatch? _resolvePickups(UserRole role, {required bool isSupport}) => switch (role) {
  UserRole.parent => _go('/parent/pickup', const [TenantModules.pickups]),
  UserRole.teacher => _push('/teacher/pickups', const [TenantModules.pickups]),
  UserRole.guard =>
    isSupport ? _go('/guard/home') : _go('/guard/gate', const [TenantModules.guard, TenantModules.pickups]),
  UserRole.principal => _go('/principal/operations', const [TenantModules.pickups]),
  _ => null,
};

_LinkMatch? _resolveParentCommunity(
  String clean,
  UserRole role, {
  required bool isVp,
  required AppNotification notification,
  required Uri uri,
}) {
  if (clean == '/parent-feedback') {
    if (role == UserRole.parent) return _push('/parent/feedback', const [TenantModules.feedback]);
    if (role == UserRole.principal) return _go('/principal/operations', const [TenantModules.feedback]);
    return null;
  }
  if (clean == '/student-profile-change-requests') {
    if (role == UserRole.parent) return _push('/parent/profile-requests', TenantModules.profileRequestsAnyOf);
    if (role == UserRole.principal) {
      return _go(isVp ? '/principal/approvals' : '/principal/operations', TenantModules.profileRequestsAnyOf);
    }
    return null;
  }
  if (clean == '/parent-portal' && role == UserRole.parent) {
    return _resolveParentPortal(notification.metadata, uri.queryParameters);
  }
  return null;
}

_LinkMatch? _resolveStaffAndOps(
  String clean,
  UserRole role, {
  required bool isVp,
  required bool isSupport,
  required AppNotification notification,
  required String? tab,
}) {
  final prefix = _rolePrefix(role);
  if (clean == '/internal-notices' && role.isInternalStaff) {
    if (tab == 'timesheets' || (notification.metadata['timesheetId']?.isNotEmpty ?? false)) {
      return _push('$prefix/timesheets', TenantModules.hrInternalAnyOf);
    }
    return _push('$prefix/internal-notices', TenantModules.hrInternalAnyOf);
  }
  if (clean == '/my-staffing' && role.isInternalStaff) {
    return _push('$prefix/schedule', const [TenantModules.hr]);
  }
  if ((clean == '/principal' || clean == '/principal/tasks') && role.isInternalStaff) {
    final taskAction = role == UserRole.chef ? NotificationNavAction.go : NotificationNavAction.push;
    if (notification.metadata['taskId']?.isNotEmpty ?? false) {
      return (
        target: NotificationNavTarget(path: '$prefix/tasks', action: taskAction),
        anyOf: const [TenantModules.reports],
      );
    }
    if (role == UserRole.principal) return _go('/principal/home');
    return (
      target: NotificationNavTarget(path: '$prefix/tasks', action: taskAction),
      anyOf: const [TenantModules.reports],
    );
  }
  if (clean == '/guard' || clean.startsWith('/guard/')) {
    if (role == UserRole.guard) {
      return isSupport ? _go('/guard/home') : _go('/guard/safety', const [TenantModules.guard]);
    }
    if (role == UserRole.principal) return _go('/principal/operations', const [TenantModules.guard]);
    return null;
  }
  if (clean == '/finance' || clean.startsWith('/finance/')) {
    return _resolveFinance(role, isVp: isVp);
  }
  if (clean == '/hr' || clean.startsWith('/hr/')) {
    return _resolveHr(clean, role, isVp: isVp, tab: tab);
  }
  return null;
}

_LinkMatch? _resolveFinance(UserRole role, {required bool isVp}) => switch (role) {
  UserRole.parent => _push('/parent/tuition', const [TenantModules.finance]),
  UserRole.accountant => _go('/accountant/home', const [TenantModules.finance]),
  UserRole.principal => isVp ? null : _go('/principal/approvals', const [TenantModules.finance]),
  _ => null,
};

_LinkMatch? _resolveHr(String clean, UserRole role, {required bool isVp, required String? tab}) {
  final prefix = _rolePrefix(role);
  if (clean == '/hr/leave-requests' || clean.startsWith('/hr/leave-requests/')) {
    if (role == UserRole.hr) return _go('/hr/home', const [TenantModules.hr, TenantModules.accounts]);
    if (role == UserRole.principal) return _go('/principal/approvals', const [TenantModules.hr]);
    return role.isInternalStaff ? _push('$prefix/staff-leave', const [TenantModules.hr]) : null;
  }
  if (clean == '/hr/payroll' || clean.startsWith('/hr/payroll/')) {
    if (role == UserRole.hr) return _go('/hr/home', const [TenantModules.hr, TenantModules.accounts]);
    if (role == UserRole.principal && !isVp) return _go('/principal/approvals', const [TenantModules.hr]);
    return role.isInternalStaff ? _push('$prefix/payroll', const [TenantModules.hr]) : null;
  }
  if (role == UserRole.hr) return _go('/hr/home', const [TenantModules.hr, TenantModules.accounts]);
  if (role == UserRole.principal) {
    if (isVp && tab == 'payroll') return null;
    return _go('/principal/approvals', const [TenantModules.hr]);
  }
  if (role == UserRole.accountant && tab == 'payroll') {
    return _go('/accountant/expenses', const [TenantModules.finance, TenantModules.hr]);
  }
  return null;
}

_LinkMatch? _resolveParentPortal(Map<String, String> meta, Map<String, String> query) {
  bool hasKey(String key) => (meta[key]?.isNotEmpty ?? false) || (query[key]?.isNotEmpty ?? false);
  final tab = (query['tab'] ?? meta['tab'] ?? '').trim().toLowerCase();

  if (hasKey('announcementId') || tab == 'announcements') {
    return _push('/parent/announcements', TenantModules.announcementsAnyOf);
  }
  if (hasKey('careReportId') || hasKey('dailyReportId') || tab == 'care') {
    return _go('/parent/care', const [TenantModules.dailyCare]);
  }
  if (hasKey('attendanceId') || tab == 'attendance') {
    return _push('/parent/attendance', const [TenantModules.attendance]);
  }
  if (hasKey('feedbackId') || tab == 'feedback') {
    return _push('/parent/feedback', const [TenantModules.feedback]);
  }
  if (hasKey('profileChangeRequestId') || tab == 'profile-requests') {
    return _push('/parent/profile-requests', TenantModules.profileRequestsAnyOf);
  }
  if (hasKey('invoiceId') || tab == 'tuition' || tab == 'finance') {
    return _push('/parent/tuition', const [TenantModules.finance]);
  }
  return null;
}
