part of 'leave_request_form_bloc.dart';

sealed class LeaveRequestFormEvent extends Equatable {
  const LeaveRequestFormEvent();

  @override
  List<Object?> get props => [];
}

final class LeaveRequestSubmitted extends LeaveRequestFormEvent {
  const LeaveRequestSubmitted(this.draft);

  final LeaveRequestDraft draft;

  @override
  List<Object?> get props => [draft];
}

final class LeaveRequestFormUnknownWriteCleared extends LeaveRequestFormEvent {
  const LeaveRequestFormUnknownWriteCleared();
}
