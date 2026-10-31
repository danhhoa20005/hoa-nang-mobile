import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/app/session/session_bloc.dart';
import 'package:hoa_nang_mobile/app/session/session_event.dart';
import 'package:hoa_nang_mobile/app/session/session_state.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/auth/domain/entities/user.dart';
import 'package:hoa_nang_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/logout_usecase.dart';

class _FakeAuthRepository implements AuthRepository {
  User? currentUserResult;
  AppException? currentUserError;
  int logoutCallCount = 0;

  @override
  Future<User?> restoreSession() async {
    if (currentUserError != null) {
      throw currentUserError!;
    }
    return currentUserResult;
  }

  @override
  Future<void> logout() async {
    logoutCallCount++;
  }

  @override
  Future<User> login({required String username, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  const sampleParent = User(
    id: 'u_01',
    username: 'phuhuynh01',
    role: UserRole.parent,
    fullName: 'Nguyễn Thị Lan',
  );

  group('SessionBloc', () {
    late _FakeAuthRepository repository;
    late SessionBloc bloc;

    setUp(() {
      repository = _FakeAuthRepository();
      bloc = SessionBloc(
        getCurrentUserUseCase: GetCurrentUserUseCase(repository),
        logoutUseCase: LogoutUseCase(repository),
      );
    });

    tearDown(() => bloc.close());

    blocTest<SessionBloc, SessionState>(
      'chuyển sang unauthenticated khi không có phiên đăng nhập lưu trữ',
      build: () {
        repository.currentUserResult = null;
        return bloc;
      },
      act: (b) => b.add(const SessionRestoreRequested()),
      expect: () => const <SessionState>[
        SessionState(status: SessionStatus.checking),
        SessionState(status: SessionStatus.unauthenticated),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'chuyển sang authenticated khi /api/auth/me trả về User hợp lệ',
      build: () {
        repository.currentUserResult = sampleParent;
        return bloc;
      },
      act: (b) => b.add(const SessionRestoreRequested()),
      expect: () => const <SessionState>[
        SessionState(status: SessionStatus.checking),
        SessionState(status: SessionStatus.authenticated, user: sampleParent),
      ],
    );

    blocTest<SessionBloc, SessionState>(
      'xóa token và chuyển sang unauthenticated khi /api/auth/me trả về 401',
      build: () {
        repository.currentUserError = const AppException(
          code: AppErrorCode.unauthorized,
          statusCode: 401,
          userMessage: 'Phiên đăng nhập đã hết hạn.',
        );
        return bloc;
      },
      act: (b) => b.add(const SessionRestoreRequested()),
      expect: () => const <SessionState>[
        SessionState(status: SessionStatus.checking),
        SessionState(
          status: SessionStatus.unauthenticated,
          message: 'Phiên đăng nhập đã hết hạn.',
        ),
      ],
      verify: (_) {
        expect(repository.logoutCallCount, 1);
      },
    );

    blocTest<SessionBloc, SessionState>(
      'giữ token và chuyển sang restoreFailed khi mất mạng lúc kiểm tra phiên',
      build: () {
        repository.currentUserError = const AppException(
          code: AppErrorCode.network,
          userMessage: 'Không có kết nối mạng.',
        );
        return bloc;
      },
      act: (b) => b.add(const SessionRestoreRequested()),
      expect: () => const <SessionState>[
        SessionState(status: SessionStatus.checking),
        SessionState(
          status: SessionStatus.restoreFailed,
          message: 'Không có kết nối mạng.',
        ),
      ],
      verify: (_) {
        expect(repository.logoutCallCount, 0);
      },
    );
  });
}
