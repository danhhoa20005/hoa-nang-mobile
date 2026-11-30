part of 'staff_leave_list_bloc.dart';

/// Sự kiện tải danh sách đơn nghỉ phép của giáo viên (`/hr/my-leave-requests`).
sealed class StaffLeaveListEvent extends Equatable {
  const StaffLeaveListEvent();

  @override
  List<Object?> get props => [];
}

final class StaffLeaveListLoaded extends StaffLeaveListEvent {
  const StaffLeaveListLoaded();
}

final class StaffLeaveListRefreshed extends StaffLeaveListEvent {
  const StaffLeaveListRefreshed();
}
