part of 'feedback_list_bloc.dart';

sealed class FeedbackListEvent extends Equatable {
  const FeedbackListEvent();

  @override
  List<Object?> get props => [];
}

/// Tải góp ý cho học sinh (khi mở trang hoặc đổi con).
final class FeedbackListStarted extends FeedbackListEvent {
  const FeedbackListStarted(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Kéo để tải lại / sau khi gửi góp ý mới.
final class FeedbackListRefreshed extends FeedbackListEvent {
  const FeedbackListRefreshed();
}
