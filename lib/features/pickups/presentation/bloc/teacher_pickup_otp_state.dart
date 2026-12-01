part of 'teacher_pickup_otp_bloc.dart';

final class TeacherPickupOtpState extends Equatable {
  const TeacherPickupOtpState({
    this.searchStatus = LoadStatus.initial,
    this.searchResults = const [],
    this.searchFailure,
    this.selectedStudent,
    this.requestStatus = SubmitStatus.idle,
    this.challenge,
    this.verifyStatus = SubmitStatus.idle,
    this.verifiedRecord,
    this.actionFailure,
  });

  final LoadStatus searchStatus;
  final List<PickupStudentSearchItem> searchResults;
  final Failure? searchFailure;
  final PickupStudentSearchItem? selectedStudent;
  final SubmitStatus requestStatus;
  final PickupOtpChallenge? challenge;
  final SubmitStatus verifyStatus;
  final PickupRecord? verifiedRecord;
  final Failure? actionFailure;

  bool get isWaitingOtp => challenge != null && verifiedRecord == null;

  TeacherPickupOtpState copyWith({
    LoadStatus? searchStatus,
    List<PickupStudentSearchItem>? searchResults,
    Failure? searchFailure,
    bool clearSearchFailure = false,
    PickupStudentSearchItem? selectedStudent,
    SubmitStatus? requestStatus,
    PickupOtpChallenge? challenge,
    bool clearChallenge = false,
    SubmitStatus? verifyStatus,
    PickupRecord? verifiedRecord,
    bool clearVerified = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) => TeacherPickupOtpState(
    searchStatus: searchStatus ?? this.searchStatus,
    searchResults: searchResults ?? this.searchResults,
    searchFailure: clearSearchFailure ? null : (searchFailure ?? this.searchFailure),
    selectedStudent: selectedStudent ?? this.selectedStudent,
    requestStatus: requestStatus ?? this.requestStatus,
    challenge: clearChallenge ? null : (challenge ?? this.challenge),
    verifyStatus: verifyStatus ?? this.verifyStatus,
    verifiedRecord: clearVerified ? null : (verifiedRecord ?? this.verifiedRecord),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
  );

  @override
  List<Object?> get props => [
    searchStatus,
    searchResults,
    searchFailure,
    selectedStudent,
    requestStatus,
    challenge,
    verifyStatus,
    verifiedRecord,
    actionFailure,
  ];
}
