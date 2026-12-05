part of 'conversations_bloc.dart';

final class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = LoadStatus.initial,
    this.showArchived = false,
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

  /// Hội thoại khớp từ khóa tìm kiếm và chip lọc bé/lớp (lọc trên dữ liệu đã tải).
  List<Conversation> get visible => items
      .where((c) {
        if (studentFilter != null && studentFilter!.isNotEmpty) {
          if (c.studentName.trim() != studentFilter && c.studentId != studentFilter) return false;
        }
        if (classFilter != null && classFilter!.isNotEmpty) {
          if (c.className.trim() != classFilter) return false;
        }
        return query.trim().isEmpty || c.matches(query);
      })
      .toList(growable: false);

  ConversationsState copyWith({
    LoadStatus? status,
    bool? showArchived,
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
