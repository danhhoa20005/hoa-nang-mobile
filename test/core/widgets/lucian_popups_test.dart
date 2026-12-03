// Lucian UX/UI Prompt #435 & #436 · MIT License (c) 2026 Seokwoooo
// https://lucianlabs.dev/uxui-prompt/#435 · https://lucianlabs.dev/uxui-prompt/#436

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _app({
  required Widget child,
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
  double textScale = 1.0,
  Size size = const Size(375, 812),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: disableAnimations, textScaler: TextScaler.linear(textScale)),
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
  tearDown(clearLucianPopupToasts);

  testWidgets('Lucian #436: showAppConfirmDialog destructive chạy hoạt ảnh thùng rác, trả true và hỗ trợ hủy', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () async {
              result = await showAppConfirmDialog(
                ctx,
                title: 'Xóa tin nhắn?',
                message: 'Tin nhắn sẽ bị gỡ khỏi cuộc trò chuyện và không thể hoàn tác.',
                confirmLabel: 'Xóa',
                destructive: true,
              );
            },
            child: const Text('Mở popup'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở popup'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Xóa tin nhắn?'), findsOneWidget);

    // Bấm Hủy trả false ngay.
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    // Mở lại và bấm Xóa → chạy hoạt ảnh nắp thùng rác 1250ms rồi đóng, trả true.
    await tester.tap(find.text('Mở popup'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Lucian #436: showAppInfoDialog & showAppReasonDialog hoạt động sạch ở 320dp + Dark + 200% font + Reduced Motion',
    (tester) async {
      String? reason;
      await tester.pumpWidget(
        _app(
          brightness: Brightness.dark,
          disableAnimations: true,
          textScale: 2.0,
          size: const Size(320, 640),
          child: Builder(
            builder: (ctx) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () => showAppInfoDialog(ctx, title: 'Quên mật khẩu?', message: 'Liên hệ nhà trường.'),
                  child: const Text('Thông tin'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    reason = await showAppReasonDialog(ctx, title: 'Hủy lịch đón', label: 'Lý do hủy');
                  },
                  child: const Text('Lý do'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Thông tin'));
      await tester.pumpAndSettle();
      expect(find.text('Quên mật khẩu?'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lý do'));
      await tester.pumpAndSettle();
      final confirmBtn = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
      expect(tester.widget<FilledButton>(confirmBtn).onPressed, isNull);

      await tester.enterText(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Đổi lịch',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(confirmBtn).onPressed, isNotNull);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();
      expect(reason, 'Đổi lịch');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Lucian #435: showLucianPopupToast xếp chồng tối đa 3 thẻ, hỗ trợ Hoàn tác, vuốt ngang & nút đóng', (
    tester,
  ) async {
    var undone = 0;
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () => showLucianPopupToast(
                  ctx,
                  message: 'Đã lưu thay đổi',
                  actionLabel: 'Hoàn tác',
                  undoneMessage: 'Đã hoàn tác',
                  onAction: () => undone++,
                ),
                child: const Text('Toast'),
              ),
              ElevatedButton(
                onPressed: () {
                  for (var i = 1; i <= 4; i++) {
                    showLucianPopupToast(ctx, message: 'Thông báo #$i', tone: LucianToastTone.info);
                  }
                },
                child: const Text('Stack 4'),
              ),
            ],
          ),
        ),
      ),
    );

    // Mở toast có Hoàn tác → bấm Hoàn tác chuyển nhãn sang "Đã hoàn tác".
    await tester.tap(find.text('Toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Đã lưu thay đổi'), findsOneWidget);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(undone, 1);
    expect(find.text('Đã hoàn tác'), findsOneWidget);

    // Bấm nút đóng × để đóng ngay.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Đã hoàn tác'), findsNothing);

    // Bắn 4 toast liên tiếp → giới hạn deck tối đa 3 thẻ (thẻ #1 bị đẩy ra).
    await tester.tap(find.text('Stack 4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Thông báo #1'), findsNothing);
    expect(find.text('Thông báo #4'), findsOneWidget);

    // Vuốt ngang thẻ trên cùng để đóng.
    await tester.drag(find.text('Thông báo #4'), const Offset(240, 0));
    await tester.pumpAndSettle();
    expect(find.text('Thông báo #4'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lucian #435: Reduced Motion ẩn thanh đếm ngược và hoạt động mượt ở Dark Mode 375px', (tester) async {
    await tester.pumpWidget(
      _app(
        brightness: Brightness.dark,
        disableAnimations: true,
        child: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showLucianPopupToast(ctx, message: 'Cảnh báo kết nối', tone: LucianToastTone.warning),
            child: const Text('Mở'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở'));
    await tester.pump();
    expect(find.text('Cảnh báo kết nối'), findsOneWidget);
    // Reduced Motion ẩn thanh đếm ngược FractionallySizedBox.
    expect(find.byType(FractionallySizedBox), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
