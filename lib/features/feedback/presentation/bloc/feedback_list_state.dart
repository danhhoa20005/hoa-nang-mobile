part of 'feedback_list_bloc.dart';

final class FeedbackListState extends Equatable {
  const FeedbackListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.items = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;

  /// Học sinh của dữ liệu đang hiển thị (scope chống response cũ).
  final String? studentId;
  final List<ParentFeedback> items;
  final Failure? failure;
  final DateTime? lastUpdated;

  FeedbackListState copyWith({LoadStatus? status, Failure? failure, bool clearFailure = false}) {
    return FeedbackListState(
      status: status ?? this.status,
      studentId: studentId,
      items: items,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, items, failure, lastUpdated];
}
