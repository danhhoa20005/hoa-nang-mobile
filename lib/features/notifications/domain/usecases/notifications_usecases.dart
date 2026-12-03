import 'package:equatable/equatable.dart';

import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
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

/// Ánh xạ `notification.link` sang route nội bộ theo danh sách cho phép (allowlist).
///
/// SECURITY: Không bao giờ mở URL web ngoài, scheme lạ, path ngoài quyền vai trò
/// hoặc route chưa hỗ trợ trên mobile. Link lạ trả `null` để màn hình chỉ hiện chi tiết.
NotificationNavTarget? resolveNotificationLink(AppNotification notification, UserRole role) {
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
  final tab = uri.queryParameters['tab']?.toLowerCase();
  final rolePrefix = switch (role) {
    UserRole.parent => '/parent',
    UserRole.teacher => '/teacher',
    UserRole.principal => '/principal',
    UserRole.chef => '/chef',
    UserRole.accountant => '/accountant',
    UserRole.hr => '/hr',
    UserRole.guard => '/guard',
    UserRole.unsupported => '',
  };

  if (clean == '/pickups' || clean.startsWith('/pickups/')) {
    return switch (role) {
      UserRole.parent => const NotificationNavTarget(path: '/parent/pickup', action: NotificationNavAction.go),
      UserRole.teacher => const NotificationNavTarget(path: '/teacher/pickups', action: NotificationNavAction.push),
      UserRole.guard => const NotificationNavTarget(path: '/guard/gate', action: NotificationNavAction.go),
      UserRole.principal => const NotificationNavTarget(
        path: '/principal/operations',
        action: NotificationNavAction.go,
      ),
      _ => null,
    };
  }
  if (clean == '/attendance/leave-requests' || clean == '/attendance/leaves') {
    return switch (role) {
      UserRole.parent => const NotificationNavTarget(
        path: '/parent/leave-requests',
        action: NotificationNavAction.push,
      ),
      UserRole.teacher => const NotificationNavTarget(
        path: '/teacher/leave-requests',
        action: NotificationNavAction.push,
      ),
      UserRole.principal => const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go),
      _ => null,
    };
  }
  if ((clean == '/chat' || clean.startsWith('/chat/')) && role.canUseChat) {
    return NotificationNavTarget(
      path: role == UserRole.teacher ? '/teacher/messages' : '/parent/messages',
      action: NotificationNavAction.go,
    );
  }
  if (clean == '/attendance') {
    return switch (role) {
      UserRole.parent => const NotificationNavTarget(path: '/parent/attendance', action: NotificationNavAction.push),
      UserRole.teacher => const NotificationNavTarget(path: '/teacher/attendance', action: NotificationNavAction.push),
      UserRole.principal => const NotificationNavTarget(
        path: '/principal/operations',
        action: NotificationNavAction.go,
      ),
      UserRole.hr => const NotificationNavTarget(path: '/hr/attendance', action: NotificationNavAction.go),
      _ => null,
    };
  }
  if (clean == '/nutrition' || clean.startsWith('/nutrition/')) {
    return switch (role) {
      UserRole.parent => const NotificationNavTarget(path: '/parent/menu', action: NotificationNavAction.push),
      UserRole.teacher => const NotificationNavTarget(path: '/teacher/menu', action: NotificationNavAction.push),
      UserRole.chef => const NotificationNavTarget(path: '/chef/home', action: NotificationNavAction.go),
      UserRole.principal => const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go),
      _ => null,
    };
  }
  if (clean == '/parent-feedback') {
    if (role == UserRole.parent) {
      return const NotificationNavTarget(path: '/parent/feedback', action: NotificationNavAction.push);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/operations', action: NotificationNavAction.go);
    }
    return null;
  }
  if (clean == '/student-profile-change-requests') {
    if (role == UserRole.parent) {
      return const NotificationNavTarget(path: '/parent/profile-requests', action: NotificationNavAction.push);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go);
    }
    return null;
  }
  if (clean == '/internal-notices' && role.isInternalStaff) {
    if (tab == 'timesheets' || (notification.metadata['timesheetId']?.isNotEmpty ?? false)) {
      return NotificationNavTarget(path: '$rolePrefix/timesheets', action: NotificationNavAction.push);
    }
    return NotificationNavTarget(path: '$rolePrefix/internal-notices', action: NotificationNavAction.push);
  }
  if (clean == '/my-staffing' && role.isInternalStaff) {
    return NotificationNavTarget(path: '$rolePrefix/schedule', action: NotificationNavAction.push);
  }
  if ((clean == '/principal' || clean == '/principal/tasks') && role.isInternalStaff) {
    final taskAction = role == UserRole.chef ? NotificationNavAction.go : NotificationNavAction.push;
    if (notification.metadata['taskId']?.isNotEmpty ?? false) {
      return NotificationNavTarget(path: '$rolePrefix/tasks', action: taskAction);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/home', action: NotificationNavAction.go);
    }
    return NotificationNavTarget(path: '$rolePrefix/tasks', action: taskAction);
  }
  if (clean == '/guard' || clean.startsWith('/guard/')) {
    if (role == UserRole.guard) {
      return const NotificationNavTarget(path: '/guard/safety', action: NotificationNavAction.go);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/operations', action: NotificationNavAction.go);
    }
    return null;
  }
  if (clean == '/finance' || clean.startsWith('/finance/')) {
    if (role == UserRole.accountant) {
      return const NotificationNavTarget(path: '/accountant/home', action: NotificationNavAction.go);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go);
    }
    return null;
  }
  if (clean == '/hr' || clean.startsWith('/hr/')) {
    if (role == UserRole.hr) {
      return const NotificationNavTarget(path: '/hr/home', action: NotificationNavAction.go);
    }
    if (role == UserRole.principal) {
      return const NotificationNavTarget(path: '/principal/approvals', action: NotificationNavAction.go);
    }
    if (role == UserRole.accountant && tab == 'payroll') {
      return const NotificationNavTarget(path: '/accountant/expenses', action: NotificationNavAction.go);
    }
    return null;
  }
  if (clean == '/parent-portal' && role == UserRole.parent) {
    return _resolveParentPortal(notification.metadata, uri.queryParameters);
  }
  return null;
}

NotificationNavTarget? _resolveParentPortal(Map<String, String> meta, Map<String, String> query) {
  bool hasKey(String key) => (meta[key]?.isNotEmpty ?? false) || (query[key]?.isNotEmpty ?? false);

  if (hasKey('announcementId')) {
    return const NotificationNavTarget(path: '/parent/announcements', action: NotificationNavAction.push);
  }
  if (hasKey('careReportId') || hasKey('dailyReportId')) {
    return const NotificationNavTarget(path: '/parent/care', action: NotificationNavAction.go);
  }
  if (hasKey('attendanceId')) {
    return const NotificationNavTarget(path: '/parent/attendance', action: NotificationNavAction.push);
  }
  if (hasKey('feedbackId')) {
    return const NotificationNavTarget(path: '/parent/feedback', action: NotificationNavAction.push);
  }
  if (hasKey('profileChangeRequestId')) {
    return const NotificationNavTarget(path: '/parent/profile-requests', action: NotificationNavAction.push);
  }
  return null;
}
