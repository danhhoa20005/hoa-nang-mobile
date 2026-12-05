part of 'parent_attendance_bloc.dart';

sealed class ParentAttendanceEvent extends Equatable {
  const ParentAttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Mở màn hoặc đổi con đang chọn.
final class ParentAttendanceStarted extends ParentAttendanceEvent {
  const ParentAttendanceStarted(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Đổi tháng xem (chỉ dùng năm + tháng).
final class ParentAttendanceMonthChanged extends ParentAttendanceEvent {
  const ParentAttendanceMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

final class ParentAttendanceRefreshed extends ParentAttendanceEvent {
  const ParentAttendanceRefreshed();
}

final class ParentAttendanceCleared extends ParentAttendanceEvent {
  const ParentAttendanceCleared();
}
