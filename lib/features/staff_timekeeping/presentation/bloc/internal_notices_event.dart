part of 'internal_notices_bloc.dart';

/// Sự kiện tải danh sách thông báo nội bộ (`/hr/internal/my-announcements`).
sealed class InternalNoticesEvent extends Equatable {
  const InternalNoticesEvent();

  @override
  List<Object?> get props => [];
}

final class InternalNoticesLoaded extends InternalNoticesEvent {
  const InternalNoticesLoaded();
}

final class InternalNoticesRefreshed extends InternalNoticesEvent {
  const InternalNoticesRefreshed();
}

final class InternalNoticesLoadMore extends InternalNoticesEvent {
  const InternalNoticesLoadMore();
}
