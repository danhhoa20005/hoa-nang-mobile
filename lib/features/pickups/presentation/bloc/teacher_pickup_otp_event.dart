part of 'teacher_pickup_otp_bloc.dart';

sealed class TeacherPickupOtpEvent extends Equatable {
  const TeacherPickupOtpEvent();

  @override
  List<Object?> get props => [];
}

final class TeacherPickupOtpSearchChanged extends TeacherPickupOtpEvent {
  const TeacherPickupOtpSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TeacherPickupOtpStudentSelected extends TeacherPickupOtpEvent {
  const TeacherPickupOtpStudentSelected(this.student);

  final PickupStudentSearchItem student;

  @override
  List<Object?> get props => [student];
}

final class TeacherPickupOtpRequested extends TeacherPickupOtpEvent {
  const TeacherPickupOtpRequested(this.params);

  final RequestPickupOtpParams params;

  @override
  List<Object?> get props => [params];
}

final class TeacherPickupOtpVerified extends TeacherPickupOtpEvent {
  const TeacherPickupOtpVerified(this.otp);

  final String otp;

  @override
  List<Object?> get props => [otp];
}

final class TeacherPickupOtpReset extends TeacherPickupOtpEvent {
  const TeacherPickupOtpReset();
}
