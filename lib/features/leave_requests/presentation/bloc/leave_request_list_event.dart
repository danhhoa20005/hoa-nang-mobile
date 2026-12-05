part of 'leave_request_list_bloc.dart';

sealed class LeaveRequestListEvent extends Equatable {
  const LeaveRequestListEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm event tải/làm mới danh sách — chạy trong một bucket `restartable()`.
sealed class LeaveRequestLoadEvent extends LeaveRequestListEvent {
  const LeaveRequestLoadEvent();
}

/// Tải danh sách đơn theo bé (phụ huynh) hoặc lớp (giáo viên).
final class LeaveRequestListStarted extends LeaveRequestLoadEvent {
  const LeaveRequestListStarted({this.studentId, this.classroomId});

  final String? studentId;
  final String? classroomId;

  @override
  List<Object?> get props => [studentId, classroomId];
}

/// Kéo xuống tải lại hoặc reload sau khi tạo đơn mới.
final class LeaveRequestListRefreshed extends LeaveRequestLoadEvent {
  const LeaveRequestListRefreshed();
}

/// Lọc danh sách theo trạng thái (`null` = tất cả, `pending`/`approved`/`rejected`/`cancelled`).
final class LeaveRequestStatusFilterChanged extends LeaveRequestListEvent {
  const LeaveRequestStatusFilterChanged(this.statusFilter);

  final String? statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

/// Lọc danh sách theo tháng `yyyy-MM` (`null` = tất cả tháng).
final class LeaveRequestMonthFilterChanged extends LeaveRequestListEvent {
  const LeaveRequestMonthFilterChanged(this.monthFilter);

  final String? monthFilter;

  @override
  List<Object?> get props => [monthFilter];
}

/// Hủy đơn xin nghỉ đang chờ duyệt của phụ huynh (`droppable()`).
final class LeaveRequestCancelRequested extends LeaveRequestListEvent {
  const LeaveRequestCancelRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
