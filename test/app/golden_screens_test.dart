import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_progress.dart';
import 'package:school_mobile/core/widgets/status_presentation.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:school_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/brand_mark.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

import 'golden_test_helpers.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPrefs extends Mock implements PreferencesStorage {}

Future<void> _loadBundledNunito() async {
  final loader = FontLoader('Nunito');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  try {
    final iconBytes = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(iconBytes))).load();
  } on Object {
    // Fallback an toàn nếu SDK test bundle không chứa MaterialIcons.
  }
}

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

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBundledNunito();
  });

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    prefs = _MockPrefs();
    when(() => prefs.lastSchoolCode).thenReturn(null);
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    sl.registerSingleton<PreferencesStorage>(prefs);
  });

  tearDown(sl.reset);

  testWidgets('Golden (UI-T26): LoginPage Green & Sunshine light mode (390x844, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_frame(BlocProvider<AuthBloc>.value(value: authBloc, child: const LoginPage())));
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(LoginPage));
      await precacheImage(const AssetImage(HoaNangBrandAssets.bgLightSoft), ctx);
      await precacheImage(const AssetImage(HoaNangBrandAssets.glassAppIconTransparent), ctx);
    });
    await tester.pumpAndSettle();
    await expectLater(find.byType(LoginPage), matchesGoldenFile(goldenAssetPath('login_light.png')));
  });

  testWidgets('Golden (UI-T26): LoginPage Green & Sunshine dark mode (390x844, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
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
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(LoginPage));
      await precacheImage(const AssetImage(HoaNangBrandAssets.bgDarkSoft), ctx);
      await precacheImage(const AssetImage(HoaNangBrandAssets.glassAppIconTransparent), ctx);
    });
    await tester.pumpAndSettle();
    await expectLater(find.byType(LoginPage), matchesGoldenFile(goldenAssetPath('login_dark.png')));
  });

  testWidgets('Golden (UI-T26): Design System components (Green & Sunshine light, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 620);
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
            const HnProgressBar(value: 0.85, semanticLabel: 'Tiến độ điểm danh'),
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
            const AppNoticeBanner(
              tone: StatusTone.warning,
              title: 'Cảnh báo dị ứng',
              message: 'Bé dị ứng đậu phộng — kiểm tra suất ăn trước giờ trưa.',
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Lưu điểm danh', onPressed: () {}),
            const SizedBox(height: 10),
            AppButton(label: 'Xem hóa đơn', variant: AppButtonVariant.outlined, onPressed: () {}),
            const SizedBox(height: 12),
            const AppErrorState(failure: NetworkFailure(), compact: true),
          ],
        ),
      ),
    );
    await tester.pumpWidget(_frame(gallery, role: RoleTheme.teacher));
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile(goldenAssetPath('components_teacher.png')));
  });

  testWidgets(
    'Golden (UI-T26): Green & Sunshine Dark gallery (tokens, activity chips & tactile buttons)',
    tags: const ['golden'],
    (tester) async {
      tester.view.physicalSize = const Size(420, 620);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gallery = Scaffold(
        body: Builder(
          builder: (context) {
            final act = context.activityColors;
            Widget pill(String text, ActivityTone tone) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(999)),
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: tone.foreground, fontWeight: FontWeight.w700),
              ),
            );
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Green & Sunshine — Chế độ tối', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      pill('Bữa ăn', act.meal),
                      pill('Giấc ngủ', act.sleep),
                      pill('Chăm sóc', act.care),
                      pill('Học & chơi', act.learning),
                      pill('Điểm danh', act.attendance),
                      pill('Cảm xúc', act.emotion),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const HnProgressBar(value: 0.72),
                  const SizedBox(height: 16),
                  const AppNoticeBanner(
                    tone: StatusTone.success,
                    title: 'Đã đến trường · 07:35',
                    message: 'Cập nhật bởi Cô Lan Phương — Lớp Mầm 1.',
                  ),
                  const SizedBox(height: 16),
                  AppButton(label: 'Xác nhận bàn giao', onPressed: () {}),
                  const SizedBox(height: 10),
                  AppButton(label: 'Xem hóa đơn', variant: AppButtonVariant.outlined, onPressed: () {}),
                  const SizedBox(height: 10),
                  AppButton(label: 'Hủy yêu cầu', variant: AppButtonVariant.danger, onPressed: () {}),
                ],
              ),
            );
          },
        ),
      );
      await tester.pumpWidget(_frame(gallery, role: RoleTheme.parent, mode: ThemeMode.dark));
      await tester.pumpAndSettle();
      await expectLater(find.byType(Scaffold), matchesGoldenFile(goldenAssetPath('sunny_garden_gallery_dark.png')));
    },
  );

  testWidgets('Golden (S01): SplashPage xanh da trời Light mode (390x844, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unknown));
    await tester.pumpWidget(_frame(BlocProvider<AuthBloc>.value(value: authBloc, child: const SplashPage())));
    await tester.runAsync(
      () =>
          precacheImage(const AssetImage(HoaNangBrandAssets.splashWelcomeArt), tester.element(find.byType(SplashPage))),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await expectLater(find.byType(SplashPage), matchesGoldenFile(goldenAssetPath('splash_light.png')));
  });

  testWidgets('Golden (S01): SplashPage xanh da trời Dark mode (390x844, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unknown));
    await tester.pumpWidget(
      _frame(
        BlocProvider<AuthBloc>.value(value: authBloc, child: const SplashPage()),
        mode: ThemeMode.dark,
      ),
    );
    await tester.runAsync(
      () =>
          precacheImage(const AssetImage(HoaNangBrandAssets.splashWelcomeArt), tester.element(find.byType(SplashPage))),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await expectLater(find.byType(SplashPage), matchesGoldenFile(goldenAssetPath('splash_dark.png')));
  });
}
