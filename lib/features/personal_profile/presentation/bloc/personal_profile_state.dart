part of 'personal_profile_bloc.dart';

final class PersonalProfileState extends Equatable {
  const PersonalProfileState({
    this.status = LoadStatus.initial,
    this.profile,
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus status;
  final PersonalProfile? profile;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  PersonalProfileState copyWith({
    LoadStatus? status,
    PersonalProfile? profile,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) => PersonalProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    failure: clearFailure ? null : (failure ?? this.failure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
  );

  @override
  List<Object?> get props => [status, profile, failure, lastUpdated, submitStatus, submitFailure];
}
