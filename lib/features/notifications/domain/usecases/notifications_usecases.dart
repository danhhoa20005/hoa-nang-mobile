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

  if (clean == '/pickups' || clean.startsWith('/pickups/')) {
    return role == UserRole.parent
        ? const NotificationNavTarget(path: '/parent/pickup', action: NotificationNavAction.go)
        : const NotificationNavTarget(path: '/teacher/pickups', action: NotificationNavAction.push);
  }
  if (clean == '/attendance/leave-requests' || clean == '/attendance/leaves') {
    return NotificationNavTarget(
      path: role == UserRole.teacher ? '/teacher/leave-requests' : '/parent/leave-requests',
      action: NotificationNavAction.push,
    );
  }
  if (clean == '/chat' || clean.startsWith('/chat/')) {
    return NotificationNavTarget(
      path: role == UserRole.teacher ? '/teacher/messages' : '/parent/messages',
      action: NotificationNavAction.go,
    );
  }
  if (clean == '/attendance') {
    return NotificationNavTarget(
      path: role == UserRole.teacher ? '/teacher/attendance' : '/parent/attendance',
      action: NotificationNavAction.push,
    );
  }
  if (clean == '/nutrition') {
    return NotificationNavTarget(
      path: role == UserRole.teacher ? '/teacher/menu' : '/parent/menu',
      action: NotificationNavAction.push,
    );
  }
  if (clean == '/parent-feedback' && role == UserRole.parent) {
    return const NotificationNavTarget(path: '/parent/feedback', action: NotificationNavAction.push);
  }
  if (clean == '/student-profile-change-requests' && role == UserRole.parent) {
    return const NotificationNavTarget(path: '/parent/profile-requests', action: NotificationNavAction.push);
  }
  if (clean == '/internal-notices' && role == UserRole.teacher) {
    if (tab == 'timesheets' || (notification.metadata['timesheetId']?.isNotEmpty ?? false)) {
      return const NotificationNavTarget(path: '/teacher/timesheets', action: NotificationNavAction.push);
    }
    return const NotificationNavTarget(path: '/teacher/internal-notices', action: NotificationNavAction.push);
  }
  if (clean == '/my-staffing' && role == UserRole.teacher) {
    return const NotificationNavTarget(path: '/teacher/schedule', action: NotificationNavAction.push);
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
