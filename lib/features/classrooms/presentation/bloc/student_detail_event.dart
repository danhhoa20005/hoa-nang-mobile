part of 'student_detail_bloc.dart';

sealed class StudentDetailEvent extends Equatable {
  const StudentDetailEvent();

  @override
  List<Object?> get props => [];
}

sealed class StudentDetailLoadEvent extends StudentDetailEvent {
  const StudentDetailLoadEvent();
}

final class StudentDetailStarted extends StudentDetailLoadEvent {
  const StudentDetailStarted(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class StudentDetailRefreshed extends StudentDetailLoadEvent {
  const StudentDetailRefreshed();
}

final class StudentDetailAttendanceRetried extends StudentDetailEvent {
  const StudentDetailAttendanceRetried();
}
