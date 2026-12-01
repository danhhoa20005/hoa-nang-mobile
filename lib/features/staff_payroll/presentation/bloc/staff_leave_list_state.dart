part of 'staff_leave_list_bloc.dart';

/// Trạng thái danh sách đơn xin nghỉ phép cá nhân.
final class StaffLeaveListState extends Equatable {
  const StaffLeaveListState({
    this.status = LoadStatus.initial,
    this.employee,
    this.requests = const [],
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final StaffEmployeeInfo? employee;
  final List<StaffLeaveRequest> requests;
  final Failure? failure;
  final DateTime? lastUpdated;

  StaffLeaveListState copyWith({
    LoadStatus? status,
    StaffEmployeeInfo? employee,
    List<StaffLeaveRequest>? requests,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return StaffLeaveListState(
      status: status ?? this.status,
      employee: employee ?? this.employee,
      requests: requests ?? this.requests,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, employee, requests, failure, lastUpdated];
}
