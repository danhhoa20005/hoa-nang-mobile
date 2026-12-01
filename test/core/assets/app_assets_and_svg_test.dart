import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/assets/app_svg.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/pastel_quick_tile.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_content_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'A09: toàn bộ 40 asset trong AppAssets.allApproved tồn tại trong rootBundle và là vector/raster hợp lệ',
    () async {
      expect(AppAssets.allApproved.length, 40);
      expect(AppAssets.allApproved.toSet().length, AppAssets.allApproved.length);

      for (final path in AppAssets.allApproved) {
        expect(path.startsWith('assets/'), isTrue, reason: 'Asset runtime phải nằm trong assets/: $path');
        final data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(100), reason: 'Asset trống hoặc lỗi: $path');
        if (path.endsWith('.svg')) {
          final text = String.fromCharCodes(data.buffer.asUint8List());
          expect(text.contains('<svg'), isTrue, reason: 'File .svg phải chứa XML <svg> thực sự: $path');
          expect(text.contains('<image'), isFalse, reason: 'Cấm nhúng raster <image> vào SVG thuần: $path');
          expect(text.contains('<script'), isFalse, reason: 'Cấm <script> trong SVG: $path');
          expect(text.contains('<text'), isFalse, reason: 'Cấm nhúng <text> trong SVG icon/minh họa: $path');
        } else if (path.endsWith('.webp')) {
          final bytes = data.buffer.asUint8List();
          expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: 'File .webp phải có header RIFF: $path');
          expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: 'File .webp phải có header WEBP: $path');
        }
      }
    },
  );

  testWidgets('A07 & A11: gallery toàn bộ 21 SVG render sạch trong Light & Dark mode ở 360dp + font 200%', (
    tester,
  ) async {
    final svgAssets = AppAssets.allApproved.where((p) => p.endsWith('.svg')).toList();
    expect(svgAssets.length, 21);

    for (final brightness in const [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(360, 640), textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, brightness),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final path in svgAssets) AppSvg(asset: path, size: 48)],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'A07 & A12: AppPressScale tôn trọng Reduced Motion; AppErrorState, AppAvatar & CareContentCard dùng SVG',
    (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const AppAvatar(name: ''),
                    PastelQuickGridCard(
                      items: [
                        PastelQuickAction(
                          icon: Icons.event_available_rounded,
                          svgAsset: AppAssets.featureAttendance,
                          label: 'Attendance',
                          tone: QuickTileTone.mint,
                          onTap: () => tapped++,
                        ),
                      ],
                    ),
                    const CareContentCard(
                      title: 'Today',
                      tone: StatusTone.primary,
                      headerIcon: Icons.book_outlined,
                      content: CareContent(
                        activities: 'Painting',
                        meals: 'Ate well',
                        sleep: 'Slept 2h',
                        health: 'Healthy',
                      ),
                    ),
                    const AppErrorState(failure: NetworkFailure()),
                    const AppErrorState(failure: ServerFailure(message: '500')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Khi disableAnimations=true, AnimatedScale có duration Duration.zero và scale=1.0.
      final animatedScale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(animatedScale.duration, Duration.zero);
      expect(animatedScale.scale, 1.0);

      await tester.tap(find.text('Attendance'));
      expect(tapped, 1);

      // Xác minh cả illustrationOffline lẫn illustrationError, avatarPlaceholder và 4 care_* SVG đều render.
      final renderedAssets = tester.widgetList<AppSvg>(find.byType(AppSvg)).map((w) => w.asset).toSet();
      expect(
        renderedAssets,
        containsAll([
          AppAssets.avatarPlaceholder,
          AppAssets.featureAttendance,
          AppAssets.careActivity,
          AppAssets.careMeal,
          AppAssets.careSleep,
          AppAssets.careHealth,
          AppAssets.illustrationOffline,
          AppAssets.illustrationError,
        ]),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
