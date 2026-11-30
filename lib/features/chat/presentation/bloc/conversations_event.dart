part of 'conversations_bloc.dart';

sealed class ConversationsEvent extends Equatable {
  const ConversationsEvent();

  @override
  List<Object?> get props => [];
}

final class ConversationsStarted extends ConversationsEvent {
  const ConversationsStarted();
}

final class ConversationsRefreshed extends ConversationsEvent {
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
