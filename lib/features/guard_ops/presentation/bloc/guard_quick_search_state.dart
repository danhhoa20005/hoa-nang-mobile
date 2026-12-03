part of 'guard_quick_search_bloc.dart';

/// Trạng thái của [GuardQuickSearchBloc] — G10 Tra cứu nhanh toàn trường.
final class GuardQuickSearchState extends Equatable {
  const GuardQuickSearchState({
    this.status = LoadStatus.initial,
    this.query = '',
    this.students = const [],
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submittingStudentId,
    this.submitFailure,
    this.feedbackMessage,
  });

  final LoadStatus status;
  final String query;
  final List<GuardStudentSummary> students;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final String? submittingStudentId;
  final Failure? submitFailure;
  final String? feedbackMessage;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;

  GuardQuickSearchState copyWith({
    LoadStatus? status,
    String? query,
    List<GuardStudentSummary>? students,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    String? submittingStudentId,
    bool clearSubmittingStudentId = false,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) => GuardQuickSearchState(
    status: status ?? this.status,
    query: query ?? this.query,
    students: students ?? this.students,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submittingStudentId: clearSubmittingStudentId ? null : (submittingStudentId ?? this.submittingStudentId),
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
  );

  @override
  List<Object?> get props => [
    status,
    query,
    students,
    page,
    hasMore,
    loadingMore,
    failure,
    submitStatus,
    submittingStudentId,
    submitFailure,
    feedbackMessage,
  ];
}
