part of 'guard_gate_pickup_bloc.dart';

/// Trạng thái Tab 2 — Cổng đón trẻ, QR & OTP (`GuardGatePickupPage`).
class GuardGatePickupState extends Equatable {
  const GuardGatePickupState({
    this.status = LoadStatus.initial,
    this.segment = GuardGateSegment.classroomRoster,
    this.dateKey = '',
    this.classrooms = const [],
    this.selectedClassroomId = '',
    this.roster,
    this.rosterLoading = false,
    this.rosterFailure,
    this.scheduledPickups = const [],
    this.searchQuery = '',
    this.students = const [],
    this.studentsPage = 1,
    this.studentsHasMore = false,
    this.studentsLoading = false,
    this.studentsLoadingMore = false,
    this.searchFailure,
    this.gateEvents = const [],
    this.qrResult,
    this.otpChallenge,
    this.verifiedOtpPickup,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.unknownOutcome = false,
    this.unknownOutcomeMessage,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final GuardGateSegment segment;
  final String dateKey;
  final List<GuardClassroom> classrooms;
  final String selectedClassroomId;
  final GuardPickupRoster? roster;
  final bool rosterLoading;
  final Failure? rosterFailure;
  final List<GuardPickupRecord> scheduledPickups;
  final String searchQuery;
  final List<GuardStudentSummary> students;
  final int studentsPage;
  final bool studentsHasMore;
  final bool studentsLoading;
  final bool studentsLoadingMore;
  final Failure? searchFailure;
  final List<GuardGateEvent> gateEvents;
  final GuardQrResolveResult? qrResult;
  final GuardPickupOtpChallenge? otpChallenge;
  final GuardPickupRecord? verifiedOtpPickup;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  /// SECURITY (E07 Unknown Write): `true` khi thao tác ghi cổng/bàn giao/OTP/hoàn tác
  /// gặp [TimeoutFailure] hoặc [NetworkFailure] — buộc bảo vệ tải lại trạng thái server
  /// trước khi gửi lại để tránh ghi trùng.
  final bool unknownOutcome;
  final String? unknownOutcomeMessage;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;

  GuardGatePickupState copyWith({
    LoadStatus? status,
    GuardGateSegment? segment,
    String? dateKey,
    List<GuardClassroom>? classrooms,
    String? selectedClassroomId,
    GuardPickupRoster? roster,
    bool clearRoster = false,
    bool? rosterLoading,
    Failure? rosterFailure,
    bool clearRosterFailure = false,
    List<GuardPickupRecord>? scheduledPickups,
    String? searchQuery,
    List<GuardStudentSummary>? students,
    int? studentsPage,
    bool? studentsHasMore,
    bool? studentsLoading,
    bool? studentsLoadingMore,
    Failure? searchFailure,
    bool clearSearchFailure = false,
    List<GuardGateEvent>? gateEvents,
    GuardQrResolveResult? qrResult,
    bool clearQrResult = false,
    GuardPickupOtpChallenge? otpChallenge,
    bool clearOtpChallenge = false,
    GuardPickupRecord? verifiedOtpPickup,
    bool clearVerifiedOtpPickup = false,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    bool? unknownOutcome,
    String? unknownOutcomeMessage,
    bool clearUnknownOutcome = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => GuardGatePickupState(
    status: status ?? this.status,
    segment: segment ?? this.segment,
    dateKey: dateKey ?? this.dateKey,
    classrooms: classrooms ?? this.classrooms,
    selectedClassroomId: selectedClassroomId ?? this.selectedClassroomId,
    roster: clearRoster ? null : (roster ?? this.roster),
    rosterLoading: rosterLoading ?? this.rosterLoading,
    rosterFailure: clearRosterFailure ? null : (rosterFailure ?? this.rosterFailure),
    scheduledPickups: scheduledPickups ?? this.scheduledPickups,
    searchQuery: searchQuery ?? this.searchQuery,
    students: students ?? this.students,
    studentsPage: studentsPage ?? this.studentsPage,
    studentsHasMore: studentsHasMore ?? this.studentsHasMore,
    studentsLoading: studentsLoading ?? this.studentsLoading,
    studentsLoadingMore: studentsLoadingMore ?? this.studentsLoadingMore,
    searchFailure: clearSearchFailure ? null : (searchFailure ?? this.searchFailure),
    gateEvents: gateEvents ?? this.gateEvents,
    qrResult: clearQrResult ? null : (qrResult ?? this.qrResult),
    otpChallenge: clearOtpChallenge ? null : (otpChallenge ?? this.otpChallenge),
    verifiedOtpPickup: clearVerifiedOtpPickup ? null : (verifiedOtpPickup ?? this.verifiedOtpPickup),
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    unknownOutcome: clearUnknownOutcome ? false : (unknownOutcome ?? this.unknownOutcome),
    unknownOutcomeMessage: clearUnknownOutcome ? null : (unknownOutcomeMessage ?? this.unknownOutcomeMessage),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    segment,
    dateKey,
    classrooms,
    selectedClassroomId,
    roster,
    rosterLoading,
    rosterFailure,
    scheduledPickups,
    searchQuery,
    students,
    studentsPage,
    studentsHasMore,
    studentsLoading,
    studentsLoadingMore,
    searchFailure,
    gateEvents,
    qrResult,
    otpChallenge,
    verifiedOtpPickup,
    failure,
    submitStatus,
    submitFailure,
    unknownOutcome,
    unknownOutcomeMessage,
    feedbackMessage,
    lastUpdated,
  ];
}
