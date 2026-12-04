import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/brand_mark.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

import 'golden_test_helpers.dart';

Future<void> _loadFonts() async {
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

Widget _wrap(Widget child, Brightness brightness) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(RoleTheme.parent, brightness),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  testWidgets('OnboardingPage duyệt đủ 3 trang chuẩn C02 với nút Bỏ qua và Bắt đầu', (tester) async {
    var done = false;
    await tester.pumpWidget(_wrap(OnboardingPage(onCompleted: () => done = true), Brightness.light));
    await tester.pumpAndSettle();

    expect(find.text('Khám phá'), findsWidgets);
    expect(find.text('ngôi trường'), findsWidgets);
    expect(find.text('Bỏ qua'), findsOneWidget);
    expect(find.textContaining('Theo dõi lớp học'), findsNothing);
    expect(find.text('Tiếp tục'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(find.text('Học mà'), findsWidgets);
    expect(find.text('chơi'), findsWidgets);
    expect(find.textContaining('Bài học sinh động'), findsNothing);
    expect(find.text('Bỏ qua'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(find.text('Kết nối'), findsWidgets);
    expect(find.text('yêu thương'), findsWidgets);
    expect(find.textContaining('Cùng cô giáo và bạn bè'), findsNothing);
    expect(find.text('Bắt đầu'), findsOneWidget);

    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
  });

  testWidgets('Golden: OnboardingPage đủ 3 trang chuẩn ảnh png (390x844 @2x, Nunito)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(OnboardingPage(onCompleted: () {}), Brightness.light));
    final ctx = tester.element(find.byType(OnboardingPage));
    await tester.runAsync(() async {
      await precacheImage(const AssetImage(HoaNangBrandAssets.onboardingArt1), ctx);
      await precacheImage(const AssetImage(HoaNangBrandAssets.onboardingArt2), ctx);
      await precacheImage(const AssetImage(HoaNangBrandAssets.onboardingArt3), ctx);
    });
    await tester.pumpAndSettle();
    await expectLater(find.byType(OnboardingPage), matchesGoldenFile(goldenAssetPath('onboarding_1.png')));

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(OnboardingPage), matchesGoldenFile(goldenAssetPath('onboarding_2.png')));

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(OnboardingPage), matchesGoldenFile(goldenAssetPath('onboarding_3.png')));
  });
}
