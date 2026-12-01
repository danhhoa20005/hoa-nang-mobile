part of 'chat_contacts_bloc.dart';

sealed class ChatContactsEvent extends Equatable {
  const ChatContactsEvent();

  @override
  List<Object?> get props => [];
}

final class ChatContactsStarted extends ChatContactsEvent {
  const ChatContactsStarted();
}

final class ChatContactsSearchChanged extends ChatContactsEvent {
  const ChatContactsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ChatContactOpened extends ChatContactsEvent {
  const ChatContactOpened(this.contact);

  final ChatContact contact;

  @override
  List<Object?> get props => [contact];
}
