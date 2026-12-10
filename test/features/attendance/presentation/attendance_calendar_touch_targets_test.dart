import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_calendar.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  for (final locale in const [Locale('vi'), Locale('en')]) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('KXD-UX-02: every date is reachable with 48dp targets, ${locale.languageCode}, 320dp/$scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final semantics = tester.ensureSemantics();
        try {
          final selected = <DateTime>[];
          String? selectedDateKey;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: StatefulBuilder(
                      builder: (context, setState) => AttendanceCalendar(
                        month: DateTime(2026, 12),
                        todayKey: '2026-12-10',
                        selectedDateKey: selectedDateKey,
                        byDateKey: const {
                          '2026-12-09': AttendanceRecord(
                            id: 'fixture-attendance-9',
                            studentId: 'fixture-student',
                            dateKey: '2026-12-09',
                            rawStatus: 'present',
                          ),
                        },
                        onDayTap: (day) {
                          selected.add(day);
                          setState(() => selectedDateKey = SchoolTime.dateKey(day));
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Recorded, empty school day and future date must all retain equivalent actions.
          for (final dayNumber in const [9, 10, 31]) {
            final day = DateTime(2026, 12, dayNumber);
            final chooser = find.byKey(const ValueKey<String>('attendance.chooseDay'));
            if (chooser.evaluate().isNotEmpty) {
              expect(tester.getSize(chooser).shortestSide, greaterThanOrEqualTo(48));
              await tester.tap(chooser);
              await tester.pumpAndSettle();
            }
            final label = RegExp('^${RegExp.escape(Formatters.date(day))}:');
            final target = find.bySemanticsLabel(label);
            final dateList = find.byKey(const ValueKey<String>('attendance.dayList'));
            if (dateList.evaluate().isNotEmpty) {
              await tester.scrollUntilVisible(
                target,
                200,
                scrollable: find.descendant(of: dateList, matching: find.byType(Scrollable)),
              );
            }
            await tester.ensureVisible(target);
            final size = tester.getSize(target);
            expect(size.width, greaterThanOrEqualTo(48), reason: 'Date $dayNumber target width');
            expect(size.height, greaterThanOrEqualTo(48), reason: 'Date $dayNumber target height');
            final node = find.semantics.byLabel(label);
            expect(node.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
            tester.semantics.performAction(node, SemanticsAction.tap);
            await tester.pumpAndSettle();
            expect(selected.last, day);
            expect(selected.length, const [9, 10, 31].indexOf(dayNumber) + 1);
            expect(tester.takeException(), isNull);
          }
        } finally {
          semantics.dispose();
        }
      });
    }
  }
}
