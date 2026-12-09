import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_readable_text.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_card_grid.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/account_preferences_card.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_catalog.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

final class _NonlinearTestTextScaler extends TextScaler {
  const _NonlinearTestTextScaler();

  @override
  double get textScaleFactor => 2.0;

  @override
  double scale(double fontSize) {
    // Mô phỏng đường cong phi tuyến Android 14+ / iOS: chữ nhỏ phóng 2.0x, chữ tiêu đề lớn phóng 1.45x.
    if (fontSize <= 14.0) return fontSize * 2.0;
    if (fontSize >= 28.0) return fontSize * 1.45;
    final t = (fontSize - 14.0) / 14.0;
    return fontSize * (2.0 - 0.55 * t);
  }

  @override
  bool operator ==(Object other) => other is _NonlinearTestTextScaler;

  @override
  int get hashCode => (runtimeType).hashCode;
}

class _MockPrefs extends Mock implements PreferencesStorage {}

Widget _harness({
  required Widget child,
  Locale locale = const Locale('vi'),
  AppTextScale textScale = AppTextScale.medium,
  double width = 360,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    builder: (context, appChild) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(size: Size(width, 800), textScaler: TextScaler.linear(textScale.factor)),
        child: appChild!,
      );
    },
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

List<String> _renderedLines(WidgetTester tester, String fullText) {
  final renderParagraph = tester.renderObject<RenderParagraph>(find.text(fullText));
  final plain = renderParagraph.text.toPlainText();
  if (plain.isEmpty) return const [];
  final lines = <String>[];
  final buffer = StringBuffer();
  double? currentY;
  for (var i = 0; i < plain.length; i++) {
    final ch = plain[i];
    if (ch == '\n') {
      lines.add(buffer.toString().trimRight());
      buffer.clear();
      currentY = null;
      continue;
    }
    final boxes = renderParagraph.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1));
    final y = boxes.isNotEmpty ? boxes.first.top : (currentY ?? 0.0);
    if (currentY != null && (y - currentY).abs() > 2.0) {
      lines.add(buffer.toString().trimRight());
      buffer.clear();
      currentY = y;
    } else {
      currentY ??= y;
    }
    buffer.write(ch);
  }
  if (buffer.isNotEmpty) {
    lines.add(buffer.toString().trimRight());
  }
  return lines;
}

void main() {
  group('Không dùng dấu ba chấm cắt chữ trong toàn bộ lib/', () {
    test('0 xuất hiện TextOverflow.ellipsis trong lib/ (trừ lib/l10n/)', () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue);
      final offenders = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (entity.path.contains('${Platform.pathSeparator}l10n${Platform.pathSeparator}')) continue;
        final content = entity.readAsStringSync();
        if (content.contains('TextOverflow.ellipsis')) {
          offenders.add(entity.path);
        }
      }
      expect(offenders, isEmpty, reason: 'Không được dùng TextOverflow.ellipsis ở: $offenders');
    });
  });

  group('AppReadableText: giữ cỡ chữ đã chọn, xuống dòng và giữ đầy đủ nội dung', () {
    testWidgets('văn bản ngắn giữ nguyên 1 dòng ở cỡ chuẩn', (tester) async {
      const label = 'Điểm danh';
      await tester.pumpWidget(
        _harness(width: 240, child: const AppReadableText(label, style: TextStyle(fontSize: 14))),
      );
      expect(find.text(label), findsOneWidget);
      expect(_renderedLines(tester, label), [label]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('văn bản hơi tràn xuống dòng thay vì co chữ dưới cỡ đã chọn', (tester) async {
      const label = 'Đơn xin nghỉ phép';
      final probe = TextPainter(
        text: const TextSpan(text: label, style: TextStyle(fontSize: 14)),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      final slightlyTightWidth = probe.width * 0.90;
      probe.dispose();

      await tester.pumpWidget(
        _harness(
          width: slightlyTightWidth,
          child: const AppReadableText(label, style: TextStyle(fontSize: 14), preferSingleLine: true),
        ),
      );

      expect(_renderedLines(tester, label).length, greaterThanOrEqualTo(2));
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.getTransformTo(null).storage[0], closeTo(1.0, 1e-3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('văn bản nhiều từ dài xuống dòng chỉ tại dấu cách, không gãy giữa từ', (tester) async {
      const sentence = 'Theo dõi thực đơn dinh dưỡng của bé hằng ngày';
      await tester.pumpWidget(
        _harness(width: 145, child: const AppReadableText(sentence, style: TextStyle(fontSize: 14))),
      );

      final lines = _renderedLines(tester, sentence);
      expect(lines.length, greaterThanOrEqualTo(2));
      // Nối các dòng bằng đúng 1 dấu cách phải khớp nguyên câu gốc -> chứng minh chỉ cắt tại dấu cách.
      expect(lines.map((l) => l.trim()).join(' '), sentence);
      expect(tester.takeException(), isNull);
    });

    testWidgets('từ đơn dài hơn khung xuống dòng, giữ đủ ký tự và cỡ chữ', (tester) async {
      const singleWord = 'Notifications';
      await tester.pumpWidget(
        _harness(width: 54, child: const AppReadableText(singleWord, style: TextStyle(fontSize: 14))),
      );

      final lines = _renderedLines(tester, singleWord);
      expect(lines.length, greaterThanOrEqualTo(2));
      expect(lines.join(), singleWord);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(singleWord));
      expect(paragraph.getTransformTo(null).storage[0], closeTo(1.0, 1e-3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('cụm chứa từ dài xuống dòng trong khung nhưng không mất nội dung', (tester) async {
      const mixed = 'Xem Notifications ngay';
      await tester.pumpWidget(_harness(width: 68, child: const AppReadableText(mixed, style: TextStyle(fontSize: 14))));

      final lines = _renderedLines(tester, mixed);
      expect(lines.length, greaterThanOrEqualTo(2));
      expect(lines.join().replaceAll(' ', ''), mixed.replaceAll(' ', ''));
      final paragraph = tester.renderObject<RenderParagraph>(find.text(mixed));
      expect(paragraph.text.toPlainText(), mixed);
      expect(paragraph.getTransformTo(null).storage[0], closeTo(1.0, 1e-3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tương thích hoàn toàn bên trong IntrinsicHeight / HnCardGrid', (tester) async {
      await tester.pumpWidget(
        _harness(
          width: 320,
          textScale: AppTextScale.large,
          child: const HnCardGrid(
            columns: 2,
            children: [
              Card(
                child: Padding(padding: EdgeInsets.all(10), child: AppReadableText('Thực đơn & Dị ứng lớp Mầm Non')),
              ),
              Card(
                child: Padding(padding: EdgeInsets.all(10), child: AppReadableText('Đón trả trẻ')),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Thực đơn & Dị ứng lớp Mầm Non'), findsOneWidget);
      expect(find.text('Đón trả trẻ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Cỡ chữ Nhỏ / Trung bình / To (AppTextScale + SettingsBloc + UI)', () {
    test('AppTextScale ánh xạ chuẩn lưu trữ và hệ số phóng đại', () {
      expect(AppTextScale.fromStorage('small'), AppTextScale.small);
      expect(AppTextScale.fromStorage('medium'), AppTextScale.medium);
      expect(AppTextScale.fromStorage('large'), AppTextScale.large);
      expect(AppTextScale.fromStorage(null), AppTextScale.medium);
      expect(AppTextScale.fromStorage('invalid'), AppTextScale.medium);
      expect(AppTextScale.small.factor, lessThan(AppTextScale.medium.factor));
      expect(AppTextScale.medium.factor, 1.0);
      expect(AppTextScale.large.factor, greaterThan(AppTextScale.medium.factor));
    });

    testWidgets('AccountPreferencesCard hiển thị đủ Nhỏ / Trung bình / To và đổi mượt không tràn 320dp', (
      tester,
    ) async {
      final prefs = _MockPrefs();
      when(() => prefs.themeMode).thenReturn('light');
      when(() => prefs.localeCode).thenReturn('vi');
      when(() => prefs.textScale).thenReturn('medium');
      when(() => prefs.hapticsEnabled).thenReturn(true);
      when(() => prefs.setTextScale(any())).thenAnswer((_) async {});

      final bloc = SettingsBloc(prefs);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        BlocProvider<SettingsBloc>.value(
          value: bloc,
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, settings) => _harness(
              width: 320,
              textScale: settings.textScale,
              child: SingleChildScrollView(child: AccountPreferencesCard(settings: settings)),
            ),
          ),
        ),
      );

      expect(find.text('Cỡ chữ'), findsOneWidget);
      expect(find.text('Nhỏ'), findsOneWidget);
      expect(find.text('Trung bình'), findsWidgets);
      expect(find.text('To'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('To'));
      await tester.pumpAndSettle();
      expect(bloc.state.textScale, AppTextScale.large);
      verify(() => prefs.setTextScale('large')).called(1);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Nhỏ'));
      await tester.pumpAndSettle();
      expect(bloc.state.textScale, AppTextScale.small);
      verify(() => prefs.setTextScale('small')).called(1);
      expect(tester.takeException(), isNull);
    });

    for (final scale in AppTextScale.values) {
      testWidgets('core chrome (NavBar, Tabs, Button, Chip) không tràn ở 320dp với ${scale.storageCode}', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(
            width: 320,
            textScale: scale,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HnSegmentedTabs<AppTextScale>(
                    selected: scale,
                    onChanged: (_) {},
                    options: const [
                      HnSegmentOption(value: AppTextScale.small, label: 'Nhỏ'),
                      HnSegmentOption(value: AppTextScale.medium, label: 'Trung bình'),
                      HnSegmentOption(value: AppTextScale.large, label: 'To'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppButton(label: 'Xác nhận điểm danh lớp', onPressed: () {}),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppStatusChip(label: 'Đang theo dõi sức khỏe', tone: StatusTone.info),
                      AppStatusChip(label: 'Đã duyệt', tone: StatusTone.success),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LucianNotchedNavBar(
                    selectedIndex: 0,
                    onSelected: (_) {},
                    items: const [
                      LucianNotchedNavItem(
                        label: 'Trang chủ',
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home_rounded,
                      ),
                      LucianNotchedNavItem(
                        label: 'Điểm danh',
                        icon: Icons.fact_check_outlined,
                        selectedIcon: Icons.fact_check_rounded,
                      ),
                      LucianNotchedNavItem(
                        label: 'Tin nhắn',
                        icon: Icons.chat_outlined,
                        selectedIcon: Icons.chat_rounded,
                        badgeCount: 3,
                      ),
                      LucianNotchedNavItem(
                        label: 'Thông báo',
                        icon: Icons.notifications_outlined,
                        selectedIcon: Icons.notifications_rounded,
                      ),
                      LucianNotchedNavItem(label: 'Menu', icon: Icons.menu_outlined, selectedIcon: Icons.menu_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'AppReadableText không bao giờ thu nhỏ chữ xuống dưới cỡ Nhỏ nhất (AppTextScale.small = 0.88) ở mọi chế độ',
      (tester) async {
        const longPhrase = 'Thông báo mới từ lớp Mầm Non Hoa Hướng Dương hôm nay';
        const baseStyle = TextStyle(fontSize: 14, height: 1.4);

        // Đo chiều cao 1 dòng chuẩn ở đúng cỡ chữ Nhỏ nhất (0.88).
        final refPainter = TextPainter(
          text: const TextSpan(text: 'Thông báo', style: baseStyle),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.linear(AppTextScale.small.factor),
        )..layout();
        final minSingleLineHeightAtSmall = refPainter.height;
        refPainter.dispose();

        for (final scale in AppTextScale.values) {
          await tester.pumpWidget(
            _harness(
              width: 150,
              textScale: scale,
              child: const SizedBox(
                width: 150,
                child: AppReadableText(
                  longPhrase,
                  style: baseStyle,
                  singleLineOnly: true,
                  minSingleLineScale: 0.50,
                  minWordFitScale: 0.40,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final lines = _renderedLines(tester, longPhrase);
          // Chuỗi dài trong khung 150px bắt buộc xuống dòng theo dấu cách thay vì ép 1 dòng siêu nhỏ < 0.88.
          expect(lines.length, greaterThanOrEqualTo(2));
          expect(lines.map((l) => l.trim()).join(' '), longPhrase);

          final renderedBoxSize = tester.getSize(find.byType(AppReadableText));
          final perLineVisualHeight = renderedBoxSize.height / lines.length;
          expect(perLineVisualHeight, greaterThanOrEqualTo(minSingleLineHeightAtSmall - 0.5));
        }

        expect(
          AppTextScale.clampToMinimum(const TextScaler.linear(0.60)).scale(14.0),
          closeTo(14.0 * AppTextScale.small.factor, 1e-4),
        );
      },
    );

    testWidgets('A11Y-01 & UX-04: bảo toàn đường cong TextScaler phi tuyến và tìm kiếm Menu không dấu tiếng Việt', (
      tester,
    ) async {
      const nonlinear = _NonlinearTestTextScaler();
      final clamped = AppTextScale.clampToMinimum(nonlinear, extraFactor: AppTextScale.large.factor);
      expect(clamped.scale(14.0), closeTo(28.0, 1e-4));
      expect(clamped.scale(28.0), closeTo(40.6, 1e-4));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(320, 640), textScaler: nonlinear),
            child: Scaffold(
              body: SizedBox(
                width: 280,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppReadableText('Sổ theo dõi chăm sóc & thực đơn tuần', style: TextStyle(fontSize: 14)),
                    AppReadableText('Trường Mầm Non Kindexa', style: TextStyle(fontSize: 28)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final shortcut = FacebookMenuShortcut(
        title: 'Điểm danh & Chuyên cần',
        subtitle: 'Theo dõi đến lớp và đơn xin nghỉ',
        group: 'Học tập & Đón trả',
        icon: Icons.fact_check_rounded,
        accentColor: Colors.green,
        keywords: 'đi học vắng mặt',
        onTap: () {},
      );
      expect(shortcut.matchesQuery('chuyen can'), isTrue);
      expect(shortcut.matchesQuery('diem danh'), isTrue);
      expect(shortcut.matchesQuery('don xin nghi'), isTrue);
      expect(shortcut.matchesQuery('vang mat'), isTrue);
      expect(shortcut.matchesQuery('khong ton tai'), isFalse);
    });
  });
}
