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

final class ConversationsMoreRequested extends ConversationsEvent {
  const ConversationsMoreRequested();
}

final class ConversationsSearchChanged extends ConversationsEvent {
  const ConversationsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Lưu trữ hoặc bỏ lưu trữ một cuộc trò chuyện trên máy chủ (HN-009).
final class ConversationArchiveRequested extends ConversationsEvent {
  const ConversationArchiveRequested(this.conversationId, {this.archived = true});

  final String conversationId;
  final bool archived;

  @override
  List<Object?> get props => [conversationId, archived];
}
