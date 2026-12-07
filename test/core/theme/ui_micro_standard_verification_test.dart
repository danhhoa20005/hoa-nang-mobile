import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/config/app_build_info.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/network/api_response.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';
import 'package:school_mobile/core/theme/app_typography.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/core/widgets/lucian_otp_input.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_calendar.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_note_sheet.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_note_sheet.dart';
import 'package:school_mobile/features/settings/presentation/widgets/brand_kit_media_sections.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

double _relativeLuminance(Color c) {
  double linearize(double channel) =>
      channel <= 0.03928 ? channel / 12.92 : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linearize(c.r) + 0.7152 * linearize(c.g) + 0.0722 * linearize(c.b);
}

double _contrastRatio(Color foreground, Color background) {
  final effectiveFg = foreground.a < 1.0 ? Color.alphaBlend(foreground, background) : foreground;
  final l1 = _relativeLuminance(effectiveFg);
  final l2 = _relativeLuminance(background);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  group('MIC-001 & MIC-002: Đồng bộ 1:1 design-system/tokens.json v7.1.0 ↔ AppTypography/AppTokens/AppTheme', () {
    test('Đường dẫn tài liệu trong AGENTS.md và CHANGELOG.md hợp lệ, không còn link chết MANIFESTO', () {
      final agents = File('AGENTS.md').readAsStringSync();
      final changelog = File('design-system/CHANGELOG.md').readAsStringSync();
      expect(agents.contains('HOA_NANG_UI_UX_MANIFESTO.md'), isFalse);
      expect(changelog.contains('](./HOA_NANG_UI_UX_MANIFESTO.md)'), isFalse);
      expect(File('design-system/HOA_NANG_UI_UX_MASTER_SPEC.md').existsSync(), isTrue);
      expect(File('design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md').existsSync(), isTrue);
      expect(File('design-system/tokens.json').existsSync(), isTrue);
    });

    test('Toàn bộ 16 semantic text styles và 15 slot TextTheme khớp 1:1 tokens.json v7.1.0', () {
      final jsonMap = jsonDecode(File('design-system/tokens.json').readAsStringSync()) as Map<String, dynamic>;
      expect(jsonMap['version'], '7.1.0');

      final typographyJson = jsonMap['typography'] as Map<String, dynamic>;
      final scaleJson = typographyJson['scale'] as Map<String, dynamic>;
      final theme = AppTheme.build(RoleTheme.parent, Brightness.light);
      final appText = theme.extension<AppTypography>()!;

      final dartStyles = <String, TextStyle>{
        'display': appText.display,
        'pageTitle': appText.pageTitle,
        'section': appText.section,
        'subpageTitle': appText.subpageTitle,
        'appBarTitle': appText.appBarTitle,
        'cardTitle': appText.cardTitle,
        'bodyEmphasis': appText.bodyEmphasis,
        'body': appText.body,
        'rowTitle': appText.rowTitle,
        'formLabel': appText.formLabel,
        'button': appText.button,
        'supporting': appText.supporting,
        'smallLabel': appText.smallLabel,
        'caption': appText.caption,
        'tab': appText.tab,
        'financial': appText.financial,
      };

      for (final entry in dartStyles.entries) {
        final spec = scaleJson[entry.key] as Map<String, dynamic>;
        final style = entry.value;
        final expectedSize = (spec['size'] as num).toDouble();
        final expectedLineHeight = (spec['lineHeight'] as num).toDouble();
        final expectedWeight = spec['weight'] as int;
        final expectedTracking = ((spec['letterSpacing'] as num?) ?? 0).toDouble();

        expect(style.fontFamily, AppTypography.fontFamily, reason: '${entry.key}.fontFamily');
        expect(style.fontSize, expectedSize, reason: '${entry.key}.fontSize');
        expect(style.height, closeTo(expectedLineHeight / expectedSize, 0.0001), reason: '${entry.key}.height');
        expect(style.fontWeight?.value, expectedWeight, reason: '${entry.key}.fontWeight');
        expect(style.letterSpacing, closeTo(expectedTracking, 0.0001), reason: '${entry.key}.letterSpacing');
        expect(style.fontSize, greaterThanOrEqualTo(AppTypography.minRoutineTextSize));
      }

      // Kiểm tra tường minh đủ 15 slot TextTheme — không để sót default Material 2021.
      final tt = theme.textTheme;
      final all15 = <String, TextStyle?>{
        'displayLarge': tt.displayLarge,
        'displayMedium': tt.displayMedium,
        'displaySmall': tt.displaySmall,
        'headlineLarge': tt.headlineLarge,
        'headlineMedium': tt.headlineMedium,
        'headlineSmall': tt.headlineSmall,
        'titleLarge': tt.titleLarge,
        'titleMedium': tt.titleMedium,
        'titleSmall': tt.titleSmall,
        'bodyLarge': tt.bodyLarge,
        'bodyMedium': tt.bodyMedium,
        'bodySmall': tt.bodySmall,
        'labelLarge': tt.labelLarge,
        'labelMedium': tt.labelMedium,
        'labelSmall': tt.labelSmall,
      };
      for (final slot in all15.entries) {
        expect(slot.value, isNotNull, reason: '${slot.key} phải được ánh xạ tường minh');
        expect(slot.value!.fontFamily, AppTypography.fontFamily, reason: '${slot.key}.fontFamily');
        expect(slot.value!.fontSize, greaterThanOrEqualTo(12), reason: '${slot.key} >= 12sp');
      }
      expect(theme.appBarTheme.titleTextStyle, appText.appBarTitle);
    });

    test('Spacing, Breakpoints, Radius, Sizes và Motion khớp 1:1 tokens.json v7.1.0', () {
      final jsonMap = jsonDecode(File('design-system/tokens.json').readAsStringSync()) as Map<String, dynamic>;
      final sp = jsonMap['spacing'] as Map<String, dynamic>;
      final sz = jsonMap['sizes'] as Map<String, dynamic>;
      final bp = jsonMap['breakpoints'] as Map<String, dynamic>;

      expect(AppSpacing.xxs, (sp['xxs'] as num).toDouble());
      expect(AppSpacing.xs, (sp['xs'] as num).toDouble());
      expect(AppSpacing.sm, (sp['sm'] as num).toDouble());
      expect(AppSpacing.md, (sp['md'] as num).toDouble());
      expect(AppSpacing.lg, (sp['lg'] as num).toDouble());
      expect(AppSpacing.xl, (sp['xl'] as num).toDouble());
      expect(AppSpacing.xxl, (sp['xxl'] as num).toDouble());
      expect(AppSpacing.xxxl, (sp['xxxl'] as num).toDouble());
      expect(AppSpacing.touch, (sp['touch'] as num).toDouble());
      expect(AppSpacing.sectionLarge, (sp['sectionLarge'] as num).toDouble());
      expect(AppSpacing.paragraphNormal, (sp['paragraphNormal'] as num).toDouble());
      expect(AppSpacing.paragraphLong, (sp['paragraphLong'] as num).toDouble());

      expect(AppBreakpoints.compactMax, (bp['compactBelow'] as num).toDouble());
      expect(AppBreakpoints.mediumMin, (bp['mediumMin'] as num).toDouble());
      expect(AppBreakpoints.expandedMin, (bp['expandedMin'] as num).toDouble());
      expect(AppBreakpoints.wideMin, (bp['wideMin'] as num).toDouble());

      expect(AppSizes.minTouch, (sz['minTouch'] as num).toDouble());
      expect(AppSizes.buttonMinHeight, (sz['buttonMinHeight'] as num).toDouble());
      expect(AppSizes.inputMinHeight, (sz['inputMinHeight'] as num).toDouble());
      expect(AppSizes.searchMinHeight, (sz['searchMinHeight'] as num).toDouble());
      expect(AppSizes.textAreaMinHeight, (sz['textAreaMinHeight'] as num).toDouble());
      expect(AppSizes.rowOneLineMinHeight, (sz['rowOneLineMinHeight'] as num).toDouble());
      expect(AppSizes.rowTwoLineMinHeight, (sz['rowTwoLineMinHeight'] as num).toDouble());
      expect(AppSizes.rowThreeLineMinHeight, (sz['rowThreeLineMinHeight'] as num).toDouble());
      expect(AppSizes.dividerWidth, (sz['dividerWidth'] as num).toDouble());
      expect(AppSizes.borderWidth, (sz['borderWidth'] as num).toDouble());
      expect(AppSizes.gridTileMinWidthDefault, (sz['gridTileMinWidthDefault'] as num).toDouble());
    });
  });

  group('MIC-007: Kiểm chứng tương phản WCAG 2.2 composited cho Light & Dark trên toàn bộ vai trò', () {
    for (final role in RoleTheme.values) {
      for (final brightness in Brightness.values) {
        test('Tương phản ${role.name}/${brightness.name} đạt >= 4.5:1 chữ và >= 3.0:1 biên/focus', () {
          final theme = AppTheme.build(role, brightness);
          final scheme = theme.colorScheme;
          final semantic = theme.extension<SemanticColors>()!;
          final activity = theme.extension<ActivityColors>()!;
          final tactile = theme.extension<TactileTheme>()!;
          final surfaceSubtle = brightness == Brightness.dark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
          final focusRing = brightness == Brightness.dark ? AppPalette.darkFocusRing : AppPalette.focusRing;

          expect(_contrastRatio(scheme.onSurface, theme.scaffoldBackgroundColor), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(scheme.onSurfaceVariant, surfaceSubtle), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(scheme.onSecondary, scheme.secondary), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(scheme.error, scheme.surface), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(tactile.onBrandFace, tactile.brandFace), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(tactile.onDangerFace, tactile.dangerFace), greaterThanOrEqualTo(4.5));
          expect(_contrastRatio(tactile.outlineInteractive, surfaceSubtle), greaterThanOrEqualTo(3.0));
          expect(_contrastRatio(focusRing, surfaceSubtle), greaterThanOrEqualTo(3.0));

          for (final pair in [
            (semantic.success, semantic.successContainer),
            (semantic.info, semantic.infoContainer),
            (semantic.warning, semantic.warningContainer),
            (semantic.danger, semantic.dangerContainer),
            (semantic.neutral, semantic.neutralContainer),
          ]) {
            expect(_contrastRatio(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
          }

          for (final tone in [
            activity.meal,
            activity.sleep,
            activity.care,
            activity.learning,
            activity.attendance,
            activity.emotion,
          ]) {
            expect(_contrastRatio(tone.foreground, tone.container), greaterThanOrEqualTo(4.5));
          }
        });
      }
    }
  });

  group(
    'MIC-003, MIC-004, MIC-006, MIC-011: Accessibility Guidelines & Stress 320×568 + 100%/200% font + VI/EN + Dark',
    () {
      for (final cfg in const [
        (Locale('vi'), Brightness.light, false, 1.0),
        (Locale('vi'), Brightness.light, false, 2.0),
        (Locale('en'), Brightness.dark, true, 2.0),
      ]) {
        testWidgets(
          'Shared micro components đạt Flutter guidelines ở 320×568 + ${(cfg.$4 * 100).round()}% (${cfg.$1.languageCode}/${cfg.$2.name})',
          (tester) async {
            final handle = tester.ensureSemantics();
            try {
              tester.view.physicalSize = const Size(320, 568);
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);

              final textCtrl = TextEditingController();
              addTearDown(textCtrl.dispose);

              await tester.pumpWidget(
                MediaQuery(
                  data: MediaQueryData(
                    size: const Size(320, 568),
                    textScaler: TextScaler.linear(cfg.$4),
                    disableAnimations: cfg.$3,
                  ),
                  child: MaterialApp(
                    theme: AppTheme.build(RoleTheme.parent, cfg.$2),
                    locale: cfg.$1,
                    localizationsDelegates: AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    home: Scaffold(
                      appBar: AppBar(title: const Text('Điểm danh · ắ ẵ ặ ế ễ ệ ₫')),
                      body: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSearchBar(onChanged: (_) {}),
                            const SizedBox(height: AppSpacing.sm),
                            AppDateSelector(date: DateTime(2026, 12, 4), onChanged: (_) {}),
                            const SizedBox(height: AppSpacing.sm),
                            AppTextField(
                              controller: textCtrl,
                              label: 'Ghi chú dị ứng',
                              hint: 'Tôm, cua, đậu phộng · 12.500.000 ₫',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const AppInlineErrorText(
                              message: 'Chưa xác nhận được giao dịch 12.500.000 ₫. Vui lòng thử lại.',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                const AppStatusChip(label: 'Có mặt', tone: StatusTone.success),
                                AppFilterChip(label: 'Dị ứng', count: 2, selected: true, onSelected: (_) {}),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            HnSegmentedTabs<int>(
                              selected: 0,
                              onChanged: (_) {},
                              options: const [
                                HnSegmentOption(value: 0, label: 'Hôm nay'),
                                HnSegmentOption(value: 1, label: 'Lịch sử'),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppButton(label: 'Lưu điểm danh', icon: Icons.check_rounded, onPressed: () {}),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
              await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
              await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
              await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(tester, meetsGuideline(textContrastGuideline));
            } finally {
              handle.dispose();
            }
          },
        );
      }
    },
  );

  group('MIC-015: Cổng tĩnh chống trôi token & vi phạm khả năng đọc trong lib/', () {
    test(
      'Không tồn tại ellipsis, justify, forceStrutHeight, shrinkWrap, VisualDensity.compact hay clamp text toàn cục',
      () {
        final libDir = Directory('lib');
        final dartFiles = libDir
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart') && !f.path.contains('l10n/gen'))
            .toList(growable: false);

        final forbidden = <String, RegExp>{
          'TextOverflow.ellipsis': RegExp(r'TextOverflow\.ellipsis'),
          'TextAlign.justify': RegExp(r'TextAlign\.justify'),
          'forceStrutHeight': RegExp(r'forceStrutHeight'),
          'MaterialTapTargetSize.shrinkWrap': RegExp(r'MaterialTapTargetSize\.shrinkWrap'),
          'VisualDensity.compact': RegExp(r'VisualDensity\.compact'),
          'textScaleFactor (deprecated)': RegExp(r'\btextScaleFactor\b'),
        };

        final violations = <String>[];
        final noScalingFiles = <String>[];
        const allowedNoScaling = {
          'lib/core/widgets/lucian_bell_button.dart',
          'lib/core/widgets/lucian_notched_nav_bar.dart',
          'lib/core/widgets/app_card.dart',
        };

        for (final file in dartFiles) {
          final normPath = file.path.replaceAll('\\', '/');
          final lines = file.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final line = lines[i];
            if (line.trimLeft().startsWith('//')) continue;
            for (final rule in forbidden.entries) {
              if (rule.value.hasMatch(line)) {
                // Cho phép nhánh switch đọc TextAlign.justify bên trong AppReadableText.
                if (rule.key == 'TextAlign.justify' && normPath == 'lib/core/widgets/app_readable_text.dart') continue;
                violations.add('${rule.key} tại $normPath:${i + 1}');
              }
            }
            if (line.contains('TextScaler.noScaling')) {
              noScalingFiles.add('$normPath:${i + 1}');
              if (!allowedNoScaling.contains(normPath)) {
                violations.add('TextScaler.noScaling ngoài allowlist tại $normPath:${i + 1}');
              }
            }
          }
        }

        expect(violations, isEmpty, reason: 'Phát hiện vi phạm chuẩn vi mô:\n${violations.join('\n')}');
        expect(noScalingFiles.length, lessThanOrEqualTo(3));
      },
    );

    test('Không tồn tại số cứng 4/8/12/16/20/24/32/40/48/64 trong SizedBox 1 chiều, EdgeInsets hay spacing', () {
      final libDir = Directory('lib');
      final dartFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) =>
                f.path.endsWith('.dart') &&
                !f.path.contains('l10n/gen') &&
                !f.path.endsWith('core/theme/app_tokens.dart') &&
                !f.path.endsWith('app/theme/app_theme.dart'),
          )
          .toList(growable: false);

      final spacingExpr = RegExp(
        r'SizedBox\(\s*(?:width|height):\s*\d+(?:\.\d+)?\s*,?\s*\)'
        r'|EdgeInsets\.(?:all|symmetric|only|fromLTRB)\([^()]*\)'
        r'|\b(?:spacing|runSpacing|mainAxisSpacing|crossAxisSpacing):\s*\d+(?:\.\d+)?\b',
      );
      final numPattern = RegExp(r'[:(,]\s*(\d+(?:\.\d+)?)\b');
      const exactSteps = {'4', '8', '12', '16', '20', '24', '32', '40', '48', '64'};

      final violations = <String>[];
      for (final file in dartFiles) {
        final normPath = file.path.replaceAll('\\', '/');
        final content = file.readAsStringSync();
        for (final match in spacingExpr.allMatches(content)) {
          final snippet = match.group(0)!;
          final nums = numPattern.allMatches(snippet).map((m) => m.group(1)!).toList();
          if (nums.any(exactSteps.contains)) {
            final lineNo = '\n'.allMatches(content.substring(0, match.start)).length + 1;
            violations.add('$normPath:$lineNo -> ${snippet.replaceAll(RegExp(r'\s+'), ' ')}');
          }
        }
      }

      expect(violations, isEmpty, reason: 'Còn số cứng khớp AppSpacing:\n${violations.join('\n')}');
    });

    test('Không tồn tại mã màu hex thô Color(0x...) trong hn_motion.dart, splash_page.dart và app_theme.dart', () {
      const guardedFiles = [
        'lib/core/widgets/hn_motion.dart',
        'lib/features/auth/presentation/pages/splash_page.dart',
        'lib/app/theme/app_theme.dart',
      ];
      final hexRe = RegExp(r'Color\(\s*0x[0-9A-Fa-f]+');
      final violations = <String>[];

      for (final path in guardedFiles) {
        final lines = File(path).readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          if (hexRe.hasMatch(line)) {
            violations.add('$path:${i + 1} -> ${line.trim()}');
          }
        }
      }

      expect(violations, isEmpty, reason: 'Phát hiện mã màu hex thô ngoài AppPalette:\n${violations.join('\n')}');
    });

    test('PT-03: Tương phản WCAG 2.2 AA (>= 4.5:1) cho floatingLabelStyle Light/Dark và huy hiệu nav badge', () {
      final lightTheme = AppTheme.build(RoleTheme.parent, Brightness.light);
      final darkTheme = AppTheme.build(RoleTheme.teacher, Brightness.dark);

      final lightFloatingFg = lightTheme.inputDecorationTheme.floatingLabelStyle!.color!;
      final lightInputFill = lightTheme.inputDecorationTheme.fillColor!;
      final darkFloatingFg = darkTheme.inputDecorationTheme.floatingLabelStyle!.color!;
      final darkInputFill = darkTheme.inputDecorationTheme.fillColor!;

      expect(_contrastRatio(lightFloatingFg, lightInputFill), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(darkFloatingFg, darkInputFill), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(Colors.white, AppPalette.dangerAction), greaterThanOrEqualTo(4.5));
    });

    test('PT-04 & P-07/P-09: RedactedLogger che pickupCode/pickupQrPayload và parser tiền từ chối số âm', () {
      final scrubbed = RedactedLogger.redact('{"pickupCode":"849201","pickupQrPayload":"qr-secret-token"}');
      expect(scrubbed.contains('849201'), isFalse);
      expect(scrubbed.contains('qr-secret-token'), isFalse);

      final valid = <String, Object?>{'amount': 150000, 'emptyField': null};
      expect(valid.requireNonNegativeMoney('amount'), 150000);
      expect(valid.nullableNonNegativeMoney('emptyField'), isNull);

      final negative = <String, Object?>{'amount': -1};
      expect(() => negative.requireNonNegativeMoney('amount'), throwsException);
    });

    testWidgets('PT-03: Bottom sheet ghi chú chăm sóc & điểm danh không tràn ở 320x568 + 200% font + bàn phím ảo mở', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 568);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      late BuildContext hostCtx;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (ctx) {
                hostCtx = ctx;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      unawaitedCall(() => showStudentNoteSheet(hostCtx, studentName: 'Nguyễn Minh Anh', initialNote: 'Ăn ít'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      unawaitedCall(() => showAttendanceNoteSheet(hostCtx, studentName: 'Nguyễn Minh Anh', initialNote: 'Đi muộn'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('AppBuildInfo đồng bộ tuyệt đối với version trong pubspec.yaml và nâng cấp SemVer hợp lệ', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)', multiLine: true).firstMatch(pubspec);
      expect(match, isNotNull, reason: 'pubspec.yaml phải khai báo version chuẩn X.Y.Z+build');
      expect(AppBuildInfo.appVersion, match!.group(1));
      expect(AppBuildInfo.displayVersion, 'v${match.group(1)}');
      expect(AppReleaseInfo.compareSemver(AppBuildInfo.appVersion, '0.1.0'), greaterThan(0));
    });

    testWidgets(
      'Rà soát co giãn v0.2.0: OTP, MorphButton, AttendanceCalendar, BrandKit & AppUpdateDialog không tràn ở 320x568 & 844x390 @ 200%',
      (tester) async {
        await initializeDateFormatting('vi');
        final otpController = TextEditingController(text: '123456');
        addTearDown(otpController.dispose);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final viewport in const [Size(320, 568), Size(844, 390)]) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = viewport;

          late BuildContext hostCtx;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (ctx, child) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
              home: Scaffold(
                body: Builder(
                  builder: (ctx) {
                    hostCtx = ctx;
                    return ListView(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      children: [
                        LucianOtpInput(controller: otpController, label: 'Mã xác nhận bàn giao 6 số'),
                        const SizedBox(height: AppSpacing.sm),
                        AttendanceCalendar(
                          month: DateTime(2026, 12),
                          todayKey: '2026-12-07',
                          selectedDateKey: '2026-12-07',
                          byDateKey: const {
                            '2026-12-01': AttendanceRecord(
                              id: 'a1',
                              studentId: 's1',
                              dateKey: '2026-12-01',
                              rawStatus: 'present',
                            ),
                            '2026-12-02': AttendanceRecord(
                              id: 'a2',
                              studentId: 's1',
                              dateKey: '2026-12-02',
                              rawStatus: 'late',
                            ),
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const BrandKitColorAndShapes(),
                      ],
                    );
                  },
                ),
                bottomNavigationBar: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: LucianMorphActionButton(
                      label: 'Lưu điểm danh',
                      icon: Icons.check_circle_outline_rounded,
                      onPressed: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'Không tràn bố cục chính ở $viewport @ 200%');
          final morphSize = tester.getSize(find.byType(LucianMorphActionButton));
          expect(morphSize.height, greaterThanOrEqualTo(AppSizes.minTouch));
          expect(morphSize.height, lessThan(viewport.height * 0.4), reason: 'Nút đáy không tự giãn chiếm màn hình');

          unawaitedCall(
            () => showAppUpdateDialog(
              hostCtx,
              currentVersion: '0.1.0',
              release: AppReleaseInfo(
                tagName: 'v0.2.0',
                version: '0.2.0',
                releaseNotes: List<String>.filled(
                  12,
                  '- Cải thiện co giãn 200% font, màn hình hẹp 320dp và luồng tự kiểm tra cập nhật.',
                ).join('\n'),
                htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0',
              ),
              onRemindLater: () {},
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'AppUpdateDialog không tràn ở $viewport @ 200%');
          Navigator.of(hostCtx).pop();
          await tester.pumpAndSettle();
        }
      },
    );
  });
}

void unawaitedCall(Future<Object?> Function() fn) {
  fn();
}
