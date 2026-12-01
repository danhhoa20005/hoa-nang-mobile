part of 'change_password_bloc.dart';

final class ChangePasswordState extends Equatable {
  const ChangePasswordState({this.status = SubmitStatus.idle, this.failure});

  final SubmitStatus status;
  final Failure? failure;

  @override
  List<Object?> get props => [status, failure];
}
