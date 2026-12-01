part of 'teacher_pickup_otp_bloc.dart';

final class TeacherPickupOtpState extends Equatable {
  const TeacherPickupOtpState({
    this.searchQuery = '',
    this.searchStatus = LoadStatus.initial,
    this.searchResults = const [],
    this.searchPage = 1,
    this.searchTotalPages = 1,
    this.isLoadingMore = false,
    this.searchFailure,
    this.selectedStudent,
    this.requestStatus = SubmitStatus.idle,
    this.challenge,
    this.verifyStatus = SubmitStatus.idle,
    this.verifiedRecord,
    this.actionFailure,
    this.isExpired = false,
    this.unknownOutcome = false,
  });

  final String searchQuery;
  final LoadStatus searchStatus;
  final List<PickupStudentSearchItem> searchResults;
  final int searchPage;
  final int searchTotalPages;
  final bool isLoadingMore;
  final Failure? searchFailure;
  final PickupStudentSearchItem? selectedStudent;
  final SubmitStatus requestStatus;
  final PickupOtpChallenge? challenge;
  final SubmitStatus verifyStatus;
  final PickupRecord? verifiedRecord;
  final Failure? actionFailure;

  /// `true` khi challenge hiện tại đã vượt quá `expiresAt`.
  final bool isExpired;

  /// `true` khi request/verify gặp timeout hoặc mất mạng (không chắc server đã xử lý chưa).
  final bool unknownOutcome;

  bool get isWaitingOtp => challenge != null && verifiedRecord == null;
  bool get isBusy => requestStatus == SubmitStatus.submitting || verifyStatus == SubmitStatus.submitting;
  bool get hasMoreSearchResults => searchPage < searchTotalPages;

  TeacherPickupOtpState copyWith({
    String? searchQuery,
    LoadStatus? searchStatus,
    List<PickupStudentSearchItem>? searchResults,
    int? searchPage,
    int? searchTotalPages,
    bool? isLoadingMore,
    Failure? searchFailure,
    bool clearSearchFailure = false,
    PickupStudentSearchItem? selectedStudent,
    bool clearSelectedStudent = false,
    SubmitStatus? requestStatus,
    PickupOtpChallenge? challenge,
    bool clearChallenge = false,
    SubmitStatus? verifyStatus,
    PickupRecord? verifiedRecord,
    bool clearVerified = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isExpired,
    bool? unknownOutcome,
  }) => TeacherPickupOtpState(
    searchQuery: searchQuery ?? this.searchQuery,
    searchStatus: searchStatus ?? this.searchStatus,
    searchResults: searchResults ?? this.searchResults,
    searchPage: searchPage ?? this.searchPage,
    searchTotalPages: searchTotalPages ?? this.searchTotalPages,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    searchFailure: clearSearchFailure ? null : (searchFailure ?? this.searchFailure),
    selectedStudent: clearSelectedStudent ? null : (selectedStudent ?? this.selectedStudent),
    requestStatus: requestStatus ?? this.requestStatus,
    challenge: clearChallenge ? null : (challenge ?? this.challenge),
    verifyStatus: verifyStatus ?? this.verifyStatus,
    verifiedRecord: clearVerified ? null : (verifiedRecord ?? this.verifiedRecord),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    isExpired: isExpired ?? this.isExpired,
    unknownOutcome: unknownOutcome ?? this.unknownOutcome,
  );

  @override
  List<Object?> get props => [
    searchQuery,
    searchStatus,
    searchResults,
    searchPage,
    searchTotalPages,
    isLoadingMore,
    searchFailure,
    selectedStudent,
    requestStatus,
    challenge,
    verifyStatus,
    verifiedRecord,
    actionFailure,
    isExpired,
    unknownOutcome,
  ];
}
