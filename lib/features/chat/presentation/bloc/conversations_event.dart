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
