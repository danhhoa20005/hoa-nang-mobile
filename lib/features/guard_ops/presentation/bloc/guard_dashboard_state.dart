part of 'guard_dashboard_bloc.dart';

/// Trạng thái màn hình Tab 1 — Trực cổng hôm nay (`GuardHomePage`).
class GuardDashboardState extends Equatable {
  const GuardDashboardState({
    this.status = LoadStatus.initial,
    this.dateKey = '',
    this.supportStaffOnly = false,
    this.activeEmergency,
    this.summary,
    this.visitorsInside = const [],
    this.openIncidents = const [],
    this.todayDeliveries = const [],
    this.liveEvents = const [],
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String dateKey;
  final bool supportStaffOnly;
  final GuardEmergencyMode? activeEmergency;
  final GuardDashboardSummary? summary;
  final List<GuardVisitor> visitorsInside;
  final List<GuardIncident> openIncidents;
  final List<GuardSupplierDelivery> todayDeliveries;
  final List<GuardLiveScanEvent> liveEvents;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  int get visitorsInsideCount =>
      visitorsInside.isNotEmpty ? visitorsInside.length : (summary?.visitorsInsideCount ?? 0);

  int get openIncidentsCount => openIncidents.isNotEmpty ? openIncidents.length : (summary?.openIncidentsCount ?? 0);

  int get todayDeliveriesCount => todayDeliveries.length;

  int get insideDeliveriesCount => todayDeliveries.where((d) => d.isInside).length;

  int get pendingHandoversCount => summary?.pendingHandoversCount ?? 0;

  GuardDashboardState copyWith({
    LoadStatus? status,
    String? dateKey,
    bool? supportStaffOnly,
    GuardEmergencyMode? activeEmergency,
    bool clearEmergency = false,
    GuardDashboardSummary? summary,
    List<GuardVisitor>? visitorsInside,
    List<GuardIncident>? openIncidents,
    List<GuardSupplierDelivery>? todayDeliveries,
    List<GuardLiveScanEvent>? liveEvents,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => GuardDashboardState(
    status: status ?? this.status,
    dateKey: dateKey ?? this.dateKey,
    supportStaffOnly: supportStaffOnly ?? this.supportStaffOnly,
    activeEmergency: clearEmergency ? null : (activeEmergency ?? this.activeEmergency),
    summary: summary ?? this.summary,
    visitorsInside: visitorsInside ?? this.visitorsInside,
    openIncidents: openIncidents ?? this.openIncidents,
    todayDeliveries: todayDeliveries ?? this.todayDeliveries,
    liveEvents: liveEvents ?? this.liveEvents,
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    dateKey,
    supportStaffOnly,
    activeEmergency,
    summary,
    visitorsInside,
    openIncidents,
    todayDeliveries,
    liveEvents,
    failure,
    submitStatus,
    submitFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
