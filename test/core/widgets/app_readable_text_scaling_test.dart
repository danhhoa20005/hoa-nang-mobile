import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_readable_text.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

final class _NonlinearOs200Scaler extends TextScaler {
  const _NonlinearOs200Scaler();

  @override
  double get textScaleFactor => 2.0;

  @override
  double scale(double fontSize) {
    if (fontSize <= 14.0) return fontSize * 2.0;
    if (fontSize >= 28.0) return fontSize * 1.45;
    final t = (fontSize - 14.0) / 14.0;
    return fontSize * (2.0 - 0.55 * t);
  }

  @override
  bool operator ==(Object other) => other is _NonlinearOs200Scaler;

  @override
  int get hashCode => runtimeType.hashCode;
}

double _effectivePaintScale(WidgetTester tester, Finder textFinder) {
  final textRender = tester.renderObject(textFinder);
  final readableRender = tester.renderObject(
    find.ancestor(of: textFinder, matching: find.byType(AppReadableText)).first,
  );
  final matrix = textRender.getTransformTo(readableRender);
  return matrix.storage[0];
}

void main() {
  group('HN9-011 / FR-011 True OS 100%/150%/200% & non-linear text scaling (no 1/textScaler cancellation)', () {
    test(
      'AppTextScale.minShrinkScaleFor preserves >= 0.88 of OS-scaled glyph size at 100%, 150%, 200%, and nonlinear',
      () {
        expect(AppTextScale.minShrinkScaleFor(TextScaler.noScaling), closeTo(0.88, 1e-4));
        expect(AppTextScale.minShrinkScaleFor(const TextScaler.linear(1.5)), closeTo(0.88, 1e-4));
        expect(AppTextScale.minShrinkScaleFor(const TextScaler.linear(2.0)), closeTo(0.88, 1e-4));
        expect(AppTextScale.minShrinkScaleFor(const _NonlinearOs200Scaler()), closeTo(0.88, 1e-4));
        // At AppTextScale.small (0.88x), text is already at the minimum floor so paint shrink floor is 1.0.
        expect(AppTextScale.minShrinkScaleFor(const TextScaler.linear(0.88)), closeTo(1.0, 1e-4));
      },
    );

    for (final scalerEntry in <(String, TextScaler)>[
      ('100%', TextScaler.noScaling),
      ('150%', const TextScaler.linear(1.5)),
      ('200%', const TextScaler.linear(2.0)),
      ('nonlinear-200%', const _NonlinearOs200Scaler()),
    ]) {
      testWidgets(
        'post-transform glyph scale stays 1.0 on wrapped text and >= 0.88 on bounded single-line text at ${scalerEntry.$1}',
        (tester) async {
          const baseStyle = TextStyle(fontSize: 14, height: 1.35);
          const wrappedSentence = 'Cảnh báo dị ứng hải sản và đậu phộng cần kiểm tra kỹ trước giờ ăn';
          const boundedWord = 'Notifications';

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              home: MediaQuery(
                data: MediaQueryData(size: const Size(320, 720), textScaler: scalerEntry.$2),
                child: const Scaffold(
                  body: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppReadableText(wrappedSentence, style: baseStyle),
                        SizedBox(height: 12),
                        SizedBox(
                          width: 190,
                          child: AppReadableText(boundedWord, style: baseStyle, singleLineOnly: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final wrappedPaintScale = _effectivePaintScale(tester, find.text(wrappedSentence));
          expect(wrappedPaintScale, closeTo(1.0, 1e-3));

          final singleWordPaintScale = _effectivePaintScale(tester, find.text(boundedWord));
          expect(singleWordPaintScale, greaterThanOrEqualTo(AppTextScale.minAllowedFactor - 1e-3));

          // Verify true post-transform height grows proportionally with OS TextScaler!
          final refSingleLine = TextPainter(
            text: const TextSpan(text: 'A', style: baseStyle),
            textDirection: TextDirection.ltr,
            textScaler: scalerEntry.$2,
          )..layout();
          final expectedLineHeight = refSingleLine.height;
          refSingleLine.dispose();

          final singleWordVisualHeight = tester.getSize(find.byType(AppReadableText).last).height;
          expect(singleWordVisualHeight, greaterThanOrEqualTo(expectedLineHeight * 0.88 - 0.5));
        },
      );
    }

    for (final locale in const [Locale('vi'), Locale('en')]) {
      for (final brightness in const [Brightness.light, Brightness.dark]) {
        testWidgets(
          '320dp @ 200% OS scale (${locale.languageCode}, ${brightness.name}) renders core chrome with 0 overflow and >= 0.88 paint scale',
          (tester) async {
            tester.view.physicalSize = const Size(320, 760);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            final isVi = locale.languageCode == 'vi';
            final btnLabel = isVi ? 'Xác nhận bàn giao học sinh an toàn' : 'Confirm verified student handover';
            final chipLabel = isVi ? 'Dị ứng nghiêm trọng: Đậu phộng' : 'Severe allergy: Peanuts';

            await tester.pumpWidget(
              MaterialApp(
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: AppTheme.build(RoleTheme.teacher, brightness),
                builder: (ctx, child) => MediaQuery(
                  data: MediaQuery.of(ctx)
                      .copyWith(size: const Size(320, 760), textScaler: const TextScaler.linear(2.0)),
                  child: child!,
                ),
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HnSegmentedTabs<int>(
                          selected: 0,
                          onChanged: (_) {},
                          options: [
                            HnSegmentOption(value: 0, label: isVi ? 'Tài chính' : 'Finance'),
                            HnSegmentOption(value: 1, label: isVi ? 'Nhân sự' : 'Staffing'),
                            HnSegmentOption(value: 2, label: isVi ? 'Bếp ăn' : 'Kitchen'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppButton(label: btnLabel, onPressed: () {}),
                        const SizedBox(height: 12),
                        AppStatusChip(label: chipLabel, tone: StatusTone.danger),
                      ],
                    ),
                  ),
                  bottomNavigationBar: LucianNotchedNavBar(
                    selectedIndex: 0,
                    onSelected: (_) {},
                    items: [
                      LucianNotchedNavItem(
                        label: isVi ? 'Trang chủ' : 'Home',
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home_rounded,
                      ),
                      LucianNotchedNavItem(
                        label: isVi ? 'Điểm danh' : 'Attendance',
                        icon: Icons.fact_check_outlined,
                        selectedIcon: Icons.fact_check_rounded,
                      ),
                      LucianNotchedNavItem(
                        label: isVi ? 'Đón trả' : 'Pickups',
                        icon: Icons.escalator_warning_outlined,
                        selectedIcon: Icons.escalator_warning_rounded,
                        badgeCount: 5,
                      ),
                      LucianNotchedNavItem(
                        label: isVi ? 'Menu' : 'Menu',
                        icon: Icons.menu_outlined,
                        selectedIcon: Icons.menu_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(_effectivePaintScale(tester, find.text(btnLabel)), greaterThanOrEqualTo(0.88 - 1e-3));
          },
        );
      }
    }

    test('routine UI typography across lib/ uses fontSize >= 12sp and minSingleLineScale >= 0.88', () {
      final fontRegex = RegExp(r'fontSize\s*:\s*([0-9]+(?:\.[0-9]+)?)');
      final minScaleRegex = RegExp(r'minSingleLineScale\s*:\s*([0-9]+(?:\.[0-9]+)?)');
      const allowedBadgeFiles = <String>{
        'lib/core/widgets/lucian_bell_button.dart',
        'lib/core/widgets/lucian_notched_nav_bar.dart',
      };

      final fontViolations = <String>[];
      final scaleViolations = <String>[];

      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final normalizedPath = entity.path.replaceAll(r'\', '/');
        if (normalizedPath.contains('/l10n/')) continue;
        final content = entity.readAsStringSync();

        for (final match in fontRegex.allMatches(content)) {
          final size = double.parse(match.group(1)!);
          if (size < 12.0) {
            final isAllowedNumericBadge = allowedBadgeFiles.contains(normalizedPath) && size == 10.0;
            if (!isAllowedNumericBadge) {
              final line = '\n'.allMatches(content.substring(0, match.start)).length + 1;
              fontViolations.add('$normalizedPath:$line (fontSize: $size)');
            }
          }
        }

        for (final match in minScaleRegex.allMatches(content)) {
          final minScale = double.parse(match.group(1)!);
          if (minScale < AppTextScale.minAllowedFactor) {
            final line = '\n'.allMatches(content.substring(0, match.start)).length + 1;
            scaleViolations.add('$normalizedPath:$line (minSingleLineScale: $minScale)');
          }
        }
      }

      expect(fontViolations, isEmpty, reason: 'Found routine fontSize < 12.0sp: $fontViolations');
      expect(scaleViolations, isEmpty, reason: 'Found minSingleLineScale < 0.88: $scaleViolations');
    });
  });
}
