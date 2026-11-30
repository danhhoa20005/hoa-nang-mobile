part of 'chat_contacts_bloc.dart';

final class ChatContactsState extends Equatable {
  const ChatContactsState({
    this.status = LoadStatus.initial,
    this.contacts = const [],
    this.query = '',
    this.failure,
    this.lastUpdated,
    this.openStatus = SubmitStatus.idle,
    this.openingKey,
    this.openedConversationId,
    this.openFailure,
  });

  final LoadStatus status;
  final List<ChatContact> contacts;
  final String query;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus openStatus;

  /// Liên hệ đang được mở (hiển thị tiến trình trên đúng dòng).
  final String? openingKey;
  final String? openedConversationId;
  final Failure? openFailure;

  List<ChatContact> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return contacts;
    return contacts
        .where(
          (c) =>
              c.fullName.toLowerCase().contains(q) ||
              c.studentName.toLowerCase().contains(q) ||
              c.className.toLowerCase().contains(q),
        )
        .toList();
  }

  ChatContactsState copyWith({
    LoadStatus? status,
    List<ChatContact>? contacts,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? openStatus,
    String? openingKey,
    String? openedConversationId,
    Failure? openFailure,
    bool clearOpenFailure = false,
  }) {
    return ChatContactsState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      openStatus: openStatus ?? this.openStatus,
      openingKey: openingKey ?? this.openingKey,
      openedConversationId: openedConversationId ?? this.openedConversationId,
      openFailure: clearOpenFailure ? null : (openFailure ?? this.openFailure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    contacts,
    query,
    failure,
    lastUpdated,
    openStatus,
    openingKey,
    openedConversationId,
    openFailure,
  ];
}
