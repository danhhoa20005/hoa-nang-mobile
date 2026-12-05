part of 'student_monthly_attendance_bloc.dart';

sealed class StudentMonthlyAttendanceEvent extends Equatable {
  const StudentMonthlyAttendanceEvent();

  @override
  List<Object?> get props => [];
}

final class StudentMonthlyAttendanceStarted extends StudentMonthlyAttendanceEvent {
  const StudentMonthlyAttendanceStarted({required this.studentId, this.initialMonth});

  final String studentId;
  final DateTime? initialMonth;

  @override
  List<Object?> get props => [studentId, initialMonth];
}

final class StudentMonthlyAttendanceMonthChanged extends StudentMonthlyAttendanceEvent {
  const StudentMonthlyAttendanceMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

final class StudentMonthlyAttendanceRetried extends StudentMonthlyAttendanceEvent {
  const StudentMonthlyAttendanceRetried();
}
