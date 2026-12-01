import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';

/// Tính độ sáng tương đối sRGB theo chuẩn WCAG 2.2 (Phụ lục A — HOA_NANG_UI_UX_MANIFESTO.md).
double _relativeLuminance(Color color) {
  double linear(double channel) =>
      channel <= 0.03928 ? channel / 12.92 : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b);
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

Color _hex(String raw) {
  final clean = raw.replaceFirst('#', '');
  final argb = clean.length == 6 ? 'FF$clean' : clean;
  return Color(int.parse(argb, radix: 16));
}

void main() {
  group('Sunny Garden Design Tokens & WCAG 2.2 AA Contrast (Manifesto §4 & Phụ lục A)', () {
    test('toàn bộ 39 cặp màu trong Phụ lục A đạt ngưỡng WCAG 2.2 AA (4.5:1 chữ thường, 3.0:1 outline/focus)', () {
      const sLight = SemanticColors.light;
      const sDark = SemanticColors.dark;
      const aLight = ActivityColors.light;
      const aDark = ActivityColors.dark;

      final textPairs = <(String, Color, Color)>[
        ('Light primary / white', Colors.white, AppPalette.parentPrimary),
        ('Light body / background', AppPalette.textPrimary, AppPalette.background),
        ('Light muted / background', AppPalette.textMuted, AppPalette.background),
        ('Light muted / white', AppPalette.textMuted, AppPalette.surface),
        ('Light primary / cream', AppPalette.parentPrimary, AppPalette.background),
        ('Light disabled text', AppPalette.disabledText, AppPalette.disabledContainer),
        ('Light meal', aLight.meal.foreground, aLight.meal.container),
        ('Light sleep', aLight.sleep.foreground, aLight.sleep.container),
        ('Light care', aLight.care.foreground, aLight.care.container),
        ('Light learning', aLight.learning.foreground, aLight.learning.container),
        ('Light attendance', aLight.attendance.foreground, aLight.attendance.container),
        ('Light emotion', aLight.emotion.foreground, aLight.emotion.container),
        ('Light success', sLight.success, sLight.successContainer),
        ('Light warning', sLight.warning, sLight.warningContainer),
        ('Light danger', sLight.danger, sLight.dangerContainer),
        ('Light neutral', sLight.neutral, sLight.neutralContainer),
        ('Light error CTA / white', Colors.white, sLight.danger),
        ('Light secondary / white', Colors.white, AppPalette.teacherPrimary),
        ('Dark primary', AppPalette.darkParentOnPrimary, AppPalette.darkParentPrimary),
        ('Dark primary on background', AppPalette.darkParentPrimary, AppPalette.darkBackground),
        ('Dark body on background', AppPalette.darkText, AppPalette.darkBackground),
        ('Dark body on surface', AppPalette.darkText, AppPalette.darkSurface),
        ('Dark muted on surface', AppPalette.darkMuted, AppPalette.darkSurface),
        ('Dark disabled', AppPalette.darkDisabledText, AppPalette.darkDisabledContainer),
        ('Dark meal', aDark.meal.foreground, aDark.meal.container),
        ('Dark sleep', aDark.sleep.foreground, aDark.sleep.container),
        ('Dark care', aDark.care.foreground, aDark.care.container),
        ('Dark learning', aDark.learning.foreground, aDark.learning.container),
        ('Dark attendance', aDark.attendance.foreground, aDark.attendance.container),
        ('Dark emotion', aDark.emotion.foreground, aDark.emotion.container),
        ('Dark success', sDark.success, sDark.successContainer),
        ('Dark danger', sDark.danger, sDark.dangerContainer),
        ('Dark neutral', sDark.neutral, sDark.neutralContainer),
        ('Dark secondary', AppPalette.darkTeacherOnPrimary, AppPalette.darkTeacherPrimary),
      ];

      final nonTextPairs = <(String, Color, Color)>[
        ('Light input outline / white', AppPalette.outlineInteractive, AppPalette.surface),
        ('Light input outline / cream', AppPalette.outlineInteractive, AppPalette.background),
        ('Light focus / cream', AppPalette.focusRing, AppPalette.background),
        ('Dark outline on surface', AppPalette.darkOutlineInteractive, AppPalette.darkSurface),
        ('Dark focus on surface', AppPalette.darkFocusRing, AppPalette.darkSurface),
      ];

      expect(textPairs.length + nonTextPairs.length, 39);

      for (final (name, fg, bg) in textPairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '$name contrast ${ratio.toStringAsFixed(2)}:1 < 4.5:1');
      }
      for (final (name, fg, bg) in nonTextPairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(ratio, greaterThanOrEqualTo(3.0), reason: '$name contrast ${ratio.toStringAsFixed(2)}:1 < 3.0:1');
      }
    });

    test(
      'design-system/tokens.json đồng bộ 1:1 với các hằng số Dart trong AppPalette/SemanticColors/ActivityColors',
      () {
        final file = File('design-system/tokens.json');
        expect(file.existsSync(), isTrue, reason: 'Thiếu nguồn sự thật design-system/tokens.json');
        final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final colors = json['colors'] as Map<String, dynamic>;
        final light = colors['light'] as Map<String, dynamic>;
        final dark = colors['dark'] as Map<String, dynamic>;

        expect(_hex(light['background'] as String), AppPalette.background);
        expect(_hex(light['surface'] as String), AppPalette.surface);
        expect(_hex(light['surfaceSubtle'] as String), AppPalette.surfaceSubtle);
        expect(_hex(light['onSurface'] as String), AppPalette.textPrimary);
        expect(_hex(light['onSurfaceMuted'] as String), AppPalette.textMuted);
        expect(_hex(light['primary'] as String), AppPalette.parentPrimary);
        expect(_hex(light['secondary'] as String), AppPalette.teacherPrimary);
        expect(_hex(light['outlineInteractive'] as String), AppPalette.outlineInteractive);
        expect(_hex(light['focusRing'] as String), AppPalette.focusRing);

        expect(_hex(dark['background'] as String), AppPalette.darkBackground);
        expect(_hex(dark['surface'] as String), AppPalette.darkSurface);
        expect(_hex(dark['onSurface'] as String), AppPalette.darkText);
        expect(_hex(dark['primary'] as String), AppPalette.darkParentPrimary);
        expect(_hex(dark['secondary'] as String), AppPalette.darkTeacherPrimary);
        expect(_hex(dark['outlineInteractive'] as String), AppPalette.darkOutlineInteractive);
        expect(_hex(dark['focusRing'] as String), AppPalette.darkFocusRing);

        final typography = json['typography'] as Map<String, dynamic>;
        expect(typography['fontFamily'], AppTheme.brandFontFamily);
        expect((json['sizes'] as Map<String, dynamic>)['minTouch'], AppSizes.minTouch);
        expect((json['sizes'] as Map<String, dynamic>)['buttonMinHeight'], AppSizes.buttonMinHeight);
      },
    );

    test('AppTheme gắn font Nunito, ThemeExtension copyWith/lerp và đủ màu Light/Dark cho cả hai vai trò', () {
      for (final role in RoleTheme.values) {
        for (final brightness in Brightness.values) {
          final theme = AppTheme.build(role, brightness);
          expect(theme.textTheme.bodyLarge?.fontFamily, 'Nunito');
          expect(theme.textTheme.titleLarge?.fontFamily, 'Nunito');
          expect(theme.extension<SemanticColors>(), isNotNull);
          expect(theme.extension<ActivityColors>(), isNotNull);
          expect(
            theme.scaffoldBackgroundColor,
            brightness == Brightness.dark ? AppPalette.darkBackground : AppPalette.background,
          );
        }
      }

      // Kiểm tra lerp & copyWith trên ThemeExtension.
      final midSemantic = SemanticColors.light.lerp(SemanticColors.dark, 0.5);
      expect(midSemantic.copyWith(success: Colors.green).success, Colors.green);
      final midActivity = ActivityColors.light.lerp(ActivityColors.dark, 0.5);
      expect(midActivity.copyWith(meal: ActivityColors.dark.meal).meal.container, ActivityColors.dark.meal.container);
      expect(AppSpacing.screenGutter(320), 16);
      expect(AppSpacing.screenGutter(390), 20);
      expect(AppSpacing.screenGutter(768), 24);
    });
  });
}
