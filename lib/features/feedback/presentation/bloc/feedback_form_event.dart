part of 'feedback_form_bloc.dart';

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => [];
}

final class FeedbackSubmitted extends FeedbackFormEvent {
  const FeedbackSubmitted(this.draft);

  final FeedbackDraft draft;

  @override
  List<Object?> get props => [draft];
}

final class FeedbackFormUnknownCleared extends FeedbackFormEvent {
  const FeedbackFormUnknownCleared();
}
