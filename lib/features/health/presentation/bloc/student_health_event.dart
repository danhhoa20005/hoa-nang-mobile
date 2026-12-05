part of 'student_health_bloc.dart';

/// Sự kiện tải hồ sơ & sức khỏe học sinh (chỉ đọc, giữ trong bộ nhớ).
sealed class StudentHealthEvent extends Equatable {
  const StudentHealthEvent();

  @override
  List<Object?> get props => [];
}

final class StudentHealthRequested extends StudentHealthEvent {
  const StudentHealthRequested(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class StudentHealthRefreshed extends StudentHealthEvent {
  const StudentHealthRefreshed(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class StudentHealthCleared extends StudentHealthEvent {
  const StudentHealthCleared();
}
