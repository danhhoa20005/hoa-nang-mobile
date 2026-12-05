part of 'announcements_bloc.dart';

sealed class AnnouncementsEvent extends Equatable {
  const AnnouncementsEvent();

  @override
  List<Object?> get props => [];
}

final class AnnouncementsStarted extends AnnouncementsEvent {
  const AnnouncementsStarted({this.classroomId, this.childClassroomId});

  final String? classroomId;

  /// Lớp của bé đang chọn khi người dùng là Phụ huynh (tự tải kèm ngày có Sổ bé).
  final String? childClassroomId;

  @override
  List<Object?> get props => [classroomId, childClassroomId];
}

final class AnnouncementsClassroomChanged extends AnnouncementsEvent {
  const AnnouncementsClassroomChanged(this.classroomId);

  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

/// Phụ huynh đổi bé đang chọn trên `ChildSelectorBloc` (`43.4`).
final class AnnouncementsParentChildChanged extends AnnouncementsEvent {
  const AnnouncementsParentChildChanged(this.childClassroomId);

  final String? childClassroomId;

  @override
  List<Object?> get props => [childClassroomId];
}

/// Phụ huynh chuyển chip giữa "Theo lớp của bé" và "Tất cả thông báo".
final class AnnouncementsParentFilterModeChanged extends AnnouncementsEvent {
  const AnnouncementsParentFilterModeChanged({required this.filterByChildClass});

  final bool filterByChildClass;

  @override
  List<Object?> get props => [filterByChildClass];
}

final class AnnouncementsRefreshed extends AnnouncementsEvent {
  const AnnouncementsRefreshed();
}

/// Hiển thị thêm đoạn thông báo cũ hơn (`36.2`).
final class AnnouncementsLoadMoreRequested extends AnnouncementsEvent {
  const AnnouncementsLoadMoreRequested();
}
