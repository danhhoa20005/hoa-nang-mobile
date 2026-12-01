part of 'leave_request_list_bloc.dart';

final class LeaveRequestListState extends Equatable {
  const LeaveRequestListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.classroomId,
    this.allItems = const [],
    this.statusFilter,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final String? classroomId;

  /// Toàn bộ đơn thuộc phạm vi đang chọn (bé hoặc lớp) trước khi lọc theo chip trạng thái.
  final List<LeaveRequest> allItems;
  final String? statusFilter;
  final Failure? failure;
  final DateTime? lastUpdated;

  List<LeaveRequest> get visibleItems =>
      statusFilter == null ? allItems : allItems.where((item) => item.status == statusFilter).toList(growable: false);

  int countFor(String? status) =>
      status == null ? allItems.length : allItems.where((item) => item.status == status).length;

  LeaveRequestListState copyWith({
    LoadStatus? status,
    String? statusFilter,
    bool clearStatusFilter = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return LeaveRequestListState(
      status: status ?? this.status,
      studentId: studentId,
      classroomId: classroomId,
      allItems: allItems,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, classroomId, allItems, statusFilter, failure, lastUpdated];
}
