import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';

/// Tính độ sáng tương đối sRGB theo chuẩn WCAG 2.2 (Spec §3.3).
double _relativeLuminance(Color color) {
  double linear(double channel) =>
      channel <= 0.03928 ? channel / 12.92 : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b);
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

Color _hex(String raw) {
  final clean = raw.replaceFirst('#', '');
  final argb = clean.length == 6 ? 'FF$clean' : clean;
  return Color(int.parse(argb, radix: 16));
}

void main() {
  group('Green & Sunshine v3.0.0 Design Tokens & WCAG 2.2 AA Contrast (40 pairs)', () {
    test('toàn bộ 40 cặp màu Light/Dark đạt ngưỡng WCAG 2.2 AA (4.5:1 chữ thường, 3.0:1 outline/focus)', () {
      const sLight = SemanticColors.light;
      const sDark = SemanticColors.dark;
      const aLight = ActivityColors.light;
      const aDark = ActivityColors.dark;

      final textPairs = <(String, Color, Color)>[
        ('light.textPrimary/background', AppPalette.textPrimary, AppPalette.background),
        ('light.textSecondary/surfaceSubtle', AppPalette.textSecondary, AppPalette.surfaceSubtle),
        ('light.onBrand/brandGreen', AppPalette.onBrand, AppPalette.brandGreen),
        ('light.onActionStrong/actionStrong', AppPalette.onActionStrong, AppPalette.actionStrong),
        ('light.linkText/background', AppPalette.linkText, AppPalette.background),
        ('light.danger/surface', AppPalette.danger, AppPalette.surface),
        ('light.onDangerAction/dangerAction', AppPalette.onDangerAction, AppPalette.dangerAction),
        ('dark.textPrimary/background', AppPalette.darkText, AppPalette.darkBackground),
        ('dark.textSecondary/surfaceSubtle', AppPalette.darkTextSecondary, AppPalette.darkSurfaceSubtle),
        ('dark.onBrand/brandGreen', AppPalette.darkOnBrand, AppPalette.darkBrandGreen),
        ('dark.onActionStrong/actionStrong', AppPalette.darkOnActionStrong, AppPalette.darkActionStrong),
        ('dark.linkText/background', AppPalette.darkLinkText, AppPalette.darkBackground),
        ('dark.danger/surface', AppPalette.darkDanger, AppPalette.darkSurface),
        ('dark.onDangerAction/dangerAction', AppPalette.darkOnDangerAction, AppPalette.darkDangerAction),
        ('activity.meal.light', aLight.meal.foreground, aLight.meal.container),
        ('activity.meal.dark', aDark.meal.foreground, aDark.meal.container),
        ('activity.sleep.light', aLight.sleep.foreground, aLight.sleep.container),
        ('activity.sleep.dark', aDark.sleep.foreground, aDark.sleep.container),
        ('activity.care.light', aLight.care.foreground, aLight.care.container),
        ('activity.care.dark', aDark.care.foreground, aDark.care.container),
        ('activity.learning.light', aLight.learning.foreground, aLight.learning.container),
        ('activity.learning.dark', aDark.learning.foreground, aDark.learning.container),
        ('activity.attendance.light', aLight.attendance.foreground, aLight.attendance.container),
        ('activity.attendance.dark', aDark.attendance.foreground, aDark.attendance.container),
        ('activity.emotion.light', aLight.emotion.foreground, aLight.emotion.container),
        ('activity.emotion.dark', aDark.emotion.foreground, aDark.emotion.container),
        ('status.success.light', sLight.success, sLight.successContainer),
        ('status.success.dark', sDark.success, sDark.successContainer),
        ('status.info.light', sLight.info, sLight.infoContainer),
        ('status.info.dark', sDark.info, sDark.infoContainer),
        ('status.warning.light', sLight.warning, sLight.warningContainer),
        ('status.warning.dark', sDark.warning, sDark.warningContainer),
        ('status.danger.light', sLight.danger, sLight.dangerContainer),
        ('status.danger.dark', sDark.danger, sDark.dangerContainer),
        ('status.neutral.light', sLight.neutral, sLight.neutralContainer),
        ('status.neutral.dark', sDark.neutral, sDark.neutralContainer),
      ];

      final nonTextPairs = <(String, Color, Color)>[
        ('light.outlineInteractive/surfaceSubtle', AppPalette.outlineInteractive, AppPalette.surfaceSubtle),
        ('light.focusRing/surfaceSubtle', AppPalette.focusRing, AppPalette.surfaceSubtle),
        ('dark.outlineInteractive/surfaceSubtle', AppPalette.darkOutlineInteractive, AppPalette.darkSurfaceSubtle),
        ('dark.focusRing/surfaceSubtle', AppPalette.darkFocusRing, AppPalette.darkSurfaceSubtle),
      ];

      expect(textPairs.length + nonTextPairs.length, 40);

      for (final (name, fg, bg) in textPairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '$name contrast ${ratio.toStringAsFixed(2)}:1 < 4.5:1');
      }
      for (final (name, fg, bg) in nonTextPairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(ratio, greaterThanOrEqualTo(3.0), reason: '$name contrast ${ratio.toStringAsFixed(2)}:1 < 3.0:1');
      }

      // Chốt bất biến tương phản Sunlit Meadow v4.0: nút chính xanh lục bảo + chữ trắng đạt >= 5.0:1
      // và primaryContainer xanh nhạt luôn dùng chữ lục đậm >= 7.0:1.
      expect(_contrastRatio(AppPalette.onBrand, AppPalette.brandGreen), greaterThanOrEqualTo(5.0));
      expect(_contrastRatio(AppPalette.onBrandContainer, AppPalette.brandContainer), greaterThanOrEqualTo(7.0));
    });

    test('design-system/tokens.json v3.0.0 đồng bộ 1:1 với AppPalette, SemanticColors, ActivityColors và AppSizes', () {
      final file = File('design-system/tokens.json');
      expect(file.existsSync(), isTrue, reason: 'Thiếu nguồn sự thật design-system/tokens.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final colors = json['colors'] as Map<String, dynamic>;
      final light = colors['light'] as Map<String, dynamic>;
      final dark = colors['dark'] as Map<String, dynamic>;

      expect(_hex(light['background'] as String), AppPalette.background);
      expect(_hex(light['surface'] as String), AppPalette.surface);
      expect(_hex(light['surfaceSubtle'] as String), AppPalette.surfaceSubtle);
      expect(_hex(light['textPrimary'] as String), AppPalette.textPrimary);
      expect(_hex(light['textSecondary'] as String), AppPalette.textSecondary);
      expect(_hex(light['brandGreen'] as String), AppPalette.brandGreen);
      expect(_hex(light['onBrand'] as String), AppPalette.onBrand);
      expect(_hex(light['buttonDepth'] as String), AppPalette.buttonDepth);
      expect(_hex(light['actionStrong'] as String), AppPalette.actionStrong);
      expect(_hex(light['outlineInteractive'] as String), AppPalette.outlineInteractive);
      expect(_hex(light['focusRing'] as String), AppPalette.focusRing);
      expect(_hex(light['dangerAction'] as String), AppPalette.dangerAction);

      expect(_hex(dark['background'] as String), AppPalette.darkBackground);
      expect(_hex(dark['surface'] as String), AppPalette.darkSurface);
      expect(_hex(dark['surfaceSubtle'] as String), AppPalette.darkSurfaceSubtle);
      expect(_hex(dark['textPrimary'] as String), AppPalette.darkText);
      expect(_hex(dark['brandGreen'] as String), AppPalette.darkBrandGreen);
      expect(_hex(dark['onBrand'] as String), AppPalette.darkOnBrand);
      expect(_hex(dark['buttonDepth'] as String), AppPalette.darkButtonDepth);
      expect(_hex(dark['outlineInteractive'] as String), AppPalette.darkOutlineInteractive);
      expect(_hex(dark['focusRing'] as String), AppPalette.darkFocusRing);

      final typography = json['typography'] as Map<String, dynamic>;
      expect(typography['fontFamily'], AppTheme.brandFontFamily);
      final sizes = json['sizes'] as Map<String, dynamic>;
      expect(sizes['minTouch'], AppSizes.minTouch);
      expect(sizes['buttonFaceMinHeight'], AppSizes.buttonFaceMinHeight);
      expect(sizes['buttonDepth'], AppSizes.buttonDepth);
      expect(sizes['buttonMinHeight'], AppSizes.buttonMinHeight);
      expect(sizes['inputMinHeight'], AppSizes.inputMinHeight);
      expect(sizes['borderWidth'], AppSizes.borderWidth);
    });

    test('AppTheme gắn font Nunito, đầy đủ 3 ThemeExtension copyWith/lerp trên cả Light/Dark và mọi RoleTheme', () {
      for (final role in RoleTheme.values) {
        for (final brightness in Brightness.values) {
          final theme = AppTheme.build(role, brightness);
          expect(theme.textTheme.bodyLarge?.fontFamily, 'Nunito');
          expect(theme.textTheme.titleLarge?.fontFamily, 'Nunito');
          expect(theme.extension<SemanticColors>(), isNotNull);
          expect(theme.extension<ActivityColors>(), isNotNull);
          expect(theme.extension<TactileTheme>(), isNotNull);
          expect(
            theme.scaffoldBackgroundColor,
            brightness == Brightness.dark ? AppPalette.darkBackground : AppPalette.background,
          );
        }
      }

      final midSemantic = SemanticColors.light.lerp(SemanticColors.dark, 0.5);
      expect(midSemantic.copyWith(success: Colors.green).success, Colors.green);
      final midActivity = ActivityColors.light.lerp(ActivityColors.dark, 0.5);
      expect(midActivity.copyWith(meal: ActivityColors.dark.meal).meal.container, ActivityColors.dark.meal.container);
      final midTactile = TactileTheme.light.lerp(TactileTheme.dark, 0.5);
      expect(midTactile.copyWith(brandFace: Colors.lime).brandFace, Colors.lime);
      expect(AppSpacing.screenGutter(320), 16);
      expect(AppSpacing.screenGutter(390), 20);
      expect(AppSpacing.screenGutter(768), 24);
    });
  });
}
