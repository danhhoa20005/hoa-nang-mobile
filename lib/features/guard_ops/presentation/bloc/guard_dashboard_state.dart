part of 'guard_dashboard_bloc.dart';

/// Trạng thái màn hình Tab 1 — Trực cổng hôm nay (`GuardHomePage` — G01 + G11).
class GuardDashboardState extends Equatable {
  const GuardDashboardState({
    this.status = LoadStatus.initial,
    this.dateKey = '',
    this.supportStaffOnly = false,
    this.guardModuleEnabled = true,
    this.activeEmergency,
    this.emergencyFailure,
    this.summary,
    this.visitorsInside = const [],
    this.openIncidents = const [],
    this.todayDeliveries = const [],
    this.liveEvents = const [],
    this.scheduledPickups = const [],
    this.handovers = const [],
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String dateKey;
  final bool supportStaffOnly;
  final bool guardModuleEnabled;
  final GuardEmergencyMode? activeEmergency;
  final Failure? emergencyFailure;
  final GuardDashboardSummary? summary;
  final List<GuardVisitor> visitorsInside;
  final List<GuardIncident> openIncidents;
  final List<GuardSupplierDelivery> todayDeliveries;
  final List<GuardLiveScanEvent> liveEvents;
  final List<GuardPickupRecord> scheduledPickups;
  final List<GuardShiftHandover> handovers;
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

  List<GuardShiftHandover> get effectiveHandovers =>
      handovers.isNotEmpty ? handovers : (summary?.handovers ?? const <GuardShiftHandover>[]);

  int get pendingHandoversCount => effectiveHandovers.where((h) => h.isPending).length;

  GuardShiftHandover? get latestHandover => effectiveHandovers.isEmpty ? null : effectiveHandovers.first;

  List<GuardPickupRecord> get pendingScheduledPickups =>
      scheduledPickups.where((p) => p.isScheduled).toList(growable: false);

  int get waitingPickupsCount => pendingScheduledPickups.length;

  List<GuardPickupRecord> get verificationPickups =>
      pendingScheduledPickups.where((p) => p.requiresExtraVerification).toList(growable: false);

  List<GuardIncident> get verificationIncidents =>
      openIncidents.where((inc) => inc.isVerificationAlert).toList(growable: false);

  int get verificationQueueCount => verificationPickups.length + verificationIncidents.length;

  GuardDashboardState copyWith({
    LoadStatus? status,
    String? dateKey,
    bool? supportStaffOnly,
    bool? guardModuleEnabled,
    GuardEmergencyMode? activeEmergency,
    bool clearEmergency = false,
    Failure? emergencyFailure,
    bool clearEmergencyFailure = false,
    GuardDashboardSummary? summary,
    List<GuardVisitor>? visitorsInside,
    List<GuardIncident>? openIncidents,
    List<GuardSupplierDelivery>? todayDeliveries,
    List<GuardLiveScanEvent>? liveEvents,
    List<GuardPickupRecord>? scheduledPickups,
    List<GuardShiftHandover>? handovers,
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
    guardModuleEnabled: guardModuleEnabled ?? this.guardModuleEnabled,
    activeEmergency: clearEmergency ? null : (activeEmergency ?? this.activeEmergency),
    emergencyFailure: clearEmergencyFailure ? null : (emergencyFailure ?? this.emergencyFailure),
    summary: summary ?? this.summary,
    visitorsInside: visitorsInside ?? this.visitorsInside,
    openIncidents: openIncidents ?? this.openIncidents,
    todayDeliveries: todayDeliveries ?? this.todayDeliveries,
    liveEvents: liveEvents ?? this.liveEvents,
    scheduledPickups: scheduledPickups ?? this.scheduledPickups,
    handovers: handovers ?? this.handovers,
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
    guardModuleEnabled,
    activeEmergency,
    emergencyFailure,
    summary,
    visitorsInside,
    openIncidents,
    todayDeliveries,
    liveEvents,
    scheduledPickups,
    handovers,
    failure,
    submitStatus,
    submitFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
