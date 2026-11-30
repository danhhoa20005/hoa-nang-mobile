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
  });

  final LoadStatus status;
  final List<Conversation> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final String query;
  final Failure? failure;
  final DateTime? lastUpdated;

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
    );
  }

  @override
  List<Object?> get props => [status, items, page, hasMore, loadingMore, query, failure, lastUpdated];
}
