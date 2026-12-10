import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_status_cards.dart';
import 'package:school_mobile/core/widgets/lucian_morph_bar_chart.dart';
import 'package:school_mobile/core/widgets/lucian_popup_toast.dart';
import 'package:school_mobile/core/widgets/lucian_toast_card.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_shared_widgets.dart';
import 'package:school_mobile/features/health/presentation/widgets/growth_chart_card.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_kpi_widgets.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _host(
  Widget child, {
  Locale locale = const Locale('vi'),
  Size size = const Size(320, 740),
  double textScale = 1.0,
  bool accessibleNavigation = false,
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
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    builder: (context, inner) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(
          size: size,
          textScaler: TextScaler.linear(textScale),
          accessibleNavigation: accessibleNavigation,
          disableAnimations: true,
        ),
        child: inner!,
      );
    },
    home: Scaffold(
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  tearDown(clearLucianPopupToasts);

  testWidgets('AT-21 (KX-08): Tiền tệ & KPI ở 320dp + 200% text scale không dùng FittedBox co chữ và không tràn', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const kpiShowcase = Column(
      key: ValueKey('kx08-kpi-showcase'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Phải thu tháng', value: '1.480.000.000 ₫'),
            HnStatItem(label: 'Thực thu lũy kế', value: '985.500.000 ₫'),
            HnStatItem(label: 'Nợ quá hạn', value: '125.500.000 ₫'),
          ],
        ),
        SizedBox(height: 12),
        PrincipalKpiGrid(
          items: [
            PrincipalKpiData(
              label: 'Tổng phải thu',
              value: '1.480.000.000 ₫',
              subtitle: '142 hóa đơn',
              icon: Icons.receipt_long_rounded,
            ),
            PrincipalKpiData(
              label: 'Bảng lương tháng',
              value: '462.800.000 ₫',
              subtitle: '38 phiếu lương',
              icon: Icons.badge_rounded,
              tone: StatusTone.warning,
            ),
          ],
        ),
        SizedBox(height: 12),
        FinanceKpiGrid(
          items: [
            FinanceKpiItem(label: 'Quỹ tiền mặt', value: '320.750.000 ₫', icon: Icons.savings_outlined),
            FinanceKpiItem(label: 'Đã chi vận hành', value: '184.200.000 ₫', icon: Icons.payments_outlined),
          ],
        ),
      ],
    );

    await tester.pumpWidget(_host(kpiShowcase, size: const Size(320, 740), textScale: 2.0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final showcaseFinder = find.byKey(const ValueKey('kx08-kpi-showcase'));
    expect(find.descendant(of: showcaseFinder, matching: find.byType(FittedBox)), findsNothing);
    expect(find.text('1.480.000.000 ₫'), findsNWidgets(2));
  });

  testWidgets('AT-22 (KX-08): Biểu đồ 7 mục trên màn 320dp tự chuyển thanh ngang >= 48dp và dịch TB / AVG', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sevenBars = [
      for (var i = 1; i <= 7; i++)
        LucianBarDatum(
          shortLabel: 'L$i',
          fullLabel: 'Lớp Mầm $i',
          value: 80.0 + i * 2,
          formattedValue: '${80 + i * 2}%',
        ),
    ];

    await tester.pumpWidget(
      _host(
        LucianMorphBarChart(title: 'Chuyên cần 7 lớp', summaryValueText: '88%', bars: sevenBars),
        locale: const Locale('vi'),
        size: const Size(320, 740),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lucian-morph-horizontal-list')), findsOneWidget);
    expect(find.text('TB'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      final sz = tester.getSize(find.byKey(ValueKey('lucian-hbar-$i')));
      expect(sz.height, greaterThanOrEqualTo(48.0));
      expect(sz.width, greaterThanOrEqualTo(48.0));
    }

    await tester.tap(find.byKey(const ValueKey('lucian-hbar-6')));
    await tester.pumpAndSettle();
    expect(find.text('Lớp Mầm 7'), findsWidgets);

    // Chuyển sang locale EN -> nhãn trung bình tự dịch thành AVG.
    await tester.pumpWidget(
      _host(
        LucianMorphBarChart(title: 'Attendance across 7 classes', summaryValueText: '88%', bars: sevenBars),
        locale: const Locale('en'),
        size: const Size(320, 740),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('AVG'), findsOneWidget);
  });

  testWidgets(
    'AT-23 & AT-24 (KX-08): Toast có hành động / lỗi không tự đóng khi đang có focus hoặc accessibleNavigation',
    (tester) async {
      var undone = false;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showLucianPopupToast(
                ctx,
                message: 'Đã bàn giao bé Minh Anh',
                actionLabel: 'Hoàn tác',
                onAction: () => undone = true,
              ),
              child: const Text('Mở toast hoàn tác'),
            ),
          ),
          accessibleNavigation: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở toast hoàn tác'));
      await tester.pump();

      expect(find.byType(LucianToastCard), findsOneWidget);

      // Qua 12 giây (> 4.5 giây mặc định), toast có hành động dưới accessibleNavigation vẫn tồn tại để bấm Hoàn tác.
      await tester.pump(const Duration(seconds: 12));
      expect(find.byType(LucianToastCard), findsOneWidget);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pump();
      expect(undone, isTrue);

      clearLucianPopupToasts();
      await tester.pump();

      // Khi accessibleNavigation = false nhưng nút bên trong toast đang giữ keyboard/accessibility focus, cũng không tự mất.
      var focusActionCalled = false;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showLucianPopupToast(
                ctx,
                message: 'Đã xóa bản nháp',
                actionLabel: 'Khôi phục',
                onAction: () => focusActionCalled = true,
              ),
              child: const Text('Mở toast focus'),
            ),
          ),
          accessibleNavigation: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở toast focus'));
      await tester.pump();

      final restoreButton = find.widgetWithText(TextButton, 'Khôi phục');
      final btnElement = tester.element(restoreButton);
      FocusScope.of(btnElement).requestFocus(Focus.of(btnElement));
      await tester.pump();

      await tester.pump(const Duration(seconds: 10));
      expect(find.byType(LucianToastCard), findsOneWidget);
      await tester.tap(restoreButton);
      await tester.pump();
      expect(focusActionCalled, isTrue);
    },
  );

  testWidgets(
    'AT-25 (KX-08): GrowthChartCard phóng chữ theo TextScaler 200%, trục X tỷ lệ ngày thật & có bảng số liệu',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 740);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final irregularRecords = [
        GrowthRecord(month: '2026-01', heightCm: 92.0, weightKg: 13.5, date: DateTime.utc(2026, 1, 1)),
        GrowthRecord(month: '2026-02', heightCm: 92.8, weightKg: 13.8, date: DateTime.utc(2026, 2, 1)),
        GrowthRecord(month: '2026-11', heightCm: 98.4, weightKg: 15.2, date: DateTime.utc(2026, 11, 1)),
      ];

      await tester.pumpWidget(
        _host(GrowthChartCard(records: irregularRecords), size: const Size(320, 740), textScale: 2.0),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final customPaint = tester.widget<CustomPaint>(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is GrowthChartPainter),
      );
      final painter = customPaint.painter! as GrowthChartPainter;
      expect(painter.effectiveFontSize, 24.0);
      expect(GrowthChartPainter.usesProportionalTimeAxis(painter.points), isTrue);

      final offsets = painter.computeOffsets(const Size(260, 224));
      final firstGap = offsets[1].dx - offsets[0].dx; // ~31 ngày
      final totalGap = offsets[2].dx - offsets[0].dx; // ~304 ngày
      expect(firstGap / totalGap, lessThan(0.18)); // Không còn chia đều 0.50 sai lệch tốc độ tăng trưởng
      expect(find.byKey(const ValueKey('growth-chart-scalable-table')), findsOneWidget);
      expect(find.textContaining('98.4 cm'), findsOneWidget);

      // Khi thiếu ngày/tháng cụ thể, hiển thị ghi chú rõ trục ngang sắp theo thứ tự lần đo.
      const undatedRecords = [
        GrowthRecord(month: '', date: null, heightCm: 91.0),
        GrowthRecord(month: '', date: null, heightCm: 93.0),
      ];
      await tester.pumpWidget(_host(const GrowthChartCard(records: undatedRecords), size: const Size(320, 740)));
      await tester.pumpAndSettle();
      expect(find.textContaining('thứ tự lần đo'), findsOneWidget);
    },
  );

  testWidgets(
    'AT-26 & AT-27 (KX-08): TeacherTodayBentoGrid phân biệt rõ có mặt (21/24) vs đã điểm danh (22/24) VI/EN',
    (tester) async {
      const state = TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Lớp Mầm 1',
            totalStudents: 24,
            present: 20,
            late: 1,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        pickup: SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(
            totalStudents: 24,
            presentCount: 21,
            departedCount: 4,
            waitingCount: 17,
            unmarkedCount: 2,
            absentCount: 1,
          ),
        ),
      );

      await tester.pumpWidget(
        _host(
          TeacherTodayBentoGrid(state: state, onRetryOverview: () {}),
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('21/24'), findsOneWidget);
      expect(find.text('bé có mặt'), findsOneWidget);
      expect(find.text('22/24 đã điểm danh'), findsOneWidget);
      expect(find.text('22/24 bé'), findsNothing);

      await tester.pumpWidget(
        _host(
          TeacherTodayBentoGrid(state: state, onRetryOverview: () {}),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('21/24'), findsOneWidget);
      expect(find.text('present'), findsOneWidget);
      expect(find.text('22/24 recorded'), findsWidgets);
      expect(find.text('22/24 students'), findsNothing);
    },
  );
}
