part of 'teacher_home_bloc.dart';

final class TeacherHomeState extends Equatable {
  const TeacherHomeState({
    this.classroomId,
    this.unreadCount = 0,
    this.isRefreshing = false,
    this.classOverview = const SectionSlice(),
    this.todayCare = const SectionSlice(),
    this.pickup = const SectionSlice(),
    this.pendingLeaves = const SectionSlice(),
    this.dietaryAlerts = const SectionSlice(),
    this.operationalAlerts = const SectionSlice(),
    this.refreshFailure,
    this.lastUpdated,
  });

  final String? classroomId;
  final int unreadCount;
  final bool isRefreshing;
  final SectionSlice<ClassOverview> classOverview;
  final SectionSlice<TodayCareOverview> todayCare;
  final SectionSlice<PickupOverview> pickup;
  final SectionSlice<List<PendingLeaveItem>> pendingLeaves;
  final SectionSlice<DietaryAlertsOverview> dietaryAlerts;
  final SectionSlice<List<OperationalAlert>> operationalAlerts;
  final Failure? refreshFailure;
  final DateTime? lastUpdated;

  bool get isBusy =>
      isRefreshing ||
      classOverview.isBusy ||
      todayCare.isBusy ||
      pickup.isBusy ||
      pendingLeaves.isBusy ||
      dietaryAlerts.isBusy ||
      operationalAlerts.isBusy;

  TeacherHomeState copyWith({
    String? classroomId,
    int? unreadCount,
    bool? isRefreshing,
    SectionSlice<ClassOverview>? classOverview,
    SectionSlice<TodayCareOverview>? todayCare,
    SectionSlice<PickupOverview>? pickup,
    SectionSlice<List<PendingLeaveItem>>? pendingLeaves,
    SectionSlice<DietaryAlertsOverview>? dietaryAlerts,
    SectionSlice<List<OperationalAlert>>? operationalAlerts,
    Failure? refreshFailure,
    bool clearRefreshFailure = false,
    DateTime? lastUpdated,
  }) {
    return TeacherHomeState(
      classroomId: classroomId ?? this.classroomId,
      unreadCount: unreadCount ?? this.unreadCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      classOverview: classOverview ?? this.classOverview,
      todayCare: todayCare ?? this.todayCare,
      pickup: pickup ?? this.pickup,
      pendingLeaves: pendingLeaves ?? this.pendingLeaves,
      dietaryAlerts: dietaryAlerts ?? this.dietaryAlerts,
      operationalAlerts: operationalAlerts ?? this.operationalAlerts,
      refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    unreadCount,
    isRefreshing,
    classOverview,
    todayCare,
    pickup,
    pendingLeaves,
    dietaryAlerts,
    operationalAlerts,
    refreshFailure,
    lastUpdated,
  ];
}
