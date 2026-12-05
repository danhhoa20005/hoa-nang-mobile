part of 'create_pickup_bloc.dart';

sealed class CreatePickupEvent extends Equatable {
  const CreatePickupEvent();

  @override
  List<Object?> get props => [];
}

final class CreatePickupStarted extends CreatePickupEvent {
  const CreatePickupStarted({required this.studentId, this.initialDate, this.preserveDraft = false});

  final String studentId;
  final String? initialDate;
  final bool preserveDraft;

  @override
  List<Object?> get props => [studentId, initialDate, preserveDraft];
}

final class CreatePickupReset extends CreatePickupEvent {
  const CreatePickupReset();
}

final class CreatePickupPickerSelected extends CreatePickupEvent {
  const CreatePickupPickerSelected(this.pickerId);

  final String pickerId;

  @override
  List<Object?> get props => [pickerId];
}

final class CreatePickupDateChanged extends CreatePickupEvent {
  const CreatePickupDateChanged(this.dateKey);

  final String dateKey;

  @override
  List<Object?> get props => [dateKey];
}

final class CreatePickupTimeChanged extends CreatePickupEvent {
  const CreatePickupTimeChanged(this.timeHm);

  final String? timeHm;

  @override
  List<Object?> get props => [timeHm];
}

final class CreatePickupNoteChanged extends CreatePickupEvent {
  const CreatePickupNoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class CreatePickupSubmitted extends CreatePickupEvent {
  const CreatePickupSubmitted();
}
