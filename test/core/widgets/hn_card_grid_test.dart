import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/hn_card_grid.dart';

Widget _wrap(Widget child, {double width = 390, double textScale = 1.0, Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: width - 32, child: child),
          ),
        ),
      ),
    );

void main() {
  group('HnCardGrid', () {
    testWidgets('căn bằng phẳng tuyệt đối chiều cao các thẻ cùng hàng dù nội dung dài ngắn khác nhau', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const HnCardGrid(
            columns: 2,
            children: [
              AppCard(key: ValueKey('short'), child: Text('Ngắn')),
              AppCard(
                key: ValueKey('tall'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Tiêu đề dài'), SizedBox(height: 8), Text('Dòng phụ 1'), Text('Dòng phụ 2')],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final shortSize = tester.getSize(find.byKey(const ValueKey('short')));
      final tallSize = tester.getSize(find.byKey(const ValueKey('tall')));
      expect(shortSize.height, closeTo(tallSize.height, 0.01));
      expect(shortSize.width, closeTo(tallSize.width, 0.5));
    });

    testWidgets('mở rộng thẻ lẻ hàng cuối trọn bề ngang (Bento 2+1) khi expandLastOrphan = true', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const HnCardGrid(
            columns: 2,
            expandLastOrphan: true,
            children: [
              AppCard(key: ValueKey('c1'), child: Text('Thẻ 1')),
              AppCard(key: ValueKey('c2'), child: Text('Thẻ 2')),
              AppCard(key: ValueKey('c3'), child: Text('Thẻ lẻ hàng 2')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final c1 = tester.getSize(find.byKey(const ValueKey('c1')));
      final c3 = tester.getSize(find.byKey(const ValueKey('c3')));
      expect(c3.width, greaterThan(c1.width * 1.8));
    });

    testWidgets('tự thu gọn 1 cột ở màn hẹp 320dp + cỡ chữ 200% không tràn viền', (tester) async {
      await tester.pumpWidget(
        _wrap(
          width: 320,
          textScale: 2.0,
          const HnCardGrid(
            columns: 2,
            compactColumns: 1,
            compactWidth: 310,
            compactTextScale: 1.55,
            children: [
              AppCard(key: ValueKey('a'), child: Text('Thẻ thứ nhất')),
              AppCard(key: ValueKey('b'), child: Text('Thẻ thứ hai')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final posA = tester.getTopLeft(find.byKey(const ValueKey('a')));
      final posB = tester.getTopLeft(find.byKey(const ValueKey('b')));
      expect(posB.dy, greaterThan(posA.dy));
      expect(tester.takeException(), isNull);
    });
  });

  group('HnCardActionBar', () {
    testWidgets('hiển thị đầy đủ hành động với vùng chạm >= 48dp và nhận tap chính xác', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        _wrap(
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Nội dung bài đăng'),
                HnCardActionBar(
                  actions: [
                    HnCardActionItem(label: 'Xem chi tiết', icon: Icons.visibility_outlined, onTap: () => tapped++),
                    HnCardActionItem(label: 'Xác nhận', icon: Icons.check_circle_outline, onTap: () {}),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final btn = find.text('Xem chi tiết');
      expect(btn, findsOneWidget);
      final inkSize = tester.getSize(find.ancestor(of: btn, matching: find.byType(InkWell)).first);
      expect(inkSize.height, greaterThanOrEqualTo(48));

      await tester.tap(btn);
      await tester.pumpAndSettle();
      expect(tapped, 1);
    });
  });
}
