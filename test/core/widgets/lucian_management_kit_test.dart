import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/hn_card_grid.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/hn_quick_tile_grid.dart';
import 'package:school_mobile/core/widgets/lucian_accordion.dart';
import 'package:school_mobile/core/widgets/lucian_approval_card.dart';
import 'package:school_mobile/core/widgets/lucian_checklist_card.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/core/widgets/lucian_morph_bar_chart.dart';
import 'package:school_mobile/core/widgets/lucian_period_control.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_banner.dart';
import 'package:school_mobile/core/widgets/lucian_segmented_meter.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
  Size size = const Size(390, 844),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.teacher, brightness),
      home: Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('Bộ bố cục quản lý Hoa Nắng + 10 thành phần Lucian UX/UI render sạch ở Light & Dark 320dp/200%', (
    tester,
  ) async {
    var toggled = 0;
    var approved = false;
    var confirmed = false;

    Widget buildShowcase() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HnManagementTopBar(title: 'Hoa Nắng'),
        const HnPageHeading(eyebrow: 'THỨ NĂM, 03 THÁNG 12', title: 'Chào cô Mai!', subtitle: 'Tổng quan công việc'),
        HnContextSelectorCard(
          leading: const Icon(Icons.groups_rounded),
          title: 'Lớp Mầm Xanh A',
          subtitle: '24 trẻ · Cô Mai',
          onTap: () {},
        ),
        const SizedBox(height: 12),
        const HnStatusHeroCard(eyebrow: 'SĨ SỐ HÔM NAY', headline: '22/24 trẻ đã đến', subtitle: '2 trẻ chưa có mặt'),
        const SizedBox(height: 12),
        const HnStatStrip(
          items: [
            HnStatItem(label: 'Sĩ số', value: '24'),
            HnStatItem(label: 'Có mặt', value: '22'),
            HnStatItem(label: 'Vắng', value: '2'),
          ],
        ),
        const SizedBox(height: 12),
        HnQuickTileGrid(
          items: [
            HnQuickTileItem(label: 'Điểm danh', icon: Icons.fact_check_outlined, onTap: () {}),
            HnQuickTileItem(label: 'Sổ bé', icon: Icons.menu_book_outlined, onTap: () {}),
            HnQuickTileItem(label: 'Suất ăn', icon: Icons.restaurant_outlined, onTap: () {}),
          ],
        ),
        const SizedBox(height: 12),
        LucianChecklistCard(
          title: 'Việc cần làm hôm nay',
          subtitle: 'Còn 1 việc',
          items: [
            LucianChecklistItem(id: '1', title: 'Điểm danh sáng', completed: true, tag: 'Xong', onTap: () => toggled++),
            LucianChecklistItem(
              id: '2',
              title: 'Ghi sổ chăm sóc',
              completed: false,
              tag: '6 bé',
              onTap: () => toggled++,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const LucianSegmentedMeter(
          title: 'Tiến độ hôm nay',
          summaryText: '18/24 bé',
          segments: [
            LucianMeterSegment(label: 'Đã ghi', value: 18, valueText: '18', color: Colors.green),
            LucianMeterSegment(label: 'Chưa ghi', value: 6, valueText: '6', color: Colors.grey, isRemainder: true),
          ],
        ),
        const SizedBox(height: 12),
        const LucianInlineAlert(
          title: 'Lưu ý dị ứng',
          message: '2 bé cần lưu ý thực đơn hôm nay',
          details: 'Bé An: đậu phộng · Bé Bình: hải sản',
          dismissible: true,
        ),
        const SizedBox(height: 12),
        const LucianRollingBanner(
          messages: [
            LucianBannerMessage(title: 'Hội chợ xuân', subtitle: 'Thứ Sáu 08:00'),
            LucianBannerMessage(title: 'Lịch nghỉ lễ', subtitle: 'Cập nhật mới'),
          ],
        ),
        const SizedBox(height: 12),
        const LucianAccordion(
          items: [
            LucianAccordionItem(title: 'Khoản học phí', body: Text('1.800.000 ₫')),
            LucianAccordionItem(title: 'Tiền ăn bán trú', body: Text('450.000 ₫')),
          ],
        ),
        const SizedBox(height: 12),
        const LucianPeriodControl(
          series: [
            LucianPeriodSeries(
              key: 'w',
              label: 'Tuần',
              caption: 'Thực thu tuần',
              valueText: '12,6 tr',
              deltaText: '+6.8%',
              points: [0.3, 0.5, 0.45, 0.7, 0.85],
            ),
            LucianPeriodSeries(
              key: 'm',
              label: 'Tháng',
              caption: 'Thực thu tháng',
              valueText: '54,2 tr',
              deltaText: '+12.4%',
              points: [0.4, 0.6, 0.72, 0.8, 0.92],
            ),
          ],
        ),
        const SizedBox(height: 12),
        const LucianMorphBarChart(
          title: 'Tỷ lệ thu theo lớp',
          summaryValueText: '92%',
          bars: [
            LucianBarDatum(shortLabel: 'M1', fullLabel: 'Mầm 1', value: 95, formattedValue: '95%'),
            LucianBarDatum(shortLabel: 'C1', fullLabel: 'Chồi 1', value: 88, formattedValue: '88%'),
            LucianBarDatum(shortLabel: 'L1', fullLabel: 'Lá 1', value: 93, formattedValue: '93%'),
          ],
        ),
        const SizedBox(height: 12),
        LucianApprovalCard(
          title: 'Đề xuất mua văn phòng phẩm',
          subtitle: 'Kế toán · 03/12',
          highlightText: '2.450.000 ₫',
          onApprove: () => approved = true,
          onReject: () {},
        ),
        const SizedBox(height: 12),
        LucianMorphActionButton(label: 'Lưu điểm danh', onPressed: () {}),
        const SizedBox(height: 12),
        LucianSlideConfirm(
          label: 'Trượt để xác nhận khóa kỳ',
          confirmedLabel: 'Đã xác nhận',
          onConfirmed: () => confirmed = true,
        ),
      ],
    );

    await tester.pumpWidget(_host(buildShowcase()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Ghi sổ chăm sóc'), 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ghi sổ chăm sóc'));
    await tester.pumpAndSettle();
    expect(toggled, 1);

    await tester.scrollUntilVisible(find.text('Chi tiết'), 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chi tiết'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bé An: đậu phộng'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Tháng'), 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tháng'));
    await tester.pumpAndSettle();
    expect(find.text('Thực thu tháng'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Phê duyệt'), 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phê duyệt'));
    await tester.pumpAndSettle();
    expect(approved, isTrue);

    // Kéo hết thanh trượt xác nhận (#462)
    final thumbFinder = find.byIcon(Icons.double_arrow_rounded);
    await tester.scrollUntilVisible(thumbFinder, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final sliderWidth = tester.getSize(find.byType(LucianSlideConfirm)).width;
    await tester.drag(thumbFinder, Offset(sliderWidth, 0));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);

    // Kiểm tra Dark Mode + 320dp + 200% phóng chữ không tràn khung.
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(buildShowcase(), brightness: Brightness.dark, textScale: 2.0, size: const Size(320, 800)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('HnCardGrid ép đồng đều chiều cao cùng hàng, mở rộng thẻ lẻ Bento và HnCardActionBar đạt chuẩn 48dp', (
    tester,
  ) async {
    var tappedAction = 0;
    const card1Key = Key('grid-card-1');
    const card2Key = Key('grid-card-2');
    const orphanKey = Key('grid-card-orphan');

    await tester.pumpWidget(
      _host(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HnCardGrid(
              columns: 2,
              expandLastOrphan: true,
              children: [
                AppCard(key: card1Key, child: Text('Ngắn')),
                AppCard(
                  key: card2Key,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dòng 1'),
                      SizedBox(height: 12),
                      Text('Dòng 2'),
                      SizedBox(height: 12),
                      Text('Dòng 3'),
                    ],
                  ),
                ),
                AppCard(key: orphanKey, child: Text('Thẻ lẻ toàn bề ngang')),
              ],
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Thẻ tin lớp học'),
                  HnCardActionBar(
                    actions: [
                      HnCardActionItem(
                        label: 'Xác nhận',
                        icon: Icons.check_circle_outline,
                        onTap: () => tappedAction++,
                      ),
                      HnCardActionItem(label: 'Nhắn cô', icon: Icons.chat_bubble_outline, onTap: () => tappedAction++),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rect1 = tester.getRect(find.byKey(card1Key));
    final rect2 = tester.getRect(find.byKey(card2Key));
    final rectOrphan = tester.getRect(find.byKey(orphanKey));
    // Hai thẻ cùng hàng phải có chiều cao bằng nhau tuyệt đối.
    expect(rect1.height, closeTo(rect2.height, 0.5));
    // Thẻ lẻ ở hàng thứ hai phải mở rộng rộng hơn thẻ nửa hàng (full-width Bento).
    expect(rectOrphan.width, greaterThan(rect1.width * 1.5));

    // Thanh hành động chân thẻ đạt chiều cao chạm tối thiểu 48dp và nhận tap chính xác.
    expect(tester.getSize(find.byType(HnCardActionBar)).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    expect(tappedAction, 1);
  });

  testWidgets('HnTopBarIconButton đạt chuẩn vùng chạm 48×48dp WCAG và kích hoạt onTap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      _host(
        HnManagementTopBar(
          title: 'Hoa Nắng',
          actions: [HnTopBarIconButton(icon: Icons.tune_rounded, tooltip: 'Bộ lọc nhanh', onTap: () => tapped++)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.byType(HnTopBarIconButton);
    final size = tester.getSize(buttonFinder);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });
}
