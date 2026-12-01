import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _app(
  Widget home, {
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  bool reduceMotion = false,
}) {
  return MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(body: home),
    ),
  );
}

void main() {
  testWidgets('UX-05 & UX-06: ParentTodayRibbonSection không hiện dấu kiểm xanh khi chưa có bản ghi điểm danh', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: ParentTodayRibbonSection(
            attendance: const HomeSectionState<TodayAttendance>(status: LoadStatus.success),
            care: const HomeSectionState<TodayCareSummary>(status: LoadStatus.success),
            showAttendance: true,
            showCare: true,
            onSeeDetail: () {},
            onAttendanceTap: () {},
            onCareTap: () {},
            onRetryAttendance: () {},
            onRetryCare: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Khi attData == null: PHẢI dùng đồng hồ trung tính, TUYỆT ĐỐI không dùng dấu kiểm xanh.
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    expect(find.byIcon(Icons.schedule_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'UX-07 & §11: AppNoticeBanner, AppFilterEmptyState, AppConflictState, AppUnknownWriteState, AppSuccessState',
    (tester) async {
      var clearCount = 0;
      var reloadCount = 0;
      var reconcileCount = 0;
      var successCount = 0;
      var chipSelected = true;

      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: Column(
              children: [
                AppFilterChip(
                  label: 'Chưa kiểm tra',
                  selected: chipSelected,
                  onSelected: (v) => chipSelected = v,
                  count: 3,
                ),
                const AppNoticeBanner(
                  tone: StatusTone.danger,
                  title: 'Cảnh báo dị ứng',
                  message: 'Bé dị ứng đậu phộng — cần kiểm tra suất ăn.',
                ),
                AppFilterEmptyState(
                  title: 'Không tìm thấy theo bộ lọc',
                  message: 'Thử xóa bộ lọc để xem toàn bộ danh sách.',
                  clearLabel: 'Xóa bộ lọc',
                  onClearFilter: () => clearCount++,
                ),
                AppConflictState(
                  title: 'Dữ liệu vừa thay đổi',
                  message: 'Bản ghi vừa được cập nhật từ thiết bị khác.',
                  reloadLabel: 'Tải lại',
                  onReload: () => reloadCount++,
                ),
                AppUnknownWriteState(
                  title: 'Chưa rõ kết quả lưu',
                  message: 'Vui lòng đối soát trước khi gửi lại.',
                  reconcileLabel: 'Kiểm tra kết quả',
                  onReconcile: () => reconcileCount++,
                ),
                AppSuccessState(
                  title: 'Đã lưu điểm danh lớp Mầm 1',
                  detail: '20/20 học sinh đã được cập nhật.',
                  timestamp: '08:15 · 01/12/2026',
                  actionLabel: 'Quay lại',
                  onAction: () => successCount++,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // AppFilterChip phải bật showCheckmark=true (UX-07).
      expect(tester.widget<FilterChip>(find.byType(FilterChip)).showCheckmark, isTrue);

      await tester.ensureVisible(find.text('Xóa bộ lọc'));
      await tester.tap(find.text('Xóa bộ lọc'));
      await tester.ensureVisible(find.text('Tải lại'));
      await tester.tap(find.text('Tải lại'));
      await tester.ensureVisible(find.text('Kiểm tra kết quả'));
      await tester.tap(find.text('Kiểm tra kết quả'));
      await tester.ensureVisible(find.text('Quay lại'));
      await tester.tap(find.text('Quay lại'));

      expect(clearCount, 1);
      expect(reloadCount, 1);
      expect(reconcileCount, 1);
      expect(successCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI-T02, UI-T03, UI-T04 & UI-T06: Responsive 320x568 / 844x390 landscape / 768x1024 + Dark + 200% + Tap Targets',
    (tester) async {
      final handle = tester.ensureSemantics();
      const cases = [
        (Size(320, 568), Brightness.light, 2.0),
        (Size(844, 390), Brightness.dark, 1.3),
        (Size(768, 1024), Brightness.light, 1.5),
      ];

      for (final (size, brightness, scale) in cases) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppNoticeBanner(
                    tone: StatusTone.warning,
                    title: 'Lưu ý',
                    message: 'Chưa tải đủ dữ liệu lớp Mầm 1.',
                    actionLabel: 'Thử lại',
                    onAction: () {},
                  ),
                  const SizedBox(height: 12),
                  AppFilterEmptyState(title: 'Không có kết quả', clearLabel: 'Xóa lọc', onClearFilter: () {}),
                ],
              ),
            ),
            brightness: brightness,
            textScale: scale,
            reduceMotion: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: 'Overflow tại $size $brightness scale=$scale');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      handle.dispose();
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );
}
