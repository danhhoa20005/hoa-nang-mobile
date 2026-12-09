import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/shell/guard_shell.dart';
import 'package:school_mobile/app/shell/role_shell_scaffold.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/async_content.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockGuardDashboardBloc extends MockBloc<GuardDashboardEvent, GuardDashboardState>
    implements GuardDashboardBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

void main() {
  group('RoleShellScaffold visibleBranchIndices (GuardShell nhân viên hỗ trợ)', () {
    Widget buildSupportShellRouter({required Size size}) {
      final router = GoRouter(
        initialLocation: AppPaths.guardHome,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => RoleShellScaffold(
              shell: shell,
              destinations: const [
                ShellDestination(
                  label: 'Không gian',
                  icon: Icons.home_work_outlined,
                  selectedIcon: Icons.home_work_rounded,
                ),
                ShellDestination(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
              ],
              visibleBranchIndices: const [0, 4],
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.guardHome,
                    builder: (_, _) => const Center(child: Text('GUARD_HOME')),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.guardGate,
                    builder: (_, _) => const Center(child: Text('GUARD_GATE')),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.guardLogs,
                    builder: (_, _) => const Center(child: Text('GUARD_LOGS')),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.guardSafety,
                    builder: (_, _) => const Center(child: Text('GUARD_SAFETY')),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppPaths.guardAccount,
                    builder: (_, _) => const Center(child: Text('GUARD_MENU')),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      return MediaQuery(
        data: MediaQueryData(size: size),
        child: MaterialApp.router(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
    }

    testWidgets('chỉ hiển thị 2 tab Không gian & Menu trên điện thoại và chuyển đúng branch 0 <-> 4 không lỗi index', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSupportShellRouter(size: const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('GUARD_HOME'), findsOneWidget);
      expect(find.text('Không gian'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Đón trả'), findsNothing);
      expect(find.text('Khách'), findsNothing);
      expect(find.text('An ninh'), findsNothing);

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('GUARD_MENU'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Không gian'));
      await tester.pumpAndSettle();
      expect(find.text('GUARD_HOME'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NavigationRail trên màn rộng ánh xạ đúng visibleBranchIndices [0, 4]', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSupportShellRouter(size: const Size(1024, 768)));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('GUARD_HOME'), findsOneWidget);

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('GUARD_MENU'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('guardShellRoute() thật: nurse chỉ thấy 2 tab (Không gian & Menu), security thấy đủ 5 tab', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(sl.reset);

      Future<void> pumpGuardShell(String position) async {
        await sl.reset();
        final authBloc = _MockAuthBloc();
        final guardBloc = _MockGuardDashboardBloc();
        final settingsBloc = _MockSettingsBloc();
        when(() => guardBloc.state).thenReturn(const GuardDashboardState(status: LoadStatus.success));
        when(() => settingsBloc.state).thenReturn(const SettingsState());
        when(() => authBloc.state).thenReturn(
          AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: 'g1',
                username: position,
                role: UserRole.guard,
                rawRole: 'guard',
                fullName: 'Nhân sự $position',
                position: position,
              ),
              tenant: const Tenant(id: 't1', code: 'A', name: 'School A', status: 'active'),
            ),
          ),
        );
        sl.registerFactory<GuardDashboardBloc>(() => guardBloc);

        final router = GoRouter(initialLocation: AppPaths.guardHome, routes: [guardShellRoute()]);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiBlocProvider(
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
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpGuardShell('nurse');
      expect(find.text('Không gian'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Đón trả'), findsNothing);
      expect(find.text('Khách'), findsNothing);
      expect(find.text('An ninh'), findsNothing);

      // Chạm tab Menu (bar index 1 → branch 4) phải mở AccountPage phân nhóm công việc chuẩn, không lỗi range.
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Phối hợp nhà trường'), findsOneWidget);
      expect(find.text('Chấm công & chế độ cá nhân'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpGuardShell('security');
      expect(find.text('Trực cổng'), findsOneWidget);
      expect(find.text('Đón trả'), findsOneWidget);
      expect(find.text('Khách'), findsOneWidget);
      expect(find.text('An ninh'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
    });

    testWidgets(
      'F-27 P1-1: khi module guard bị tắt, /guard/home khóa bằng ModuleUnavailableView cho security nhưng vẫn mở cho nurse',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(sl.reset);

        Future<(bool, _MockGuardDashboardBloc)> pumpDisabledGuardModule(String position) async {
          await sl.reset();
          var createdGuardBloc = false;
          final authBloc = _MockAuthBloc();
          final guardBloc = _MockGuardDashboardBloc();
          final settingsBloc = _MockSettingsBloc();
          when(() => guardBloc.state).thenReturn(
            GuardDashboardState(
              status: LoadStatus.success,
              supportStaffOnly: position != 'security',
              guardModuleEnabled: false,
            ),
          );
          when(() => settingsBloc.state).thenReturn(const SettingsState());
          when(() => authBloc.state).thenReturn(
            AuthState(
              status: AuthStatus.authenticated,
              session: AuthSession(
                user: AuthUser(
                  id: 'g1',
                  username: position,
                  role: UserRole.guard,
                  rawRole: 'guard',
                  fullName: 'Nhân sự $position',
                  position: position,
                ),
                tenant: const Tenant(
                  id: 't1',
                  code: 'A',
                  name: 'School A',
                  status: 'active',
                  moduleGateConfigured: true,
                  enabledModules: [TenantModules.timekeeping, TenantModules.notifications],
                ),
              ),
            ),
          );
          sl.registerFactory<GuardDashboardBloc>(() {
            createdGuardBloc = true;
            return guardBloc;
          });

          final router = GoRouter(initialLocation: AppPaths.guardHome, routes: [guardShellRoute()]);
          addTearDown(router.dispose);

          await tester.pumpWidget(
            MultiBlocProvider(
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
            ),
          );
          await tester.pumpAndSettle();
          return (createdGuardBloc, guardBloc);
        }

        final (secCreated, _) = await pumpDisabledGuardModule('security');
        expect(secCreated, isFalse);
        expect(find.byType(ModuleUnavailableView, skipOffstage: false), findsOneWidget);

        final (nurseCreated, nurseBloc) = await pumpDisabledGuardModule('nurse');
        expect(nurseCreated, isTrue);
        verify(
          () => nurseBloc.add(const GuardDashboardLoaded(supportStaffOnly: true, guardModuleEnabled: false)),
        ).called(1);
        expect(find.byType(ModuleUnavailableView, skipOffstage: false), findsNothing);
        expect(find.text('Không gian nhân viên hỗ trợ'), findsOneWidget);
      },
    );
  });

  group('Standalone route TenantModuleGate redirect -> ModuleUnavailableView', () {
    testWidgets('đẩy vào /parent/tuition khi finance bị tắt hiển thị ModuleUnavailableView mà không dựng trang đích', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      var builtTuition = false;
      const authState = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'p', role: UserRole.parent, rawRole: 'parent', fullName: 'PH'),
          tenant: Tenant(
            id: 't1',
            code: 'A',
            name: 'School A',
            status: 'active',
            enabledModules: [TenantModules.students],
            moduleGateConfigured: true,
          ),
        ),
      );
      when(() => authBloc.state).thenReturn(authState);

      final router = GoRouter(
        initialLocation: TuitionPaths.parentList,
        redirect: (_, state) => resolveRedirect(authBloc.state, state.matchedLocation),
        routes: [
          GoRoute(
            path: AppPaths.parentHome,
            builder: (_, _) => const Scaffold(body: Text('PARENT_HOME')),
          ),
          GoRoute(
            path: TuitionPaths.parentList,
            builder: (_, _) {
              builtTuition = true;
              return const Scaffold(body: Text('TUITION_PAGE'));
            },
          ),
          GoRoute(
            path: AppPaths.moduleUnavailable,
            builder: (context, _) =>
                ModuleUnavailableView(title: 'Kindexa', onBackHome: () => context.go(AppPaths.parentHome)),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp.router(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(builtTuition, isFalse);
      expect(find.text('TUITION_PAGE'), findsNothing);
      expect(find.byType(ModuleUnavailableView), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      await tester.tap(find.text('Về trang chủ'));
      await tester.pumpAndSettle();
      expect(find.text('PARENT_HOME'), findsOneWidget);
    });
  });

  group('AsyncContent showLastUpdated', () {
    testWidgets('mặc định không tự vẽ trùng LastUpdatedLabel, bật showLastUpdated=true sẽ hiển thị', (tester) async {
      // Mốc 02:30 UTC tương ứng 09:30 giờ trường (UTC+7), ổn định trên cả CI TZ=UTC lẫn máy UTC+7.
      final updatedAt = DateTime.utc(2026, 12, 3, 2, 30);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AsyncContent(
              status: LoadStatus.success,
              lastUpdated: updatedAt,
              onRetry: () {},
              builder: (_) => const Text('BODY'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LastUpdatedLabel), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AsyncContent(
              status: LoadStatus.success,
              lastUpdated: updatedAt,
              showLastUpdated: true,
              onRetry: () {},
              builder: (_) => ListView(children: const [Text('BODY')]),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LastUpdatedLabel), findsOneWidget);
      expect(find.textContaining('09:30'), findsOneWidget);
    });
  });
}
