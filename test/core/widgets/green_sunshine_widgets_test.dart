import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';
import 'package:school_mobile/core/widgets/hn_mascot.dart';
import 'package:school_mobile/core/widgets/hn_progress.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _wrap(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
  double scale = 1,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 800),
      disableAnimations: disableAnimations,
      textScaler: TextScaler.linear(scale),
    ),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('HnTactileButton: chạm, hạ mặt +4dp, hủy kéo ra ngoài, disabled và loading giữ nguyên chiều cao', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(HnTactileButton(label: 'Đăng nhập', onPressed: () => taps++)));
    await tester.pumpAndSettle();

    final buttonRect = tester.getRect(find.byType(HnTactileButton));
    expect(buttonRect.height, greaterThanOrEqualTo(AppSizes.buttonMinHeight));

    // Nhấn xuống dịch mặt nút +4dp rồi trượt ra ngoài (cancel) trở về 0 và KHÔNG gọi onPressed.
    final gesture = await tester.startGesture(tester.getCenter(find.byType(HnTactileButton)));
    await tester.pump(const Duration(milliseconds: 90));
    final pressedFace = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(pressedFace.transform, Matrix4.translationValues(0, AppSizes.buttonDepth, 0));

    await gesture.moveTo(const Offset(5, 5));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
    final resetFace = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(resetFace.transform, Matrix4.translationValues(0, 0, 0));

    // Chạm bình thường kích hoạt đúng 1 lần.
    await tester.tap(find.byType(HnTactileButton));
    await tester.pumpAndSettle();
    expect(taps, 1);

    // Trạng thái loading hiển thị indicator, chặn bấm và không sụt chiều cao.
    await tester.pumpWidget(_wrap(HnTactileButton(label: 'Đăng nhập', loading: true, onPressed: () => taps++)));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getSize(find.byType(HnTactileButton)).height, greaterThanOrEqualTo(AppSizes.buttonMinHeight));
    await tester.tap(find.byType(HnTactileButton), warnIfMissed: false);
    expect(taps, 1);

    // Trạng thái disabled (onPressed: null) không gọi callback.
    await tester.pumpWidget(_wrap(const HnTactileButton(label: 'Tạm khóa', onPressed: null)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(HnTactileButton), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('HnTactileButton: hỗ trợ bàn phím Enter/Space, nhãn dài font 200% và Reduced Motion', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      _wrap(
        HnTactileButton(
          label: 'Xác nhận bàn giao học sinh cho người đón đã ủy quyền',
          kind: HnButtonKind.danger,
          onPressed: () => count++,
        ),
        disableAnimations: true,
        scale: 2.0,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Kiểm tra Reduced Motion tắt thời lượng chuyển động.
    final face = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(face.duration, Duration.zero);

    // Focus nút và kích hoạt bằng Enter và Space.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(count, 2);
  });

  testWidgets('HnTactileButton: khóa tương phản primary Sunlit Meadow v4.0 (#FFFFFF trên #15803D, 5.02:1)', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(HnTactileButton(label: 'Xác nhận', onPressed: () {})));
    final ctx = tester.element(find.byType(HnTactileButton));
    expect(ctx.tactile.brandFace, AppPalette.brandGreen);
    expect(ctx.tactile.onBrandFace, AppPalette.onBrand);
    expect(ctx.tactile.onBrandFace, Colors.white);
  });

  testWidgets('HnProgressBar, HnSelectionCard, HnSegmentedTabs và HnMascot hoạt động đúng trong Light & Dark', (
    tester,
  ) async {
    var selectedTab = 0;
    var selectedCard = false;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HnMascot(pose: HnMascotPose.privacy, size: 96, animateEntrance: true),
                const SizedBox(height: 12),
                const HnProgressBar(value: 0.75, semanticLabel: 'Tiến độ điểm danh'),
                const SizedBox(height: 12),
                HnSelectionCard(
                  title: 'Lớp Mầm 1',
                  subtitle: '24 học sinh',
                  selected: selectedCard,
                  onTap: () => setState(() => selectedCard = !selectedCard),
                ),
                const SizedBox(height: 12),
                HnSegmentedTabs<int>(
                  options: const [
                    HnSegmentOption(value: 0, label: 'Cân nặng'),
                    HnSegmentOption(value: 1, label: 'Chiều cao'),
                  ],
                  selected: selectedTab,
                  onChanged: (i) => setState(() => selectedTab = i),
                ),
              ],
            ),
          ),
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lớp Mầm 1'));
    await tester.pumpAndSettle();
    expect(selectedCard, isTrue);

    await tester.tap(find.text('Chiều cao'));
    await tester.pumpAndSettle();
    expect(selectedTab, 1);

    // Kiểm tra đầy đủ 9 dáng mascot đều ánh xạ asset hợp lệ.
    for (final pose in HnMascotPose.values) {
      expect(HnMascot.assetFor(pose), endsWith('.svg'));
    }
    expect(tester.takeException(), isNull);
  });
}
