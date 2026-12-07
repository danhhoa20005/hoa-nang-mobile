part of 'chat_contacts_bloc.dart';

final class ChatContactsState extends Equatable {
  const ChatContactsState({
    this.status = LoadStatus.initial,
    this.contacts = const [],
    this.query = '',
    this.classFilter,
    this.studentFilter,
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
  final String? classFilter;
  final String? studentFilter;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus openStatus;

  /// Liên hệ đang được mở (hiển thị tiến trình trên đúng dòng).
  final String? openingKey;
  final String? openedConversationId;
  final Failure? openFailure;

  /// Danh sách tên lớp có trong danh bạ hiện tại.
  List<String> get availableClasses {
    final classes = <String>{};
    for (final c in contacts) {
      final cls = c.className.trim();
      if (cls.isNotEmpty) classes.add(cls);
    }
    final sorted = classes.toList()..sort();
    return sorted;
  }

  /// Danh sách tên học sinh có trong danh bạ hiện tại.
  List<String> get availableStudentNames {
    final names = <String>{};
    for (final c in contacts) {
      final name = c.studentName.trim();
      if (name.isNotEmpty) names.add(name);
    }
    final sorted = names.toList()..sort();
    return sorted;
  }

  List<ChatContact> get visible {
    final q = query.trim().toLowerCase();
    return contacts
        .where((c) {
          if (classFilter != null && classFilter!.isNotEmpty && c.className.trim() != classFilter) {
            return false;
          }
          if (studentFilter != null && studentFilter!.isNotEmpty && c.studentName.trim() != studentFilter) {
            return false;
          }
          if (q.isEmpty) return true;
          return c.fullName.toLowerCase().contains(q) ||
              c.studentName.toLowerCase().contains(q) ||
              c.className.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  ChatContactsState copyWith({
    LoadStatus? status,
    List<ChatContact>? contacts,
    String? query,
    String? classFilter,
    bool clearClassFilter = false,
    String? studentFilter,
    bool clearStudentFilter = false,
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
      classFilter: clearClassFilter ? null : (classFilter ?? this.classFilter),
      studentFilter: clearStudentFilter ? null : (studentFilter ?? this.studentFilter),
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
    classFilter,
    studentFilter,
    failure,
    lastUpdated,
    openStatus,
    openingKey,
    openedConversationId,
    openFailure,
  ];
}
