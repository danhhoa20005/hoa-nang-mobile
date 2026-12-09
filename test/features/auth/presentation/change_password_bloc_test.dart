import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/change_password_bloc.dart';

class _MockRepo extends Mock implements AuthRepository {}

void main() {
  late _MockRepo repo;
  setUp(() => repo = _MockRepo());

  ChangePasswordBloc build() => ChangePasswordBloc(ChangePasswordUseCase(repo));

  blocTest<ChangePasswordBloc, ChangePasswordState>(
    'mật khẩu xác nhận không khớp → ValidationFailure, không gọi API',
    build: build,
    act: (b) => b.add(
      const ChangePasswordSubmitted(currentPassword: 'old12345', newPassword: 'new12345', confirmPassword: 'other123'),
    ),
    expect: () => [
      const ChangePasswordState(
        status: SubmitStatus.failure,
        failure: ValidationFailure(code: 'PASSWORD_MISMATCH'),
      ),
    ],
    verify: (_) => verifyNever(
      () => repo.changePassword(
        currentPassword: any(named: 'currentPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ),
  );

  blocTest<ChangePasswordBloc, ChangePasswordState>(
    'mật khẩu mới < 8 ký tự → ValidationFailure',
    build: build,
    act: (b) =>
        b.add(const ChangePasswordSubmitted(currentPassword: 'old12345', newPassword: '123', confirmPassword: '123')),
    expect: () => [
      const ChangePasswordState(status: SubmitStatus.submitting),
      const ChangePasswordState(
        status: SubmitStatus.failure,
        failure: ValidationFailure(code: 'PASSWORD_LENGTH'),
      ),
    ],
  );

  blocTest<ChangePasswordBloc, ChangePasswordState>(
    'mật khẩu mới trùng cũ → ValidationFailure',
    build: build,
    act: (b) => b.add(
      const ChangePasswordSubmitted(currentPassword: 'same1234', newPassword: 'same1234', confirmPassword: 'same1234'),
    ),
    expect: () => [
      const ChangePasswordState(status: SubmitStatus.submitting),
      const ChangePasswordState(
        status: SubmitStatus.failure,
        failure: ValidationFailure(code: 'PASSWORD_SAME'),
      ),
    ],
  );

  blocTest<ChangePasswordBloc, ChangePasswordState>(
    'hợp lệ → gọi repository và thành công',
    setUp: () =>
        when(() => repo.changePassword(currentPassword: 'old12345', newPassword: 'new12345'))
            .thenAnswer((_) async => const Result.success(null)),
    build: build,
    act: (b) => b.add(
      const ChangePasswordSubmitted(currentPassword: 'old12345', newPassword: 'new12345', confirmPassword: 'new12345'),
    ),
    expect: () => [
      const ChangePasswordState(status: SubmitStatus.submitting),
      const ChangePasswordState(status: SubmitStatus.success),
    ],
  );
}
