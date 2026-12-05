part of 'staff_leave_form_bloc.dart';

/// Sự kiện khởi tạo `employeeId` và gửi đơn xin nghỉ phép giáo viên.
sealed class StaffLeaveFormEvent extends Equatable {
  const StaffLeaveFormEvent();

  @override
  List<Object?> get props => [];
}

final class StaffLeaveFormStarted extends StaffLeaveFormEvent {
  const StaffLeaveFormStarted();
}

final class StaffLeaveFormSubmitted extends StaffLeaveFormEvent {
  const StaffLeaveFormSubmitted({
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  final StaffLeaveType leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  @override
  List<Object?> get props => [leaveType, startDate, endDate, reason];
}

final class StaffLeaveFormUnknownCleared extends StaffLeaveFormEvent {
  const StaffLeaveFormUnknownCleared();
}
