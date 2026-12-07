part of 'parent_home_bloc.dart';

/// Trạng thái độc lập của từng section trên trang chủ phụ huynh.
final class HomeSectionState<T> extends Equatable {
  const HomeSectionState({this.status = LoadStatus.initial, this.data, this.failure, this.updatedAt});

  final LoadStatus status;
  final T? data;
  final Failure? failure;
  final DateTime? updatedAt;

  HomeSectionState<T> toLoadingOrRefreshing(bool keepContent) {
    if (keepContent && status.hasContent) {
      return HomeSectionState<T>(status: LoadStatus.refreshing, data: data, updatedAt: updatedAt);
    }
    return HomeSectionState<T>(status: LoadStatus.loading);
  }

  HomeSectionState<T> onFailure(Failure failure, {required bool keepContent}) {
    if (keepContent && status.hasContent) {
      return HomeSectionState<T>(status: LoadStatus.success, data: data, failure: failure, updatedAt: updatedAt);
    }
    return HomeSectionState<T>(status: LoadStatus.failure, failure: failure);
  }

  @override
  List<Object?> get props => [status, data, failure, updatedAt];
}

final class ParentHomeState extends Equatable {
  const ParentHomeState({
    this.studentId,
    this.classroomId,
    this.unreadCount = 0,
    this.attendance = const HomeSectionState(),
    this.personalCare = const HomeSectionState(),
    this.classCare = const HomeSectionState(),
    this.todayPickup = const HomeSectionState(),
    this.care = const HomeSectionState(),
    this.menu = const HomeSectionState(),
    this.tuition = const HomeSectionState(),
    this.announcements = const HomeSectionState(),
    this.isRefreshing = false,
    this.refreshFailure,
    this.lastUpdated,
  });

  final String? studentId;
  final String? classroomId;
  final int unreadCount;
  final HomeSectionState<TodayAttendance> attendance;
  final HomeSectionState<TodayPersonalCare> personalCare;
  final HomeSectionState<TodayClassCare> classCare;
  final HomeSectionState<TodayPickupStatus> todayPickup;
  final HomeSectionState<TodayCareSummary> care;
  final HomeSectionState<TodayMenuSummary> menu;
  final HomeSectionState<TuitionDueSummary> tuition;
  final HomeSectionState<List<HomeAnnouncementItem>> announcements;
  final bool isRefreshing;
  final Failure? refreshFailure;
  final DateTime? lastUpdated;

  ParentHomeState copyWith({
    String? studentId,
    String? classroomId,
    int? unreadCount,
    HomeSectionState<TodayAttendance>? attendance,
    HomeSectionState<TodayPersonalCare>? personalCare,
    HomeSectionState<TodayClassCare>? classCare,
    HomeSectionState<TodayPickupStatus>? todayPickup,
    HomeSectionState<TodayCareSummary>? care,
    HomeSectionState<TodayMenuSummary>? menu,
    HomeSectionState<TuitionDueSummary>? tuition,
    HomeSectionState<List<HomeAnnouncementItem>>? announcements,
    bool? isRefreshing,
    Failure? refreshFailure,
    bool clearRefreshFailure = false,
    DateTime? lastUpdated,
  }) {
    return ParentHomeState(
      studentId: studentId ?? this.studentId,
      classroomId: classroomId ?? this.classroomId,
      unreadCount: unreadCount ?? this.unreadCount,
      attendance: attendance ?? this.attendance,
      personalCare: personalCare ?? this.personalCare,
      classCare: classCare ?? this.classCare,
      todayPickup: todayPickup ?? this.todayPickup,
      care: care ?? this.care,
      menu: menu ?? this.menu,
      tuition: tuition ?? this.tuition,
      announcements: announcements ?? this.announcements,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    classroomId,
    unreadCount,
    attendance,
    personalCare,
    classCare,
    todayPickup,
    care,
    menu,
    tuition,
    announcements,
    isRefreshing,
    refreshFailure,
    lastUpdated,
  ];
}
