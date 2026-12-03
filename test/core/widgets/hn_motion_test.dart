import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/hn_mascot.dart';
import 'package:school_mobile/core/widgets/hn_motion.dart';
import 'package:school_mobile/core/widgets/hn_progress.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light, bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(size: const Size(390, 844), disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('HnStaggerReveal và HnSunlitBackdrop kết thúc hữu hạn (Light/Dark & Reduced Motion)', (tester) async {
    for (final brightness in Brightness.values) {
      for (final reduced in [false, true]) {
        await tester.pumpWidget(
          _wrap(
            const Stack(
              children: [
                Positioned(top: 0, left: 0, right: 0, child: HnSunlitBackdrop(height: 220, tone: HnBackdropTone.dawn)),
                Positioned(
                  top: 100,
                  left: 0,
                  right: 0,
                  child: HnSunlitBackdrop(height: 180, tone: HnBackdropTone.parent),
                ),
                Positioned(
                  top: 220,
                  left: 0,
                  right: 0,
                  child: HnSunlitBackdrop(height: 180, tone: HnBackdropTone.teacher),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HnStaggerReveal(index: 0, child: Text('Card 0')),
                      HnStaggerReveal(index: 2, child: Text('Card 2')),
                    ],
                  ),
                ),
              ],
            ),
            brightness: brightness,
            disableAnimations: reduced,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Card 0'), findsOneWidget);
        expect(find.text('Card 2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('HnMascot interactive nhún vẫy khi chạm và HnProgressBar cập nhật mượt', (tester) async {
    var progress = 0.4;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const HnMascot(pose: HnMascotPose.wave, size: 96, animateEntrance: true, interactive: true),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HnProgressBar(value: progress, semanticLabel: 'Tiến độ'),
              ),
              TextButton(onPressed: () => setState(() => progress = 0.9), child: const Text('Cập nhật')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(HnMascot));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cập nhật'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
