import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Widget _app(AuthBloc authBloc, Widget home) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<AuthBloc>.value(value: authBloc, child: home),
  );
}

void main() {
  late _MockAuthBloc authBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
  });

  testWidgets('P1-05: TenantModuleGate chặn module tắt và không dựng child', (tester) async {
    var builtChild = false;
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'p', role: UserRole.parent, rawRole: 'parent', fullName: 'PH'),
          tenant: Tenant(
            id: 't1',
            code: 'A',
            name: 'School A',
            status: 'active',
            enabledModules: ['students'],
            moduleGateConfigured: true,
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        authBloc,
        TenantModuleGate(
          module: TenantModules.pickups,
          child: Builder(
            builder: (_) {
              builtChild = true;
              return const Text('PICKUP_CONTENT');
            },
          ),
        ),
      ),
    );
    expect(builtChild, isFalse);
    expect(find.text('PICKUP_CONTENT'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('SplashPage giữ giao diện khởi động sạch thoáng, không hiện dòng chữ kiểm tra phiên đăng nhập', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unknown));
    await tester.pumpWidget(_app(authBloc, const SplashPage()));
    await tester.pump();
    expect(find.text('Hoa Nắng'), findsAtLeastNWidgets(1));
    expect(find.text('Đang kiểm tra phiên đăng nhập...'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('P1-03: SplashPage hiển thị lỗi và nút Đăng nhập tài khoản khác khi khôi phục lỗi', (tester) async {
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.unauthenticated,
        restoreFailure: ServerFailure(message: 'Máy chủ đang bảo trì'),
      ),
    );
    await tester.pumpWidget(_app(authBloc, const SplashPage()));
    expect(find.text('Máy chủ đang bảo trì'), findsOneWidget);
    expect(find.text('Đăng nhập tài khoản khác'), findsOneWidget);
    await tester.tap(find.text('Đăng nhập tài khoản khác'));
    verify(() => authBloc.add(const AuthSwitchAccountRequested())).called(1);
  });
}
