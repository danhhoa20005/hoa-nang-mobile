part of 'chat_thread_bloc.dart';

sealed class ChatThreadEvent extends Equatable {
  const ChatThreadEvent();

  @override
  List<Object?> get props => [];
}

/// Mở luồng tin nhắn. [myUserId] lấy từ phiên đăng nhập (xác định tin của mình).
final class ChatThreadStarted extends ChatThreadEvent {
  const ChatThreadStarted({required this.conversationId, required this.myUserId});

  final String conversationId;
  final String myUserId;

  @override
  List<Object?> get props => [conversationId, myUserId];
}

final class ChatThreadRefreshed extends ChatThreadEvent {
  const ChatThreadRefreshed();
}

/// Cuộn lên đầu: tải tin cũ hơn theo cursor `before`.
final class ChatOlderRequested extends ChatThreadEvent {
  const ChatOlderRequested();
}

/// Nhóm sự kiện gửi tin — đăng ký chung một handler droppable để không gửi trùng.
sealed class ChatOutgoingEvent extends ChatThreadEvent {
  const ChatOutgoingEvent();
}

final class ChatMessageSubmitted extends ChatOutgoingEvent {
  const ChatMessageSubmitted(this.body);

  final String body;

  @override
  List<Object?> get props => [body];
}

/// Người dùng CHỦ ĐỘNG bấm "Gửi lại" cho tin gửi lỗi.
final class ChatMessageRetried extends ChatOutgoingEvent {
  const ChatMessageRetried(this.localKey);

  final String localKey;

  @override
  List<Object?> get props => [localKey];
}

/// Bỏ tin gửi lỗi khỏi màn hình (không gọi server).
final class ChatFailedMessageDiscarded extends ChatThreadEvent {
  const ChatFailedMessageDiscarded(this.localKey);

  final String localKey;

  @override
  List<Object?> get props => [localKey];
}

/// Nhóm sửa/xóa tin của mình — xử lý tuần tự.
sealed class ChatMessageActionEvent extends ChatThreadEvent {
  const ChatMessageActionEvent(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

final class ChatMessageEdited extends ChatMessageActionEvent {
  const ChatMessageEdited(super.messageId, this.body);

  final String body;

  @override
  List<Object?> get props => [messageId, body];
}

final class ChatMessageDeleted extends ChatMessageActionEvent {
  const ChatMessageDeleted(super.messageId);
}

final class ChatMessageReported extends ChatMessageActionEvent {
  const ChatMessageReported(super.messageId, {required this.reason, this.note = ''});

  final String reason;
  final String note;

  @override
  List<Object?> get props => [messageId, reason, note];
}

/// Nhịp polling foreground (do Timer trong BLoC phát).
final class ChatPollTicked extends ChatThreadEvent {
  const ChatPollTicked();
}

/// Tín hiệu làm mới từ bên ngoài (push foreground `onMessage` hoặc luồng realtime sau này — MF-19/MF-25).
///
/// NOTE: Chỉ kích hoạt đồng bộ REST đã gộp (coalesced) khi màn hình đang hiển thị và khớp
/// [conversationId] (hoặc [conversationId] rỗng = làm mới hội thoại đang mở).
final class ChatThreadExternalInvalidated extends ChatThreadEvent {
  const ChatThreadExternalInvalidated({this.conversationId});

  final String? conversationId;

  @override
  List<Object?> get props => [conversationId];
}

/// Màn hình hiện/ẩn (app foreground/background) — dừng hoặc tiếp tục polling.
final class ChatThreadVisibilityChanged extends ChatThreadEvent {
  const ChatThreadVisibilityChanged({required this.visible});

  final bool visible;

  @override
  List<Object?> get props => [visible];
}

/// Nhóm thao tác kiểm soát trạng thái hội thoại (lưu trữ hoặc chặn/bỏ chặn 1:1).
sealed class ChatConversationModerationEvent extends ChatThreadEvent {
  const ChatConversationModerationEvent();
}

/// Lưu trữ hoặc khôi phục cuộc trò chuyện hiện tại qua API thật (HN-009).
final class ChatConversationArchived extends ChatConversationModerationEvent {
  const ChatConversationArchived({this.archived = true});

  final bool archived;

  @override
  List<Object?> get props => [archived];
}

/// Chặn hoặc bỏ chặn gửi tin nhắn 1:1 với người đối diện qua `/chat/blocks*` (`HN9-013`).
final class ChatUserBlockToggled extends ChatConversationModerationEvent {
  const ChatUserBlockToggled({required this.blockedUserId, required this.blocked, this.reason = 'other'});

  final String blockedUserId;
  final bool blocked;
  final String reason;

  @override
  List<Object?> get props => [blockedUserId, blocked, reason];
}

/// Nội bộ: xác nhận đánh dấu đã đọc thành công để đồng bộ badge chưa đọc (HN-021).
final class _ChatMarkReadConfirmed extends ChatThreadEvent {
  const _ChatMarkReadConfirmed();
}
