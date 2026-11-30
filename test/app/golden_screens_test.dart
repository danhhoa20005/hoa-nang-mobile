import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/status_presentation.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPrefs extends Mock implements PreferencesStorage {}

Widget _frame(Widget child, {RoleTheme role = RoleTheme.parent, ThemeMode mode = ThemeMode.light}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(role, Brightness.light),
    darkTheme: AppTheme.build(role, Brightness.dark),
    themeMode: mode,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockPrefs prefs;

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    prefs = _MockPrefs();
    when(() => prefs.lastSchoolCode).thenReturn(null);
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    sl.registerSingleton<PreferencesStorage>(prefs);
  });

  tearDown(sl.reset);

  testWidgets('Golden: LoginPage light mode (390x844)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_frame(BlocProvider<AuthBloc>.value(value: authBloc, child: const LoginPage())));
    await tester.pumpAndSettle();
    await expectLater(find.byType(LoginPage), matchesGoldenFile('goldens/login_light.png'));
  });

  testWidgets('Golden: LoginPage dark mode (390x844)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _frame(
        BlocProvider<AuthBloc>.value(value: authBloc, child: const LoginPage()),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(LoginPage), matchesGoldenFile('goldens/login_dark.png'));
  });

  testWidgets('Golden: Design System components (Teacher theme)', (tester) async {
    tester.view.physicalSize = const Size(420, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final gallery = Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Builder(builder: (c) => StatusPresentation.attendance(c, 'present').chip()),
                Builder(builder: (c) => StatusPresentation.attendance(c, 'late').chip()),
                Builder(builder: (c) => StatusPresentation.attendance(c, 'absent').chip()),
                Builder(builder: (c) => StatusPresentation.attendance(c, 'absent_permission').chip()),
                Builder(builder: (c) => StatusPresentation.invoice(c, 'paid').chip()),
                Builder(builder: (c) => StatusPresentation.invoice(c, 'unpaid').chip()),
              ],
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(
                  child: StatTile(label: 'Có mặt', value: '20', icon: Icons.check_circle_outline),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: StatTile(label: 'Chưa ghi', value: '2', icon: Icons.schedule),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const AppErrorState(failure: NetworkFailure(), compact: true),
          ],
        ),
      ),
    );
    await tester.pumpWidget(_frame(gallery, role: RoleTheme.teacher));
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/components_teacher.png'));
  });
}
