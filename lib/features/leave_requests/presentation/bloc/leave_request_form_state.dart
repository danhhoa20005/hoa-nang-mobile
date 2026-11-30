part of 'leave_request_form_bloc.dart';

final class LeaveRequestFormState extends Equatable {
  const LeaveRequestFormState({this.status = SubmitStatus.idle, this.failure});

  final SubmitStatus status;
  final Failure? failure;

  bool get isSubmitting => status == SubmitStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}
