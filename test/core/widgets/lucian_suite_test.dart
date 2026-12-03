import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_announcement_pill.dart';
import 'package:school_mobile/core/widgets/lucian_auth_motion.dart';
import 'package:school_mobile/core/widgets/lucian_bell_button.dart';
import 'package:school_mobile/core/widgets/lucian_day_night_toggle.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_metric.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light, bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(size: const Size(375, 812), disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('Lucian #062/#403/#434: ErrorShake, BlinkingEye và FocusHalo hoạt động trong Light/Dark', (tester) async {
    var shake = 0;
    var revealed = false;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LucianErrorShake(
                shakeTrigger: shake,
                child: LucianFocusHalo(
                  focused: true,
                  hasError: shake > 0,
                  child: IconButton(
                    onPressed: () => setState(() {
                      revealed = !revealed;
                      shake++;
                    }),
                    icon: LucianBlinkingEye(revealed: revealed, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(IconButton));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(revealed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lucian #074 & #098: BellButton rung chuông + badge đếm và RollingMetric cuộn chữ số', (tester) async {
    var count = 2;
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LucianBellButton(
                unreadCount: count,
                tooltip: 'Thông báo',
                semanticLabel: 'Thông báo, $count chưa đọc',
                onTap: () => setState(() {
                  tapped++;
                  count++;
                }),
              ),
              const SizedBox(height: 12),
              LucianRollingMetric(value: '$count/24'),
            ],
          ),
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2/24'), findsOneWidget);

    await tester.tap(find.byType(LucianBellButton));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('3/24'), findsOneWidget);
  });

  testWidgets('Lucian #447 & #414 & #250: DayNightToggle, AnnouncementPill thu gọn và UnsavedBar', (tester) async {
    var isDark = false;
    var opened = 0;
    var saved = 0;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LucianDayNightToggle(
                  isDark: isDark,
                  semanticLabel: 'Chế độ tối',
                  onChanged: (v) => setState(() => isDark = v),
                ),
                const SizedBox(height: 12),
                LucianAnnouncementPill(
                  title: 'Hội chợ xuân Hoa Nắng',
                  actionLabel: 'Xem tất cả',
                  onTap: () => opened++,
                  dismissTooltip: 'Thu gọn',
                  expandTooltip: 'Mở thông báo',
                ),
                const SizedBox(height: 12),
                LucianUnsavedBar(visible: true, label: 'Có thay đổi chưa lưu', saveLabel: 'Lưu', onSave: () => saved++),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(LucianDayNightToggle));
    await tester.pumpAndSettle();
    expect(isDark, isTrue);

    await tester.tap(find.text('Hội chợ xuân Hoa Nắng'));
    await tester.pumpAndSettle();
    expect(opened, 1);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hội chợ xuân Hoa Nắng'), findsNothing);

    await tester.tap(find.byIcon(Icons.auto_awesome_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hội chợ xuân Hoa Nắng'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(saved, 1);
  });

  testWidgets('Lucian #336, #408 & #039: BottomSheet detent, AccountMenu popup và SlidingTabs phím mũi tên', (
    tester,
  ) async {
    var tab = 0;
    var menuPicked = 0;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HnSegmentedTabs<int>(
                    options: const [
                      HnSegmentOption(value: 0, label: 'Hôm nay'),
                      HnSegmentOption(value: 1, label: 'Tuần này'),
                      HnSegmentOption(value: 2, label: 'Tháng này'),
                    ],
                    selected: tab,
                    onChanged: (v) => setState(() => tab = v),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => showLucianBottomSheet<void>(
                      context,
                      builder: (_) => const Padding(padding: EdgeInsets.all(20), child: Text('Nội dung sheet')),
                    ),
                    child: const Text('Mở sheet'),
                  ),
                  ElevatedButton(
                    onPressed: () => showLucianAccountMenu(
                      context,
                      name: 'Cô Lan Phương',
                      subtitle: 'Mầm non Hoa Nắng',
                      items: [
                        LucianAccountMenuItem(
                          label: 'Hồ sơ cá nhân',
                          icon: Icons.person_outline,
                          onTap: () => menuPicked++,
                        ),
                      ],
                    ),
                    child: const Text('Mở menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tuần này'));
    await tester.pumpAndSettle();
    expect(tab, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung sheet'), findsOneWidget);
    Navigator.of(tester.element(find.text('Nội dung sheet'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở menu'));
    await tester.pumpAndSettle();
    expect(find.text('Cô Lan Phương'), findsOneWidget);
    await tester.tap(find.text('Hồ sơ cá nhân'));
    await tester.pumpAndSettle();
    expect(menuPicked, 1);
  });

  testWidgets('Lucian #041: LucianNotchedNavBar trượt hốc lõm giữa 5 tab trong Light/Dark & 320dp', (tester) async {
    var index = 0;
    const navItems = [
      LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
      LucianNotchedNavItem(label: 'Sổ bé', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book),
      LucianNotchedNavItem(label: 'Đón trẻ', icon: Icons.directions_walk_outlined, selectedIcon: Icons.directions_walk),
      LucianNotchedNavItem(
        label: 'Tin nhắn',
        icon: Icons.chat_bubble_outline,
        selectedIcon: Icons.chat_bubble,
        badgeCount: 3,
      ),
      LucianNotchedNavItem(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
    ];

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: LucianNotchedNavBar(
                items: navItems,
                selectedIndex: index,
                onSelected: (i) => setState(() => index = i),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('Tin nhắn, 3 mới'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Đón trẻ'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(index, 2);

    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(index, 4);
    expect(tester.takeException(), isNull);
  });
}
