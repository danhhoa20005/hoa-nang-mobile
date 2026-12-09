import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/shell/role_shell_scaffold.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'gvcn',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Lan Phương',
    position: 'teacher',
  ),
  tenant: Tenant(id: 'tn1', code: 'KINDEXA-A', name: 'Trường Mầm non Kindexa - Cơ sở A', status: 'active'),
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;
  late List<MethodCall> platformCalls;

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));
    when(() => settingsBloc.state).thenReturn(const SettingsState());

    platformCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call);
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  int systemPopCount() => platformCalls.where((c) => c.method == 'SystemNavigator.pop').length;

  bool? lastFrameworkHandlesBack() {
    final calls = platformCalls.where((c) => c.method == 'SystemNavigator.setFrameworkHandlesBack').toList();
    if (calls.isEmpty) return null;
    return calls.last.arguments as bool?;
  }

  GoRouter buildTestRouter() {
    final rootKey = GlobalKey<NavigatorState>();
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/teacher/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => RoleShellScaffold(
            shell: shell,
            destinations: const [
              ShellDestination(label: 'Hôm nay', icon: Icons.today_outlined, selectedIcon: Icons.today_rounded),
              ShellDestination(label: 'Lớp học', icon: Icons.groups_outlined, selectedIcon: Icons.groups_rounded),
              ShellDestination(label: 'Chăm sóc', icon: Icons.favorite_border, selectedIcon: Icons.favorite),
              ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
            ],
            visibleBranchIndices: const [0, 1, 2, 3],
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/teacher/home',
                  builder: (context, _) => Scaffold(
                    body: Column(
                      children: [
                        const Text('SCREEN_HOME'),
                        ElevatedButton(
                          onPressed: () => context.go('/teacher/care'),
                          child: const Text('JUMP_TO_CARE_TAB'),
                        ),
                        ElevatedButton(
                          onPressed: () => context.push('/teacher/attendance-detail'),
                          child: const Text('PUSH_DETAIL'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/teacher/class',
                  builder: (_, _) => const Scaffold(body: Text('SCREEN_CLASS')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/teacher/care',
                  builder: (_, _) => const Scaffold(body: Text('SCREEN_CARE')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/teacher/account', builder: (_, _) => const AccountPage())],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: '/teacher/attendance-detail',
          builder: (_, _) => Scaffold(
            appBar: AppBar(title: const Text('SCREEN_PUSHED_DETAIL')),
            body: const Text('DETAIL_BODY'),
          ),
        ),
      ],
    );
  }

  Widget wrapRouter(GoRouter router) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: MaterialApp.router(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets(
    'Vuốt Back đa tầng: màn push -> đóng tìm kiếm Menu -> lùi từng tab đã mở -> Trang chủ (không tự thoát app)',
    (tester) async {
      final router = buildTestRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(wrapRouter(router));
      await tester.pumpAndSettle();

      expect(find.text('SCREEN_HOME'), findsOneWidget);
      // Đảm bảo Android 14-16 Predictive Back luôn bật frameworkHandlesBack=true.
      expect(lastFrameworkHandlesBack(), isTrue);

      // 1. Chuyển lần lượt qua các tab: Hôm nay (0) -> Lớp học (1) -> Chăm sóc (2) -> Menu (3).
      await tester.tap(find.text('Lớp học'));
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_CLASS'), findsOneWidget);

      await tester.tap(find.text('Chăm sóc'));
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_CARE'), findsOneWidget);

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Cô Lan Phương'), findsOneWidget);
      expect(lastFrameworkHandlesBack(), isTrue);

      // 2. Mở thanh Tìm kiếm trên Menu, sau đó push sang một màn chi tiết.
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);

      unawaited(router.push('/teacher/attendance-detail'));
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_PUSHED_DETAIL'), findsOneWidget);

      // 3. Vuốt Back lần 1: đóng màn chi tiết vừa push -> quay về đúng màn Menu (vẫn đang mở tìm kiếm).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_PUSHED_DETAIL'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(systemPopCount(), 0);
      expect(lastFrameworkHandlesBack(), isTrue);

      // 4. Vuốt Back lần 2: đóng thanh tìm kiếm trên Menu -> ở lại màn Menu chính.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Cô Lan Phương'), findsOneWidget);
      expect(systemPopCount(), 0);

      // 5. Vuốt Back lần 3: từ Menu (3) lùi về Chăm sóc (2).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_CARE'), findsOneWidget);
      expect(systemPopCount(), 0);

      // 6. Vuốt Back lần 4: từ Chăm sóc (2) lùi về Lớp học (1).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_CLASS'), findsOneWidget);
      expect(systemPopCount(), 0);

      // 7. Vuốt Back lần 5: từ Lớp học (1) lùi về Hôm nay (0).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('SCREEN_HOME'), findsOneWidget);
      expect(systemPopCount(), 0);

      // 8. Tại màn gốc Hôm nay (0): vuốt Back lần đầu chỉ nhắc thông báo, KHÔNG thoát app.
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Vuốt hoặc bấm Quay lại lần nữa để thoát ứng dụng'), findsOneWidget);
      expect(systemPopCount(), 0);

      // 9. Vuốt Back lần thứ 2 liên tiếp trong 2 giây tại màn gốc -> thoát ứng dụng có chủ đích.
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(systemPopCount(), 1);
    },
  );

  testWidgets('Vuốt Back sau khi nhảy tab bằng context.go từ ô tác vụ nhanh quay lại đúng Trang chủ', (tester) async {
    final router = buildTestRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(wrapRouter(router));
    await tester.pumpAndSettle();
    expect(find.text('SCREEN_HOME'), findsOneWidget);

    await tester.tap(find.text('JUMP_TO_CARE_TAB'));
    await tester.pumpAndSettle();
    expect(find.text('SCREEN_CARE'), findsOneWidget);
    expect(lastFrameworkHandlesBack(), isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('SCREEN_HOME'), findsOneWidget);
    expect(systemPopCount(), 0);
  });
}
