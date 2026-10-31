import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/auth/domain/entities/user.dart';
import 'package:hoa_nang_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:hoa_nang_mobile/features/auth/presentation/bloc/login/login_event.dart';
import 'package:hoa_nang_mobile/features/auth/presentation/bloc/login/login_state.dart';

class _FakeLoginAuthRepository implements AuthRepository {
  User? loginResult;
  AppException? loginError;

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    if (loginError != null) {
      throw loginError!;
    }
    return loginResult!;
  }

  @override
  Future<User?> restoreSession() => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  }) => throw UnimplementedError();
}

void main() {
  const sampleTeacher = User(
    id: 'u_teacher_01',
    username: 'giaovien01',
    role: UserRole.teacher,
    fullName: 'Cô Trần Thu Hà',
  );

  group('LoginBloc', () {
    late _FakeLoginAuthRepository repository;
    late LoginBloc bloc;

    setUp(() {
      repository = _FakeLoginAuthRepository();
      bloc = LoginBloc(loginUseCase: LoginUseCase(repository));
    });

    tearDown(() => bloc.close());

    blocTest<LoginBloc, LoginState>(
      'báo lỗi khi gửi biểu mẫu với tên đăng nhập trống',
      build: () => bloc,
      act: (b) => b.add(const LoginSubmitted()),
      expect: () => const <LoginState>[
        LoginState(
          status: LoginSubmissionStatus.failure,
          errorMessage: 'Vui lòng nhập tên đăng nhập.',
        ),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'hiển thị đúng thông báo khi gặp mã 403 PARENT_STUDENT_NOT_LINKED',
      build: () {
        repository.loginError = const AppException(
          code: AppErrorCode.parentStudentNotLinked,
          statusCode: 403,
          userMessage:
              'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.',
        );
        return bloc;
      },
      act: (b) {
        b.add(const LoginUsernameChanged('phuhuynh_moi'));
        b.add(const LoginPasswordChanged('MatKhau123'));
        b.add(const LoginSubmitted());
      },
      expect: () => const <LoginState>[
        LoginState(username: 'phuhuynh_moi'),
        LoginState(username: 'phuhuynh_moi', password: 'MatKhau123'),
        LoginState(
          username: 'phuhuynh_moi',
          password: 'MatKhau123',
          status: LoginSubmissionStatus.submitting,
        ),
        LoginState(
          username: 'phuhuynh_moi',
          password: 'MatKhau123',
          status: LoginSubmissionStatus.failure,
          errorMessage:
              'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.',
        ),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'phát trạng thái thành công kèm User khi đăng nhập hợp lệ',
      build: () {
        repository.loginResult = sampleTeacher;
        return bloc;
      },
      act: (b) {
        b.add(const LoginUsernameChanged('giaovien01'));
        b.add(const LoginPasswordChanged('MatKhau123'));
        b.add(const LoginSubmitted());
      },
      expect: () => const <LoginState>[
        LoginState(username: 'giaovien01'),
        LoginState(username: 'giaovien01', password: 'MatKhau123'),
        LoginState(
          username: 'giaovien01',
          password: 'MatKhau123',
          status: LoginSubmissionStatus.submitting,
        ),
        LoginState(
          username: 'giaovien01',
          password: 'MatKhau123',
          status: LoginSubmissionStatus.success,
          authenticatedUser: sampleTeacher,
        ),
      ],
    );
  });
}
