part of 'conversations_bloc.dart';

sealed class ConversationsEvent extends Equatable {
  const ConversationsEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm sự kiện tải/làm mới danh sách hội thoại trong cùng bucket `restartable()`.
sealed class ConversationsLoadEvent extends ConversationsEvent {
  const ConversationsLoadEvent();
}

final class ConversationsStarted extends ConversationsLoadEvent {
  const ConversationsStarted();
}

final class ConversationsRefreshed extends ConversationsLoadEvent {
  const ConversationsRefreshed();
}

/// Chuyển giữa chế độ Hộp thư (`false`) và Đã lưu trữ (`true`).
final class ConversationsArchiveFilterChanged extends ConversationsLoadEvent {
  const ConversationsArchiveFilterChanged(this.showArchived);

  final bool showArchived;

  @override
  List<Object?> get props => [showArchived];
}

final class ConversationsMoreRequested extends ConversationsEvent {
  const ConversationsMoreRequested();
}

final class ConversationsSearchChanged extends ConversationsEvent {
  const ConversationsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Bật/tắt chế độ chỉ xem các cuộc trò chuyện đang có tin nhắn chưa đọc.
final class ConversationsUnreadOnlyChanged extends ConversationsEvent {
  const ConversationsUnreadOnlyChanged(this.unreadOnly);

  final bool unreadOnly;

  @override
  List<Object?> get props => [unreadOnly];
}

/// Lọc hội thoại theo bé đang chọn dành cho Phụ huynh nhiều con (`null` = tất cả các bé).
final class ConversationsStudentFilterChanged extends ConversationsEvent {
  const ConversationsStudentFilterChanged(this.studentFilter);

  final String? studentFilter;

  @override
  List<Object?> get props => [studentFilter];
}

/// Lọc hội thoại theo lớp dành cho Giáo viên (`null` = tất cả các lớp).
final class ConversationsClassFilterChanged extends ConversationsEvent {
  const ConversationsClassFilterChanged(this.classFilter);

  final String? classFilter;

  @override
  List<Object?> get props => [classFilter];
}

/// Lưu trữ hoặc bỏ lưu trữ một cuộc trò chuyện trên máy chủ (HN-009).
final class ConversationArchiveRequested extends ConversationsEvent {
  const ConversationArchiveRequested(this.conversationId, {this.archived = true});

  final String conversationId;
  final bool archived;

  @override
  List<Object?> get props => [conversationId, archived];
}
