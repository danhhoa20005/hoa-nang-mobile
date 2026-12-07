part of 'leave_request_list_bloc.dart';

final class LeaveRequestListState extends Equatable {
  const LeaveRequestListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.classroomId,
    this.allItems = const [],
    this.statusFilter,
    this.monthFilter,
    this.failure,
    this.lastUpdated,
    this.canCancelPendingLeave = false,
    this.cancellingId,
    this.cancelFailure,
    this.cancelTick = 0,
    this.cancelSuccessTick = 0,
    this.attendanceByStudent = const <String, String>{},
    this.attendanceFailure,
    this.attendanceDateKey = '',
  });

  final LoadStatus status;
  final String? studentId;
  final String? classroomId;

  /// Toàn bộ đơn thuộc phạm vi đang chọn (bé hoặc lớp) trước khi lọc theo chip trạng thái/tháng.
  final List<LeaveRequest> allItems;
  final String? statusFilter;

  /// Khóa tháng `yyyy-MM` đang chọn trên màn phụ huynh/giáo viên (`null` = tất cả tháng).
  final String? monthFilter;
  final Failure? failure;
  final DateTime? lastUpdated;

  /// Cờ năng lực hủy đơn chờ duyệt từ backend (`false` mặc định khi endpoint hủy chưa mở).
  final bool canCancelPendingLeave;
  final String? cancellingId;
  final Failure? cancelFailure;
  final int cancelTick;
  final int cancelSuccessTick;

  /// Map `studentId -> rawAttendanceStatus` của lớp trong ngày [attendanceDateKey] (chế độ giáo viên).
  final Map<String, String> attendanceByStudent;

  /// Lỗi riêng khi không tải được điểm danh hôm nay để đối chiếu trên danh sách đơn của giáo viên.
  final Failure? attendanceFailure;
  final String attendanceDateKey;

  /// Danh sách các tháng `yyyy-MM` trích từ [allItems], sắp xếp mới nhất trước.
  List<String> get availableMonths {
    final months = <String>{};
    for (final item in allItems) {
      final startM = item.startMonthKey;
      final endM = item.endMonthKey;
      if (startM.length == 7) months.add(startM);
      if (endM.length == 7) months.add(endM);
    }
    final sorted = months.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  List<LeaveRequest> get visibleItems => allItems
      .where((item) {
        if (statusFilter != null && item.status != statusFilter) return false;
        if (monthFilter != null && !item.matchesMonth(monthFilter!)) return false;
        return true;
      })
      .toList(growable: false);

  int countFor(String? status) {
    final monthScoped = monthFilter == null ? allItems : allItems.where((item) => item.matchesMonth(monthFilter!));
    if (status == null) return monthScoped.length;
    return monthScoped.where((item) => item.status == status).length;
  }

  LeaveRequestListState copyWith({
    LoadStatus? status,
    List<LeaveRequest>? allItems,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? monthFilter,
    bool clearMonthFilter = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    bool? canCancelPendingLeave,
    String? cancellingId,
    bool clearCancellingId = false,
    Failure? cancelFailure,
    bool clearCancelFailure = false,
    int? cancelTick,
    int? cancelSuccessTick,
    Map<String, String>? attendanceByStudent,
    Failure? attendanceFailure,
    bool clearAttendanceFailure = false,
    String? attendanceDateKey,
  }) {
    return LeaveRequestListState(
      status: status ?? this.status,
      studentId: studentId,
      classroomId: classroomId,
      allItems: allItems ?? this.allItems,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      monthFilter: clearMonthFilter ? null : (monthFilter ?? this.monthFilter),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      canCancelPendingLeave: canCancelPendingLeave ?? this.canCancelPendingLeave,
      cancellingId: clearCancellingId ? null : (cancellingId ?? this.cancellingId),
      cancelFailure: clearCancelFailure ? null : (cancelFailure ?? this.cancelFailure),
      cancelTick: cancelTick ?? this.cancelTick,
      cancelSuccessTick: cancelSuccessTick ?? this.cancelSuccessTick,
      attendanceByStudent: attendanceByStudent ?? this.attendanceByStudent,
      attendanceFailure: clearAttendanceFailure ? null : (attendanceFailure ?? this.attendanceFailure),
      attendanceDateKey: attendanceDateKey ?? this.attendanceDateKey,
    );
  }

  @override
  List<Object?> get props => [
    status,
    studentId,
    classroomId,
    allItems,
    statusFilter,
    monthFilter,
    failure,
    lastUpdated,
    canCancelPendingLeave,
    cancellingId,
    cancelFailure,
    cancelTick,
    cancelSuccessTick,
    attendanceByStudent,
    attendanceFailure,
    attendanceDateKey,
  ];
}
