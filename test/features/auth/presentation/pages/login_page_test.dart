import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/app/session/session_bloc.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/auth/domain/entities/user.dart';
import 'package:hoa_nang_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/logout_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/presentation/pages/login_page.dart';

class _WidgetTestAuthRepository implements AuthRepository {
  AppException? loginError;

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    if (loginError != null) {
      throw loginError!;
    }
    return const User(
      id: 'u_01',
      username: 'phuhuynh01',
      role: UserRole.parent,
      fullName: 'Phụ huynh thử nghiệm',
    );
  }

  @override
  Future<User?> restoreSession() async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  }) async => 'Đã đổi mật khẩu';
}

void main() {
  testWidgets(
    'LoginPage + LoginForm hiển thị thông báo lỗi 403 PARENT_STUDENT_NOT_LINKED rõ ràng',
    (tester) async {
      final repo = _WidgetTestAuthRepository()
        ..loginError = const AppException(
          code: AppErrorCode.parentStudentNotLinked,
          statusCode: 403,
          userMessage:
              'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.',
        );

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<LoginUseCase>(create: (_) => LoginUseCase(repo)),
            RepositoryProvider<GetCurrentUserUseCase>(
              create: (_) => GetCurrentUserUseCase(repo),
            ),
            RepositoryProvider<LogoutUseCase>(
              create: (_) => LogoutUseCase(repo),
            ),
          ],
          child: BlocProvider<SessionBloc>(
            create: (ctx) => SessionBloc(
              getCurrentUserUseCase: ctx.read<GetCurrentUserUseCase>(),
              logoutUseCase: ctx.read<LogoutUseCase>(),
            ),
            child: const MaterialApp(home: LoginPage()),
          ),
        ),
      );

      final textFields = find.byType(TextField);
      expect(textFields, findsNWidgets(2));

      await tester.enterText(textFields.at(0), 'phuhuynh_chua_gan_be');
      await tester.enterText(textFields.at(1), 'MatKhau123');
      await tester.pump();

      await tester.tap(
        find.byKey(const Key('loginForm_submit_elevatedButton')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh.'),
        findsOneWidget,
      );
    },
  );
}
