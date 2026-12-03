import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/assets/app_svg.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_mascot.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_content_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'A09: toàn bộ 25 asset trong AppAssets.allApproved tồn tại trong rootBundle và là SVG vector phẳng 2D hợp lệ',
    () async {
      expect(AppAssets.allApproved.length, 25);
      expect(AppAssets.allApproved.toSet().length, AppAssets.allApproved.length);

      for (final path in AppAssets.allApproved) {
        expect(path.startsWith('assets/'), isTrue, reason: 'Asset runtime phải nằm trong assets/: $path');
        expect(path.endsWith('.svg'), isTrue, reason: 'Green & Sunshine v3 chỉ dùng SVG phẳng 2D: $path');
        final data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(100), reason: 'Asset trống hoặc lỗi: $path');
        final text = String.fromCharCodes(data.buffer.asUint8List());
        expect(text.contains('<svg'), isTrue, reason: 'File .svg phải chứa XML <svg> thực sự: $path');
        expect(text.contains('<image'), isFalse, reason: 'Cấm nhúng raster <image> vào SVG thuần: $path');
        expect(text.contains('<script'), isFalse, reason: 'Cấm <script> trong SVG: $path');
        expect(text.contains('<text'), isFalse, reason: 'Cấm nhúng <text> trong SVG icon/minh họa: $path');
        expect(text.contains('Gradient'), isFalse, reason: 'SVG vector phẳng 2D không dùng gradient: $path');
      }
    },
  );

  testWidgets('A07 & A11: gallery toàn bộ 25 SVG render sạch trong Light & Dark mode ở 360dp + font 200%', (
    tester,
  ) async {
    expect(AppAssets.allApproved.length, 25);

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
                  children: [for (final path in AppAssets.allApproved) AppSvg(asset: path, size: 48)],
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
    'A07 & A12: HnMascot tôn trọng Reduced Motion; AppErrorState, AppAvatar & CareContentCard dùng SVG phẳng',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    AppAvatar(name: ''),
                    HnMascot(pose: HnMascotPose.wave, animateEntrance: true),
                    CareContentCard(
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
                    AppErrorState(failure: NetworkFailure()),
                    AppErrorState(failure: ServerFailure(message: '500')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Xác minh cả mascotWave, illustrationOffline, illustrationError, avatarPlaceholder và 4 care_* SVG đều render.
      final renderedAssets = tester.widgetList<AppSvg>(find.byType(AppSvg)).map((w) => w.asset).toSet();
      expect(
        renderedAssets,
        containsAll([
          AppAssets.avatarPlaceholder,
          AppAssets.mascotWave,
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
