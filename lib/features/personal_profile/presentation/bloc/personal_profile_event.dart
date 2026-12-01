part of 'personal_profile_bloc.dart';

sealed class PersonalProfileEvent extends Equatable {
  const PersonalProfileEvent();

  @override
  List<Object?> get props => [];
}

sealed class PersonalProfileLoadEvent extends PersonalProfileEvent {
  const PersonalProfileLoadEvent();
}

final class PersonalProfileStarted extends PersonalProfileLoadEvent {
  const PersonalProfileStarted();
}

final class PersonalProfileRefreshed extends PersonalProfileLoadEvent {
  const PersonalProfileRefreshed();
}

final class PersonalProfileSubmitted extends PersonalProfileEvent {
  const PersonalProfileSubmitted(this.input);

  final UpdatePersonalProfileInput input;

  @override
  List<Object?> get props => [input];
}

final class PersonalProfileSubmitCleared extends PersonalProfileEvent {
  const PersonalProfileSubmitCleared();
}
