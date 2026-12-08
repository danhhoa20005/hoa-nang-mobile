import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/lucian_popup_toast.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/widgets/push_permission_banner.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/account_preferences_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockNotificationsRepo extends Mock implements NotificationsRepository {}

class _MockChatUnreadRepo extends Mock implements ChatRepository, ChatUnreadDetailsRepository {}

class _MockSystemNotificationService extends Mock implements SystemNotificationService {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _MockPushBloc extends MockBloc<PushNotificationEvent, PushNotificationState> implements PushNotificationBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(SystemNotificationChannel.chat);
  });

  setUp(() {
    AppLocale.setLanguageCode('vi');
  });

  group('MethodChannelSystemNotificationService', () {
    test('gọi đúng phương thức native và phát sự kiện chạm mở route từ thanh trạng thái', () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('test.hoanang/system_notifications');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'getPermissionStatus' => 'notDetermined',
          'requestPermission' => 'granted',
          'consumeInitialRoute' => '/parent/messages/65f000000000000000000001',
          _ => null,
        };
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
      );

      final service = MethodChannelSystemNotificationService(channel: channel);
      addTearDown(service.dispose);

      expect(await service.getPermissionStatus(), SystemNotificationPermission.notDetermined);
      expect(await service.requestPermission(), SystemNotificationPermission.granted);
      expect(await service.consumeInitialRoute(), '/parent/messages/65f000000000000000000001');

      await service.show(
        id: 101,
        channel: SystemNotificationChannel.chat,
        title: 'Tin nhắn mới từ Cô Lan',
        body: 'Trao đổi về bé Minh Anh (1 tin chưa đọc)',
        route: '/parent/messages/65f000000000000000000001',
        tag: 'chat:65f000000000000000000001',
      );
      await service.cancelByTag('chat:65f000000000000000000001');
      await service.cancelAll();

      expect(calls.map((c) => c.method), [
        'getPermissionStatus',
        'requestPermission',
        'consumeInitialRoute',
        'showNotification',
        'cancelByTag',
        'cancelAll',
      ]);

      final tappedFuture = service.onNotificationTapRoute.first;
      const codec = StandardMethodCodec();
      final encoded = codec.encodeMethodCall(
        const MethodCall('onNotificationTap', {'route': '/teacher/messages/65f000000000000000000099'}),
      );
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        channel.name,
        encoded,
        (_) {},
      );
      expect(await tappedFuture, '/teacher/messages/65f000000000000000000099');
    });
  });

  group('PushNotificationBloc', () {
    late _MockSystemNotificationService service;
    late SharedPreferencesStorage prefs;
    late StreamController<String> tapController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      service = _MockSystemNotificationService();
      tapController = StreamController<String>.broadcast();
      when(() => service.onNotificationTapRoute).thenAnswer((_) => tapController.stream);
      when(() => service.getPermissionStatus()).thenAnswer((_) async => SystemNotificationPermission.notDetermined);
      when(() => service.consumeInitialRoute()).thenAnswer((_) async => null);
      when(() => service.requestPermission()).thenAnswer((_) async => SystemNotificationPermission.granted);
      when(() => service.openNotificationSettings()).thenAnswer((_) async {});
      when(() => service.cancelAll()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await tapController.close();
    });

    blocTest<PushNotificationBloc, PushNotificationState>(
      'xin cấp quyền thành công sẽ bật thông báo đẩy, ẩn banner gợi ý và tăng grantedTick',
      build: () => PushNotificationBloc(notificationService: service, preferences: prefs),
      act: (bloc) async {
        bloc.add(const PushNotificationStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PushNotificationPermissionRequested());
      },
      expect: () => [
        isA<PushNotificationState>()
            .having((s) => s.permission, 'permission', SystemNotificationPermission.notDetermined)
            .having((s) => s.shouldShowPrePermissionBanner, 'banner', isTrue),
        isA<PushNotificationState>().having((s) => s.requesting, 'requesting', isTrue),
        isA<PushNotificationState>()
            .having((s) => s.permission, 'permission', SystemNotificationPermission.granted)
            .having((s) => s.isEffectivelyActive, 'active', isTrue)
            .having((s) => s.shouldShowPrePermissionBanner, 'banner', isFalse)
            .having((s) => s.grantedTick, 'grantedTick', 1),
      ],
    );

    blocTest<PushNotificationBloc, PushNotificationState>(
      'xóa phiên (đăng xuất/đổi tài khoản) gọi cancelAll() và chặn URL ngoài trong sự kiện chạm thông báo',
      build: () => PushNotificationBloc(notificationService: service, preferences: prefs),
      act: (bloc) async {
        tapController.add('https://evil.example.com/phish');
        tapController.add('//evil.example.com');
        tapController.add('/parent/messages/65f000000000000000000001');
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PushNotificationSessionCleared());
      },
      expect: () => [
        isA<PushNotificationState>().having(
          (s) => s.pendingRoute,
          'pendingRoute',
          '/parent/messages/65f000000000000000000001',
        ),
        isA<PushNotificationState>().having((s) => s.pendingRoute, 'cleared', isNull),
      ],
      verify: (_) {
        verify(() => service.cancelAll()).called(1);
      },
    );
  });

  group('UnreadBadgesBloc — Điều phối thông báo đẩy ngoài màn hình', () {
    late _MockNotificationsRepo notifRepo;
    late _MockChatUnreadRepo chatRepo;
    late _MockSystemNotificationService service;
    late SharedPreferencesStorage prefs;
    String? activeConvId;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      notifRepo = _MockNotificationsRepo();
      chatRepo = _MockChatUnreadRepo();
      service = _MockSystemNotificationService();
      activeConvId = null;
      when(() => service.activeConversationId).thenAnswer((_) => activeConvId);
      when(
        () => service.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      ).thenAnswer((_) async {});
      when(() => service.cancelByTag(any(), id: any(named: 'id'))).thenAnswer((_) async {});
    });

    test('chỉ bắn thông báo ngoài màn hình cho tin mới sau baseline, ẩn khi đang mở đúng đoạn chat và che OTP', () async {
      var pollStep = 0;
      when(() => chatRepo.getUnreadSnapshot(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
        pollStep++;
        if (pollStep == 1) {
          // Baseline lúc mới mở phiên: đã có 1 tin cũ trong c-old -> KHÔNG bắn thông báo.
          return Result.success(
            UnreadChatSnapshot(
              total: 1,
              conversations: [
                UnreadConversationSummary(
                  conversationId: 'c-old',
                  count: 1,
                  latestAt: DateTime.utc(2026, 12, 7, 1),
                  senderName: 'Cô Mai',
                  studentName: 'Bé An',
                ),
              ],
            ),
          );
        }
        if (pollStep == 2) {
          // Đợt 2: có tin mới trong c-new và c-active (đang mở trực tiếp trên màn hình).
          return Result.success(
            UnreadChatSnapshot(
              total: 3,
              conversations: [
                UnreadConversationSummary(
                  conversationId: 'c-new',
                  count: 2,
                  latestAt: DateTime.utc(2026, 12, 7, 2),
                  senderName: 'Cô Lan Phương',
                  studentName: 'Minh Anh',
                ),
                UnreadConversationSummary(
                  conversationId: 'c-active',
                  count: 1,
                  latestAt: DateTime.utc(2026, 12, 7, 2),
                  senderName: 'Cô Hồng',
                  studentName: 'Gia Bảo',
                ),
              ],
            ),
          );
        }
        return const Result.success(UnreadChatSnapshot(total: 0));
      });

      var notifStep = 0;
      when(
        () => notifRepo.getNotifications(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        notifStep++;
        if (notifStep == 1) {
          return const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false));
        }
        return Result.success(
          NotificationPage(
            unreadCount: 2,
            page: 1,
            hasMore: false,
            items: [
              // Thông báo của bé ngoại lai stu-stranger -> PHẢI BỊ CHẶN!
              AppNotification(
                id: 'n-stranger',
                title: 'OTP lạ',
                message: 'Mã xác nhận đón bé: 999888',
                type: 'pickup_otp',
                isRead: false,
                metadata: const {'studentId': 'stu-stranger', 'otpChallengeId': 'ch-1'},
                createdAt: DateTime.utc(2026, 12, 7, 2),
              ),
              // Thông báo OTP đúng bé stu-own -> ĐƯỢC BẮN nhưng PHẢI CHE MÃ OTP trên màn hình khóa!
              AppNotification(
                id: 'n-own-otp',
                title: 'Xác nhận đón bé Minh Anh',
                message: 'Mã xác nhận đón bé của bạn là: 482910',
                type: 'pickup_otp',
                link: '/pickups',
                isRead: false,
                metadata: const {'studentId': 'stu-own', 'otpChallengeId': 'ch-2'},
                createdAt: DateTime.utc(2026, 12, 7, 2, 1),
              ),
            ],
          ),
        );
      });

      final bloc = UnreadBadgesBloc(
        notificationsRepository: notifRepo,
        chatRepository: chatRepo,
        notificationService: service,
        preferences: prefs,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const UnreadSessionContextUpdated(role: UserRole.parent, allowedStudentIds: {'stu-own'}))
        ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Sau baseline lần 1: không bắn bất kỳ thông báo hệ thống nào.
      verifyNever(
        () => service.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      );

      // Lần 2: người dùng đang mở trực tiếp c-active -> chỉ bắn c-new, hủy c-old, chặn n-stranger và che OTP n-own-otp.
      activeConvId = 'c-active';
      bloc.add(const UnreadBadgesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      verify(() => service.cancelByTag('chat:c-old')).called(1);
      verify(
        () => service.show(
          id: any(named: 'id'),
          channel: SystemNotificationChannel.chat,
          title: 'Tin nhắn mới từ Cô Lan Phương',
          body: 'Trao đổi về bé Minh Anh (2 tin chưa đọc)',
          route: ChatPaths.threadFor(UserRole.parent, 'c-new'),
          tag: 'chat:c-new',
        ),
      ).called(1);
      verifyNever(
        () => service.show(
          id: any(named: 'id'),
          channel: SystemNotificationChannel.chat,
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: ChatPaths.threadFor(UserRole.parent, 'c-active'),
          tag: 'chat:c-active',
        ),
      );
      verify(
        () => service.show(
          id: any(named: 'id'),
          channel: SystemNotificationChannel.school,
          title: 'Xác nhận đón bé Minh Anh',
          body: 'Đã có mã xác nhận đón bé — chạm để mở an toàn trong ứng dụng.',
          route: NotificationsPaths.parent,
          tag: 'notif:n-own-otp',
        ),
      ).called(1);
      verifyNever(
        () => service.show(
          id: any(named: 'id'),
          channel: SystemNotificationChannel.school,
          title: 'OTP lạ',
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: 'notif:n-stranger',
        ),
      );
    });
  });

  group('Giao diện xin quyền & cài đặt thông báo đẩy (320x568 @ 200% text scale)', () {
    testWidgets('PushPermissionBanner và AccountPreferencesCard không tràn khung ở 320x568 @ 200%', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(clearLucianPopupToasts);

      final stateController = StreamController<PushNotificationState>.broadcast();
      addTearDown(stateController.close);
      final pushBloc = _MockPushBloc();
      const initialPushState = PushNotificationState(permission: SystemNotificationPermission.notDetermined);
      when(() => pushBloc.state).thenReturn(initialPushState);
      whenListen(pushBloc, stateController.stream, initialState: initialPushState);

      final settingsBloc = _MockSettingsBloc();
      when(() => settingsBloc.state).thenReturn(const SettingsState());

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PushNotificationBloc>.value(value: pushBloc),
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    PushPermissionBanner(),
                    AccountPreferencesCard(settings: SettingsState()),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Bật thông báo đẩy ngoài màn hình'), findsOneWidget);
      expect(find.text('Cho phép thông báo'), findsOneWidget);
      expect(find.text('Thông báo đẩy ngoài màn hình'), findsOneWidget);

      const grantedPushState = PushNotificationState(
        permission: SystemNotificationPermission.granted,
        promptDismissed: true,
        grantedTick: 1,
      );
      when(() => pushBloc.state).thenReturn(grantedPushState);
      stateController.add(grantedPushState);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      clearLucianPopupToasts();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Tin nhắn Giáo viên & Phụ huynh'), findsOneWidget);
      expect(find.text('Thông báo trường học & Đón trả'), findsOneWidget);
    });
  });
}
