import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

import 'golden_test_helpers.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  try {
    final iconBytes = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(iconBytes))).load();
  } on Object {
    // Fallback an toàn nếu SDK test bundle không chứa MaterialIcons.
  }
}

const _parentTabs = [
  LucianNotchedNavItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Trang chủ'),
  LucianNotchedNavItem(icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, label: 'Sổ bé'),
  LucianNotchedNavItem(icon: Icons.directions_walk_outlined, selectedIcon: Icons.directions_walk, label: 'Đón trẻ'),
  LucianNotchedNavItem(
    icon: Icons.chat_bubble_outline,
    selectedIcon: Icons.chat_bubble,
    label: 'Tin nhắn',
    badgeCount: 2,
  ),
  LucianNotchedNavItem(icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded, label: 'Menu'),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  testWidgets('Golden: LucianNotchedNavBar 3 vị trí Trái - Giữa - Phải (Light & Dark)', tags: const ['golden'], (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 720 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: AppPalette.background,
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Light mode: Trái (0), Giữa (2), Phải (4)
              LucianNotchedNavBar(items: _parentTabs, selectedIndex: 0, onSelected: (_) {}),
              const SizedBox(height: 8),
              LucianNotchedNavBar(items: _parentTabs, selectedIndex: 2, onSelected: (_) {}),
              const SizedBox(height: 8),
              LucianNotchedNavBar(items: _parentTabs, selectedIndex: 4, onSelected: (_) {}),
              const SizedBox(height: 20),
              // Dark mode showcase: Trái (0), Giữa (2), Phải (4)
              Theme(
                data: AppTheme.build(RoleTheme.parent, Brightness.dark),
                child: Container(
                  color: AppPalette.darkBackground,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      LucianNotchedNavBar(items: _parentTabs, selectedIndex: 0, onSelected: (_) {}),
                      const SizedBox(height: 8),
                      LucianNotchedNavBar(items: _parentTabs, selectedIndex: 2, onSelected: (_) {}),
                      const SizedBox(height: 8),
                      LucianNotchedNavBar(items: _parentTabs, selectedIndex: 4, onSelected: (_) {}),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(goldenAssetPath('notched_bar_positions.png')));
  });
}
