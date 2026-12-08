part of 'unread_badges_bloc.dart';

sealed class UnreadBadgesEvent extends Equatable {
  const UnreadBadgesEvent();

  @override
  List<Object?> get props => [];
}

/// Làm mới số chưa đọc từ máy chủ theo đúng quyền vai trò và `enabledModules`.
final class UnreadBadgesRefreshed extends UnreadBadgesEvent {
  const UnreadBadgesRefreshed({this.notificationsEnabled, this.chatEnabled});

  final bool? notificationsEnabled;
  final bool? chatEnabled;

  @override
  List<Object?> get props => [notificationsEnabled, chatEnabled];
}

/// Cập nhật ngữ cảnh phiên (vai trò, danh sách con được phép xem, phân hệ đang bật) để lọc thông báo an toàn.
final class UnreadSessionContextUpdated extends UnreadBadgesEvent {
  const UnreadSessionContextUpdated({
    required this.role,
    this.position = '',
    this.allowedStudentIds,
    this.enabledModules = const {},
    this.moduleGateConfigured = false,
  });

  final UserRole role;
  final String position;
  final Set<String>? allowedStudentIds;
  final Set<String> enabledModules;
  final bool moduleGateConfigured;

  @override
  List<Object?> get props => [role, position, allowedStudentIds, enabledModules, moduleGateConfigured];
}

/// Đồng bộ tức thì số thông báo chưa đọc sau khi `NotificationsPage` đánh dấu đã đọc.
final class UnreadNotificationsSynced extends UnreadBadgesEvent {
  const UnreadNotificationsSynced(this.unreadCount);

  final int unreadCount;

  @override
  List<Object?> get props => [unreadCount];
}

/// Đồng bộ tức thì số tin nhắn chưa đọc sau khi đọc/lưu trữ cuộc trò chuyện.
final class UnreadChatSynced extends UnreadBadgesEvent {
  const UnreadChatSynced(this.unreadCount, {this.clearedConversationId});

  final int unreadCount;
  final String? clearedConversationId;

  @override
  List<Object?> get props => [unreadCount, clearedConversationId];
}

/// Tạm dừng hoặc khôi phục bộ hẹn giờ đồng bộ nền khi ứng dụng rời/vào foreground (`AUD-10b`).
final class UnreadBadgesLifecycleChanged extends UnreadBadgesEvent {
  const UnreadBadgesLifecycleChanged({required this.paused});

  final bool paused;

  @override
  List<Object?> get props => [paused];
}

/// Sự kiện nội bộ kích hoạt bởi bộ hẹn giờ đồng bộ định kỳ.
final class _UnreadBadgesPollTicked extends UnreadBadgesEvent {
  const _UnreadBadgesPollTicked();
}
