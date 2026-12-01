part of 'feedback_form_bloc.dart';

final class FeedbackFormState extends Equatable {
  const FeedbackFormState({this.status = SubmitStatus.idle, this.failure});

  final SubmitStatus status;
  final Failure? failure;

  bool get isSubmitting => status == SubmitStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}
