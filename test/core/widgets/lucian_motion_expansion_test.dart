import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/async_content.dart';
import 'package:school_mobile/core/widgets/hn_motion.dart';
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

  testWidgets(
    'AsyncContent (#079/#439) gộp initial+loading, khóa chạm skeleton thoát, triệt stagger chồng và không overshoot',
    (tester) async {
      var status = LoadStatus.initial;
      late StateSetter updateStatus;
      var suppressedStagger = false;

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) {
              updateStatus = setState;
              return SizedBox(
                height: 420,
                child: AsyncContent(
                  status: status,
                  failure: const NetworkFailure(),
                  emptyTitle: 'Trống',
                  onRetry: () {},
                  builder: (ctx) {
                    suppressedStagger = AsyncContentTransitionScope.shouldSuppressStagger(ctx);
                    return const HnStaggerReveal(index: 2, child: Text('Danh sách đã sẵn sàng'));
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // 1) initial -> loading phải giữ nguyên đúng 1 AppSkeleton element, tuyệt đối không crossfade 2 skeleton.
      expect(find.byType(AppSkeleton), findsOneWidget);
      final initialSkeletonEl = tester.element(find.byType(AppSkeleton));

      updateStatus(() => status = LoadStatus.loading);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(identical(tester.element(find.byType(AppSkeleton)), initialSkeletonEl), isTrue);

      // 2) loading -> success: ở giữa pha chuyển cảnh, skeleton cũ bị IgnorePointer, opacity luôn <= 1.0,
      //    và HnStaggerReveal bên trong tự bỏ qua stagger chồng.
      updateStatus(() => status = LoadStatus.success);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(suppressedStagger, isTrue);
      expect(find.text('Danh sách đã sẵn sàng'), findsOneWidget);
      // HnStaggerReveal bên trong AsyncContent phải tự bỏ qua stagger (không bọc thêm Transform/FadeTransition).
      expect(find.descendant(of: find.byType(HnStaggerReveal), matching: find.byType(Transform)), findsNothing);
      final outgoingSkeletonIgnore = find.ancestor(of: find.byType(AppSkeleton), matching: find.byType(IgnorePointer));
      expect(outgoingSkeletonIgnore, findsWidgets);
      for (final fade in tester.widgetList<FadeTransition>(
        find.descendant(of: find.byType(AsyncContent), matching: find.byType(FadeTransition)),
      )) {
        expect(fade.opacity.value, inInclusiveRange(0.0, 1.0));
      }

      // 3) Sau khi ổn định: không còn AppSkeleton hay FadeTransition/SlideTransition thừa nào trong AsyncContent.
      await tester.pumpAndSettle();
      expect(find.byType(AppSkeleton), findsNothing);
      expect(find.descendant(of: find.byType(AsyncContent), matching: find.byType(FadeTransition)), findsNothing);
      expect(find.descendant(of: find.byType(AsyncContent), matching: find.byType(SlideTransition)), findsNothing);

      // 4) success -> refreshing giữ nguyên cùng element nội dung (không nhấp nháy reset).
      final contentEl = tester.element(find.text('Danh sách đã sẵn sàng'));
      updateStatus(() => status = LoadStatus.refreshing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(identical(tester.element(find.text('Danh sách đã sẵn sàng')), contentEl), isTrue);

      // 5) Chuyển sang empty (#440) và failure (#090) không xếp chồng thêm SlideTransition từ AsyncContent.
      updateStatus(() => status = LoadStatus.empty);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.descendant(of: find.byType(AsyncContent), matching: find.byType(SlideTransition)), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(AppEmptyState), findsOneWidget);

      updateStatus(() => status = LoadStatus.failure);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.descendant(of: find.byType(AsyncContent), matching: find.byType(SlideTransition)), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LucianSectionSwitcher (#439), AppSkeleton Reduced Motion (320dp Dark) & #324 PushTransition hoạt động sạch',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var showData = false;
      late StateSetter updateSection;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 720), disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StatefulBuilder(
                      builder: (_, setState) {
                        updateSection = setState;
                        return LucianSectionSwitcher(
                          child: showData
                              ? const Text('Dữ liệu thẻ', key: ValueKey('content'))
                              : const AppSkeleton(key: ValueKey('loading'), lines: 2, showAvatar: false, itemCount: 1),
                        );
                      },
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Trang chi tiết')))),
                      child: const Text('Mở trang'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      // Khi bật Reduced Motion, AppSkeleton dừng nhịp quét nên pumpAndSettle kết thúc ngay không treo.
      await tester.pumpAndSettle();
      expect(find.byType(AppSkeleton), findsOneWidget);

      updateSection(() => showData = true);
      await tester.pump();
      expect(find.text('Dữ liệu thẻ'), findsOneWidget);
      expect(find.byType(AppSkeleton), findsNothing);

      // #324 Push & Pop ở chế độ hoạt ảnh thật không rò rỉ CurvedAnimation hay ném ngoại lệ.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (ctx) => Scaffold(
                      body: TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Quay lại')),
                    ),
                  ),
                ),
                child: const Text('Đi tiếp'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Đi tiếp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();
      expect(find.text('Quay lại'), findsOneWidget);

      await tester.tap(find.text('Quay lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();
      expect(find.text('Đi tiếp'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
