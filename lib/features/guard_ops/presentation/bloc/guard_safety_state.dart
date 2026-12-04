part of 'guard_safety_bloc.dart';

/// Trạng thái Tab 4 — Sự cố an ninh, Bàn giao ca & Khẩn cấp (`GuardIncidentsHandoverPage`).
class GuardSafetyState extends Equatable {
  const GuardSafetyState({
    this.status = LoadStatus.initial,
    this.segment = GuardSafetySegment.incidents,
    this.dateKey = '',
    this.activeEmergency,
    this.emergencyFailure,
    this.incidents = const [],
    this.handovers = const [],
    this.receivers = const [],
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.unknownOutcome = false,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final GuardSafetySegment segment;
  final String dateKey;
  final GuardEmergencyMode? activeEmergency;
  final Failure? emergencyFailure;
  final List<GuardIncident> incidents;
  final List<GuardShiftHandover> handovers;
  final List<GuardReceiver> receivers;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final bool unknownOutcome;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;
  int get openIncidentsCount => incidents.where((i) => !i.isClosed).length;
  int get pendingHandoversCount => handovers.where((h) => h.isPending).length;

  GuardSafetyState copyWith({
    LoadStatus? status,
    GuardSafetySegment? segment,
    String? dateKey,
    GuardEmergencyMode? activeEmergency,
    bool clearEmergency = false,
    Failure? emergencyFailure,
    bool clearEmergencyFailure = false,
    List<GuardIncident>? incidents,
    List<GuardShiftHandover>? handovers,
    List<GuardReceiver>? receivers,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    bool? unknownOutcome,
    bool clearUnknownOutcome = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => GuardSafetyState(
    status: status ?? this.status,
    segment: segment ?? this.segment,
    dateKey: dateKey ?? this.dateKey,
    activeEmergency: clearEmergency ? null : (activeEmergency ?? this.activeEmergency),
    emergencyFailure: clearEmergencyFailure ? null : (emergencyFailure ?? this.emergencyFailure),
    incidents: incidents ?? this.incidents,
    handovers: handovers ?? this.handovers,
    receivers: receivers ?? this.receivers,
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    unknownOutcome: clearUnknownOutcome ? false : (unknownOutcome ?? this.unknownOutcome),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    segment,
    dateKey,
    activeEmergency,
    emergencyFailure,
    incidents,
    handovers,
    receivers,
    failure,
    submitStatus,
    submitFailure,
    unknownOutcome,
    feedbackMessage,
    lastUpdated,
  ];
}
