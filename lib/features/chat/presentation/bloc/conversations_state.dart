part of 'conversations_bloc.dart';

final class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.query = '',
    this.failure,
    this.lastUpdated,
    this.archivingIds = const {},
    this.actionFailure,
    this.actionTick = 0,
    this.archiveSuccessTick = 0,
  });

  final LoadStatus status;
  final List<Conversation> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final String query;
  final Failure? failure;
  final DateTime? lastUpdated;
  final Set<String> archivingIds;
  final Failure? actionFailure;
  final int actionTick;
  final int archiveSuccessTick;

  /// Hội thoại khớp từ khóa tìm kiếm (lọc trên dữ liệu đã tải).
  List<Conversation> get visible => query.trim().isEmpty ? items : items.where((c) => c.matches(query)).toList();

  ConversationsState copyWith({
    LoadStatus? status,
    List<Conversation>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    Set<String>? archivingIds,
    Failure? actionFailure,
    bool clearActionFailure = false,
    int? actionTick,
    int? archiveSuccessTick,
  }) {
    return ConversationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      archivingIds: archivingIds ?? this.archivingIds,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      actionTick: actionTick ?? this.actionTick,
      archiveSuccessTick: archiveSuccessTick ?? this.archiveSuccessTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    hasMore,
    loadingMore,
    query,
    failure,
    lastUpdated,
    archivingIds,
    actionFailure,
    actionTick,
    archiveSuccessTick,
  ];
}
