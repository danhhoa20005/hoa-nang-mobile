part of 'conversations_bloc.dart';

final class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = LoadStatus.initial,
    this.showArchived = false,
    this.unreadOnly = false,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.query = '',
    this.studentFilter,
    this.classFilter,
    this.failure,
    this.lastUpdated,
    this.archivingIds = const {},
    this.actionFailure,
    this.actionTick = 0,
    this.archiveSuccessTick = 0,
    this.lastArchivedState,
  });

  final LoadStatus status;
  final bool showArchived;
  final bool unreadOnly;
  final List<Conversation> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final String query;
  final String? studentFilter;
  final String? classFilter;
  final Failure? failure;
  final DateTime? lastUpdated;
  final Set<String> archivingIds;
  final Failure? actionFailure;
  final int actionTick;
  final int archiveSuccessTick;

  /// Trạng thái `archived` của thao tác lưu trữ/bỏ lưu trữ gần nhất (`true` = lưu trữ, `false` = khôi phục).
  final bool? lastArchivedState;

  /// Số cuộc trò chuyện đang có tin nhắn chưa đọc trong danh sách hiện tại.
  int get unreadConversationsCount => items.where((c) => c.unreadCount > 0).length;

  /// Danh sách tên lớp có trong dữ liệu hiện tại (dùng cho chip lọc Giáo viên).
  List<String> get availableClasses {
    final classes = <String>{};
    for (final item in items) {
      final cls = item.className.trim();
      if (cls.isNotEmpty) classes.add(cls);
    }
    final sorted = classes.toList()..sort();
    return sorted;
  }

  /// Danh sách tên bé có trong hội thoại hiện tại (dùng kết hợp cho Phụ huynh nhiều con).
  List<String> get availableStudentNames {
    final names = <String>{};
    for (final item in items) {
      final name = item.studentName.trim();
      if (name.isNotEmpty) names.add(name);
    }
    final sorted = names.toList()..sort();
    return sorted;
  }

  /// Hội thoại khớp từ khóa tìm kiếm, lọc chưa đọc và chip lọc bé/lớp (ưu tiên hội thoại chưa đọc lên đầu).
  List<Conversation> get visible {
    final unread = <Conversation>[];
    final read = <Conversation>[];
    for (final c in items) {
      if (unreadOnly && c.unreadCount <= 0) continue;
      if (studentFilter != null && studentFilter!.isNotEmpty) {
        if (c.studentName.trim() != studentFilter && c.studentId != studentFilter) continue;
      }
      if (classFilter != null && classFilter!.isNotEmpty) {
        if (c.className.trim() != classFilter) continue;
      }
      if (query.trim().isNotEmpty && !c.matches(query)) continue;
      if (c.unreadCount > 0) {
        unread.add(c);
      } else {
        read.add(c);
      }
    }
    return List<Conversation>.unmodifiable([...unread, ...read]);
  }

  ConversationsState copyWith({
    LoadStatus? status,
    bool? showArchived,
    bool? unreadOnly,
    List<Conversation>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    String? query,
    String? studentFilter,
    bool clearStudentFilter = false,
    String? classFilter,
    bool clearClassFilter = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    Set<String>? archivingIds,
    Failure? actionFailure,
    bool clearActionFailure = false,
    int? actionTick,
    int? archiveSuccessTick,
    bool? lastArchivedState,
  }) {
    return ConversationsState(
      status: status ?? this.status,
      showArchived: showArchived ?? this.showArchived,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      query: query ?? this.query,
      studentFilter: clearStudentFilter ? null : (studentFilter ?? this.studentFilter),
      classFilter: clearClassFilter ? null : (classFilter ?? this.classFilter),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      archivingIds: archivingIds ?? this.archivingIds,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      actionTick: actionTick ?? this.actionTick,
      archiveSuccessTick: archiveSuccessTick ?? this.archiveSuccessTick,
      lastArchivedState: lastArchivedState ?? this.lastArchivedState,
    );
  }

  @override
  List<Object?> get props => [
    status,
    showArchived,
    unreadOnly,
    items,
    page,
    hasMore,
    loadingMore,
    query,
    studentFilter,
    classFilter,
    failure,
    lastUpdated,
    archivingIds,
    actionFailure,
    actionTick,
    archiveSuccessTick,
    lastArchivedState,
  ];
}
