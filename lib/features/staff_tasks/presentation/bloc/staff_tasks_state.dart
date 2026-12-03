part of 'staff_tasks_bloc.dart';

final class StaffTasksState extends Equatable {
  const StaffTasksState({
    this.status = LoadStatus.initial,
    this.tasks = const [],
    this.staffOptions = const [],
    this.statusFilter,
    this.departmentFilter,
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
  });

  final LoadStatus status;
  final List<PrincipalTask> tasks;
  final List<DepartmentStaffOption> staffOptions;
  final PrincipalTaskStatus? statusFilter;
  final String? departmentFilter;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;

  StaffTasksState copyWith({
    LoadStatus? status,
    List<PrincipalTask>? tasks,
    List<DepartmentStaffOption>? staffOptions,
    PrincipalTaskStatus? statusFilter,
    bool clearStatusFilter = false,
    String? departmentFilter,
    bool clearDepartmentFilter = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) => StaffTasksState(
    status: status ?? this.status,
    tasks: tasks ?? this.tasks,
    staffOptions: staffOptions ?? this.staffOptions,
    statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
    departmentFilter: clearDepartmentFilter ? null : (departmentFilter ?? this.departmentFilter),
    failure: clearFailure ? null : (failure ?? this.failure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
  );

  @override
  List<Object?> get props => [
    status,
    tasks,
    staffOptions,
    statusFilter,
    departmentFilter,
    failure,
    lastUpdated,
    submitStatus,
    submitFailure,
    feedbackMessage,
  ];
}
