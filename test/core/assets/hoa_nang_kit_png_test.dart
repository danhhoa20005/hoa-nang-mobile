import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/assets/hoa_nang_kit_assets.dart';
import 'package:school_mobile/features/settings/presentation/pages/brand_kit_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Toàn bộ 106 tệp PNG trong HoaNangKitAssets tồn tại trong rootBundle và đúng chữ ký PNG', () async {
    expect(HoaNangKitAssets.allPngAssets.length, 106);
    expect(HoaNangKitAssets.allPngAssets.toSet().length, HoaNangKitAssets.allPngAssets.length);

    for (final path in HoaNangKitAssets.allPngAssets) {
      expect(path.startsWith('assets/kit/'), isTrue, reason: 'Đường dẫn sai thư mục kit: $path');
      expect(path.endsWith('.png'), isTrue, reason: 'Phải là tệp PNG: $path');
      final data = await rootBundle.load(path);
      final bytes = data.buffer.asUint8List();
      expect(bytes.length, greaterThan(200), reason: 'PNG quá nhỏ hoặc rỗng: $path');
      expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A], reason: 'Sai header PNG: $path');
    }

    for (final svgPath in AppAssets.allApproved) {
      final pngPath = HoaNangKitAssets.resolvePng(svgPath);
      expect(pngPath.endsWith('.png'), isTrue, reason: 'Thiếu ánh xạ PNG cho $svgPath');
      expect(HoaNangKitAssets.allPngAssets.contains(pngPath), isTrue, reason: 'PNG chưa khai báo: $pngPath');
    }
  });

  testWidgets('BrandKitPage hiển thị đủ 4 tab tài nguyên PNG và hỗ trợ 320dp + 200% font ở Light & Dark', (
    tester,
  ) async {
    for (final brightness in const [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, brightness),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const BrandKitPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bộ nhận diện Kindexa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BrandKitPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Mầm Non 3D Toàn thân'), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mầm Non 3D Toàn thân'));
    await tester.pumpAndSettle();
    expect(find.text('Đóng'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    for (final tab in const ['Linh vật', 'Đồ họa', 'Nền']) {
      await tester.scrollUntilVisible(find.text(tab), -200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.scrollUntilVisible(find.text('Bảng màu thương hiệu'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Bảng màu thương hiệu'), findsOneWidget);
  });
}
