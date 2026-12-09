import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/navigation/role_nav_registry.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_readable_text.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Future<void> _loadNunito() async {
  final loader = FontLoader('Nunito');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void _expectTextInside(WidgetTester tester, String label, Rect bounds) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  final transform = paragraph.getTransformTo(null);
  expect(transform.storage[0], closeTo(1.0, 1e-3), reason: '$label must retain its OS-scaled glyph width');
  expect(transform.storage[5], closeTo(1.0, 1e-3), reason: '$label must retain its OS-scaled glyph height');
  // Trailing whitespace at a soft line break has a selection box but no painted
  // glyph. Check every visible word span rather than treating that blank as ink.
  final boxes = [
    for (final word in RegExp(r'\S+').allMatches(label))
      ...paragraph.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end)),
  ];
  expect(boxes, isNotEmpty);
  for (final box in boxes) {
    final painted = MatrixUtils.transformRect(transform, box.toRect());
    expect(painted.left, greaterThanOrEqualTo(bounds.left - 0.5), reason: '$label left paint bound');
    expect(painted.right, lessThanOrEqualTo(bounds.right + 0.5), reason: '$label right paint bound');
    expect(painted.top, greaterThanOrEqualTo(bounds.top - 0.5), reason: '$label top paint bound');
    expect(painted.bottom, lessThanOrEqualTo(bounds.bottom + 0.5), reason: '$label bottom paint bound');
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadNunito();
  });

  testWidgets('KXD-UX-01: long tokens reflow within bounds without reducing OS-requested text size', (tester) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const label = 'Notifications';
    const boundary = ValueKey<String>('readable.boundary');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                key: boundary,
                width: 59.2,
                child: AppReadableText(label, style: TextStyle(fontSize: 12), singleLineOnly: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _expectTextInside(tester, label, tester.getRect(find.byKey(boundary)));
    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    expect(paragraph.textScaler.scale(12), 24);
    expect(paragraph.text.toPlainText(), label);
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('vi'), Locale('en')]) {
    for (final brightness in Brightness.values) {
      testWidgets('kitchen segments retain full labels and tap actions, $locale, $brightness, 320dp at OS200%', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final handle = tester.ensureSemantics();
        try {
          var selected = 0;
          final changes = <int>[];
          late List<String> labels;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, brightness),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: StatefulBuilder(
                builder: (context, setState) {
                  final l10n = AppLocalizations.of(context);
                  labels = [l10n.kitchTabSafetySamples, l10n.kitchTabFefoStock, l10n.kitchTabRequestsEquip];
                  return Scaffold(
                    body: Padding(
                      padding: const EdgeInsets.all(16),
                      child: HnSegmentedTabs<int>(
                        options: [
                          HnSegmentOption(value: 0, label: labels[0], icon: Icons.verified_user_outlined),
                          HnSegmentOption(value: 1, label: labels[1], icon: Icons.inventory_2_outlined),
                          HnSegmentOption(value: 2, label: labels[2], icon: Icons.build_circle_outlined),
                        ],
                        selected: selected,
                        onChanged: (value) {
                          changes.add(value);
                          setState(() => selected = value);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();

          for (final index in [1, 2, 0]) {
            final label = labels[index];
            final target = find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.label == label);
            final bounds = tester.getRect(target);
            expect(bounds.width, greaterThanOrEqualTo(48));
            expect(bounds.height, greaterThanOrEqualTo(48));
            expect(bounds.left, greaterThanOrEqualTo(0));
            expect(bounds.right, lessThanOrEqualTo(320));
            expect(bounds.bottom, lessThanOrEqualTo(720));
            _expectTextInside(tester, label, bounds);
            final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
            expect(paragraph.textScaler.scale(12), 24);
            expect(tester.getSemantics(target).getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
            await tester.tap(find.text(label));
            await tester.pumpAndSettle();
            expect(selected, index);
            expect(tester.getSemantics(target).getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
          }
          expect(changes, [1, 2, 0]);
          expect(tester.takeException(), isNull);
        } finally {
          handle.dispose();
        }
      });
    }

    for (final count in const [3, 4, 5]) {
      testWidgets('KXD-UX-01: $count actual role tabs, ${locale.languageCode}, 320dp at OS200%', (tester) async {
        tester.view.physicalSize = const Size(320, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final handle = tester.ensureSemantics();
        try {
          final selected = <int>[];
          final all = RoleNavRegistry.destinationsFor(UserRole.teacher);
          final tabs = switch (count) {
            3 => [all[0], all[3], all[4]],
            4 => [all[0], all[1], all[3], all[4]],
            _ => all,
          };
          var current = 0;
          late List<String> labels;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: StatefulBuilder(
                builder: (context, setState) {
                  final l10n = AppLocalizations.of(context);
                  labels = tabs.map((tab) => tab.labelBuilder(l10n)).toList(growable: false);
                  return Scaffold(
                    bottomNavigationBar: LucianNotchedNavBar(
                      items: [
                        for (var i = 0; i < tabs.length; i++)
                          LucianNotchedNavItem(
                            label: labels[i],
                            icon: tabs[i].icon,
                            selectedIcon: tabs[i].selectedIcon,
                          ),
                      ],
                      selectedIndex: current,
                      onSelected: (index) {
                        selected.add(index);
                        setState(() => current = index);
                      },
                    ),
                  );
                },
              ),
            ),
          );
          await tester.pumpAndSettle();

          for (var i = 0; i < labels.length; i++) {
            final label = labels[i];
            final semanticFinder = find.semantics.byLabel(label);
            expect(semanticFinder.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
            final slot = tester.getRect(find.bySemanticsLabel(label));
            expect(slot.width, greaterThanOrEqualTo(48));
            expect(slot.height, greaterThanOrEqualTo(48));
            expect(slot.left, greaterThanOrEqualTo(0));
            expect(slot.right, lessThanOrEqualTo(320));
            _expectTextInside(tester, label, slot);
            final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
            expect(paragraph.textScaler.scale(12), 24);
            tester.semantics.performAction(semanticFinder, SemanticsAction.tap);
            await tester.pumpAndSettle();
            expect(selected, List<int>.generate(i + 1, (index) => index));
            _expectTextInside(tester, label, tester.getRect(find.bySemanticsLabel(label)));
          }
          expect(tester.takeException(), isNull);
        } finally {
          handle.dispose();
        }
      });
    }
  }
}
