import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/core/platform/native_privacy_shield.dart';
import 'package:school_mobile/core/widgets/privacy_mask_widgets.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/settings/presentation/widgets/account_profile_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NativePrivacyShield (HN-R11)', () {
    const channel = MethodChannel(NativePrivacyShield.channelName);
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    });

    test('T-R11-01: gửi setProtected(true/false) qua platform channel và chống gọi lặp trùng trạng thái', () async {
      final shield = NativePrivacyShield(channel: channel);
      await shield.setProtected(true);
      await shield.setProtected(true);
      await shield.setProtected(false);

      expect(calls.length, 2);
      expect(calls[0].method, 'setProtected');
      expect(calls[0].arguments, {'protected': true});
      expect(calls[1].arguments, {'protected': false});
    });

    test('T-R11-01: chịu lỗi MissingPluginException an toàn và cho thử lại sau PlatformException', () async {
      var failOnce = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        if (failOnce) {
          failOnce = false;
          throw PlatformException(code: 'ERR');
        }
        calls.add(call);
        return null;
      });
      final shield = NativePrivacyShield(channel: channel);
      await shield.setProtected(true);
      expect(calls, isEmpty);
      await shield.setProtected(true);
      expect(calls.length, 1);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      final noPlugin = NativePrivacyShield(channel: channel);
      await expectLater(noPlugin.setProtected(true), completes);
    });

    test('shouldObscureAppForLifecycle không che ở inactive lúc đăng nhập, chỉ che khi hidden/paused', () {
      expect(shouldObscureAppForLifecycle(AppLifecycleState.resumed), isFalse);
      expect(shouldObscureAppForLifecycle(AppLifecycleState.inactive), isFalse);
      expect(shouldObscureAppForLifecycle(AppLifecycleState.detached), isFalse);
      expect(shouldObscureAppForLifecycle(AppLifecycleState.hidden), isTrue);
      expect(shouldObscureAppForLifecycle(AppLifecycleState.paused), isTrue);
    });
  });

  group('PrivacyRevealButton & Semantics (T-R11-02)', () {
    testWidgets('tự động che lại sau khi ứng dụng rời foreground hoặc hết timeout', (tester) async {
      var revealed = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => PrivacyRevealButton(
                revealed: revealed,
                onToggle: () => setState(() => revealed = !revealed),
                onAutoHide: () => setState(() => revealed = false),
                autoHideAfter: const Duration(seconds: 5),
                showLabel: 'Hiện',
                hideLabel: 'Ẩn',
                compact: true,
              ),
            ),
          ),
        ),
      );

      // Rời foreground (inactive) → tự che ngay lập tức.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(revealed, isFalse);

      // Quay lại foreground, mở xem lại và kiểm tra tự che sau 5 giây.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(revealed, isTrue);

      await tester.pump(const Duration(seconds: 5));
      expect(revealed, isFalse);
    });

    testWidgets('T-R11-02: Semantics tree không chứa SĐT/email plaintext khi đang ở trạng thái che', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        const session = AuthSession(
          user: AuthUser(
            id: 'u1',
            username: 'parent1',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Phụ huynh Mẫu',
            phone: '0901234987',
            email: 'phuhuynh@hoanang.edu.vn',
          ),
          tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Hoa Nắng A', status: 'active'),
        );

        await tester.pumpWidget(
          const MaterialApp(
            locale: Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: AccountProfileCard(session: session)),
          ),
        );
        await tester.pumpAndSettle();

        // Plaintext tuyệt đối không xuất hiện trong widget hoặc semantics label khi đang che.
        expect(find.textContaining('0901234987'), findsNothing);
        expect(find.textContaining('phuhuynh@hoanang.edu.vn'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('0901234987')), findsNothing);
        expect(find.bySemanticsLabel(RegExp('phuhuynh@hoanang.edu.vn')), findsNothing);
        expect(find.textContaining('090****987'), findsOneWidget);
        expect(find.textContaining('ph***@hoanang.edu.vn'), findsOneWidget);

        // Mở xem → hiện plaintext; rời foreground (resumed → inactive → hidden → paused) → tự che lại ngay.
        await tester.tap(find.byTooltip('Hiện thông tin nhạy cảm'));
        await tester.pump();
        expect(find.textContaining('0901234987'), findsOneWidget);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        expect(find.textContaining('0901234987'), findsNothing);
        expect(find.textContaining('090****987'), findsOneWidget);

        // Đưa lifecycle về resumed đúng trình tự máy trạng thái của Flutter để không ảnh hưởng test sau.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
      } finally {
        semantics.dispose();
      }
    });
  });
}
