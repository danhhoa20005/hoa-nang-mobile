import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/async_content.dart';
import 'package:school_mobile/core/widgets/lucian_celebration_burst.dart';
import 'package:school_mobile/core/widgets/lucian_copy_button.dart';
import 'package:school_mobile/core/widgets/lucian_otp_input.dart';
import 'package:school_mobile/core/widgets/lucian_push_transition.dart';
import 'package:school_mobile/core/widgets/lucian_send_button.dart';
import 'package:school_mobile/core/widgets/lucian_stretchy_switch.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool reducedMotion = false,
  Size size = const Size(360, 780),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: reducedMotion),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.teacher, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('Lucian #005, #008, #013, #019, #026, #093 hoạt động mượt ở Light & Dark 320dp và reduced motion', (
    tester,
  ) async {
    var sent = 0;
    var copied = 0;
    var switched = false;
    var chipSelected = false;
    var completedOtp = '';
    var burstActive = false;
    final otpController = TextEditingController();
    addTearDown(otpController.dispose);

    Widget buildContent(StateSetter setState) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            LucianSendButton(
              tooltip: 'Gửi tin',
              enabled: true,
              sending: false,
              onPressed: () => setState(() => sent++),
            ),
            const SizedBox(width: 8),
            LucianCopyButton(
              text: 'NV-2026-01',
              tooltip: 'Chép mã',
              resetDelay: const Duration(milliseconds: 200),
              onCopied: () => setState(() => copied++),
            ),
            const SizedBox(width: 8),
            LucianStretchySwitch(
              value: switched,
              semanticLabel: 'Rung phản hồi',
              onChanged: (next) => setState(() => switched = next),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const LucianMessagePop(isMine: true, child: Text('Bong bóng tin nhắn mới')),
        const SizedBox(height: 12),
        AppFilterChip(
          label: 'Chưa đọc',
          count: 3,
          selected: chipSelected,
          onSelected: (v) => setState(() => chipSelected = v),
        ),
        const SizedBox(height: 12),
        LucianOtpInput(controller: otpController, label: 'Mã OTP 6 số', onCompleted: (code) => completedOtp = code),
        const SizedBox(height: 12),
        LucianCelebrationBurst(
          active: burstActive,
          celebrationRing: true,
          child: FilledButton(onPressed: () => setState(() => burstActive = true), child: const Text('Hoàn tất')),
        ),
      ],
    );

    await tester.pumpWidget(_host(StatefulBuilder(builder: (_, setState) => buildContent(setState))));
    await tester.pumpAndSettle();

    // #005 Paper plane send button: đạt vùng chạm 48dp và chạy xong sạch.
    expect(tester.getSize(find.byType(LucianSendButton)).width, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(LucianSendButton));
    await tester.pumpAndSettle();
    expect(sent, 1);

    // #008 Copy button turns into a check: chép mã & tự khôi phục sạch.
    expect(tester.getSize(find.byType(LucianCopyButton)).width, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(LucianCopyButton));
    await tester.pump(const Duration(milliseconds: 50));
    expect(copied, 1);
    await tester.pumpAndSettle(const Duration(milliseconds: 250));

    // #013 Stretchy switch: chạm bật và hoàn tất co giãn sạch.
    await tester.tap(find.byType(LucianStretchySwitch));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(switched, isTrue);

    // #019 AppFilterChip: giữ nguyên FilterChip(showCheckmark: true) và nhận chọn.
    expect(tester.widget<FilterChip>(find.byType(FilterChip)).showCheckmark, isTrue);
    await tester.tap(find.byType(AppFilterChip));
    await tester.pumpAndSettle();
    expect(chipSelected, isTrue);

    // #026 6-digit OTP input: nhập 6 số kích hoạt sóng và onCompleted.
    await tester.enterText(find.byType(TextField), '482915');
    await tester.pumpAndSettle();
    expect(completedOtp, '482915');
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    // #093 Celebration burst: kích hoạt 1 nhịp hữu hạn, không treo pumpAndSettle.
    await tester.tap(find.text('Hoàn tất'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Kiểm tra Dark Mode 320dp + reduced motion không lỗi tràn khung.
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(
        StatefulBuilder(builder: (_, setState) => buildContent(setState)),
        brightness: Brightness.dark,
        reducedMotion: true,
        size: const Size(320, 760),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lucian #079 bloom AsyncContent, #440 Empty, #090 Error và #324 PushTransition chạy mượt hữu hạn', (
    tester,
  ) async {
    var status = LoadStatus.empty;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            height: 400,
            child: Column(
              children: [
                TextButton(onPressed: () => setState(() => status = LoadStatus.failure), child: const Text('Lỗi')),
                TextButton(
                  onPressed: () => setState(() => status = LoadStatus.success),
                  child: const Text('Thành công'),
                ),
                Expanded(
                  child: AsyncContent(
                    status: status,
                    failure: const NetworkFailure(),
                    emptyTitle: 'Chưa có dữ liệu',
                    onRetry: () {},
                    builder: (_) => const Center(child: Text('Nội dung đã tải')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppEmptyState), findsOneWidget);

    await tester.tap(find.text('Lỗi'));
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorState), findsOneWidget);

    await tester.tap(find.text('Thành công'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung đã tải'), findsOneWidget);

    // #324 Push navigation stack transition đăng ký đúng cho Android trong AppTheme.
    final theme = AppTheme.build(RoleTheme.parent, Brightness.light);
    expect(theme.pageTransitionsTheme.builders[TargetPlatform.android], isA<LucianPushPageTransitionsBuilder>());
  });
}
