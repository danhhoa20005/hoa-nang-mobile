part of 'internal_notices_bloc.dart';

/// Trạng thái danh sách thông báo nội bộ có phân trang.
final class InternalNoticesState extends Equatable {
  const InternalNoticesState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final List<InternalNotice> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final DateTime? lastUpdated;

  InternalNoticesState copyWith({
    LoadStatus? status,
    List<InternalNotice>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return InternalNoticesState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, items, page, hasMore, loadingMore, failure, lastUpdated];
}
