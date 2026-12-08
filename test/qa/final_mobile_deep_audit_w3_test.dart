import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/navigation/role_nav_registry.dart';
import 'package:school_mobile/app/router/app_router.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/data/mappers/notifications_mapper.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSystemNotificationService extends Mock implements SystemNotificationService {}

class _MockNotificationsRepository extends Mock implements NotificationsRepository {}

class _MockChatRepository extends Mock implements ChatRepository, ChatUnreadDetailsRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

class _MockPushBloc extends MockBloc<PushNotificationEvent, PushNotificationState> implements PushNotificationBloc {}

class _ControllablePushMessagingAdapter implements PushMessagingAdapter {
  @override
  final PushConfigStatus initialConfigStatus = PushConfigStatus.devReady;

  final List<String> callOrder = <String>[];
  Completer<PushSdkRegistrationStatus>? registerGate;
  Completer<void>? unregisterGate;

  final StreamController<String> registeredCtrl = StreamController<String>.broadcast();
  final StreamController<String> unregisteredCtrl = StreamController<String>.broadcast();
  final StreamController<RawPushMessage> foregroundCtrl = StreamController<RawPushMessage>.broadcast();
  final StreamController<RawPushMessage> openedCtrl = StreamController<RawPushMessage>.broadcast();

  RawPushMessage? initialMessage;

  @override
  Stream<String> get onRegisteredFid => registeredCtrl.stream;

  @override
  Stream<String> get onUnregisteredFid => unregisteredCtrl.stream;

  @override
  Stream<RawPushMessage> get onForegroundMessage => foregroundCtrl.stream;

  @override
  Stream<RawPushMessage> get onMessageOpenedApp => openedCtrl.stream;

  @override
  Future<PushConfigStatus> ensureInitialized() async => PushConfigStatus.devReady;

  @override
  Future<RawPushMessage?> consumeInitialMessage() async {
    final msg = initialMessage;
    initialMessage = null;
    return msg;
  }

  @override
  Future<PushSdkRegistrationStatus> registerInstallation() async {
    callOrder.add('sdk.register');
    if (registerGate != null) {
      return registerGate!.future;
    }
    return PushSdkRegistrationStatus.registering;
  }

  @override
  Future<void> unregisterInstallation() async {
    callOrder.add('sdk.unregister');
    if (unregisterGate != null) {
      await unregisterGate!.future;
    }
  }

  @override
  Future<void> dispose() async {
    await registeredCtrl.close();
    await unregisteredCtrl.close();
    await foregroundCtrl.close();
    await openedCtrl.close();
  }
}

class _ControllableBindingGateway implements PushDeviceBindingGateway {
  _ControllableBindingGateway();

  final bool supported = true;
  final List<String> callOrder = <String>[];
  Completer<PushBackendBindingStatus>? upsertGate;
  Completer<void>? revokeGate;

  @override
  bool get isBackendSupported => supported;

  @override
  Future<PushBackendBindingStatus> upsertCurrentDevice({
    required String registrationId,
    required String localeCode,
    required bool notificationsAuthorized,
  }) async {
    callOrder.add('binding.upsert:$registrationId');
    if (upsertGate != null) {
      return upsertGate!.future;
    }
    return PushBackendBindingStatus.linked;
  }

  @override
  Future<void> revokeCurrentDevice() async {
    callOrder.add('binding.revoke');
    if (revokeGate != null) {
      await revokeGate!.future;
    }
  }
}

PushSessionContext _parentPushSession({
  String tenantId = 'tenant-a',
  String userId = 'parent-1',
  Set<String> enabledModules = const {
    TenantModules.notifications,
    TenantModules.chat,
    TenantModules.attendance,
    TenantModules.dailyCare,
    TenantModules.pickups,
    TenantModules.finance,
  },
  Set<String>? allowedStudentIds = const {'stu-1'},
}) => PushSessionContext(
  tenantId: tenantId,
  userId: userId,
  role: UserRole.parent,
  enabledModules: enabledModules,
  moduleGateConfigured: true,
  allowedStudentIds: allowedStudentIds,
);

AuthState _authedParentState({
  required String userId,
  String tenantId = 'tenant-a',
  List<String> enabledModules = const [
    TenantModules.notifications,
    TenantModules.chat,
    TenantModules.dailyCare,
    TenantModules.pickups,
  ],
}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: AuthUser(
      id: userId,
      username: userId,
      fullName: 'Phụ huynh $userId',
      role: UserRole.parent,
      rawRole: 'parent',
    ),
    tenant: Tenant(
      id: tenantId,
      code: 'HN',
      name: 'Hoa Nắng',
      status: 'active',
      enabledModules: enabledModules,
      moduleGateConfigured: true,
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(SystemNotificationChannel.school);
  });

  group('Wave 3 Deep Audit Reproduction & Regression (AUD-05, AUD-06, AUD-08, AUD-10, NEW-RBAC-02, NEW-NT01)', () {
    late _MockSystemNotificationService notifService;
    late SharedPreferences rawPrefs;
    late SharedPreferencesStorage prefs;
    late StreamController<String> localTapCtrl;

    setUp(() async {
      AppLocale.setLanguageCode('vi');
      SharedPreferences.setMockInitialValues({'onboarding.seen': true});
      rawPrefs = await SharedPreferences.getInstance();
      prefs = SharedPreferencesStorage(rawPrefs);
      notifService = _MockSystemNotificationService();
      localTapCtrl = StreamController<String>.broadcast();

      when(() => notifService.onNotificationTapRoute).thenAnswer((_) => localTapCtrl.stream);
      when(() => notifService.getPermissionStatus()).thenAnswer((_) async => SystemNotificationPermission.granted);
      when(() => notifService.requestPermission()).thenAnswer((_) async => SystemNotificationPermission.granted);
      when(() => notifService.consumeInitialRoute()).thenAnswer((_) async => null);
      when(() => notifService.openNotificationSettings()).thenAnswer((_) async {});
      when(() => notifService.cancelAll()).thenAnswer((_) async {});
      when(() => notifService.cancelByTag(any(), id: any(named: 'id'))).thenAnswer((_) async {});
      when(() => notifService.activeConversationId).thenReturn(null);
      when(() => notifService.activeConversationId = any()).thenReturn(null);
      when(
        () => notifService.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      await localTapCtrl.close();
      await sl.reset();
    });

    test('A05-T01 & A05-T02: Slow unregister/revoke of User A never wipes or revokes User B registration', () async {
      final adapter = _ControllablePushMessagingAdapter();
      final binding = _ControllableBindingGateway();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        bindingGateway: binding,
      );
      addTearDown(bloc.close);

      // User A logs in and registers FID A.
      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentPushSession(userId: 'user-a')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      adapter.registeredCtrl.add('fid_user_a_1111');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasActiveRegistration, isTrue);
      expect(bloc.state.backendBindingStatus, PushBackendBindingStatus.linked);

      // User A logs out, but SDK unregister & backend revoke are slow.
      final slowUnregister = Completer<void>();
      final slowRevoke = Completer<void>();
      adapter.unregisterGate = slowUnregister;
      binding.revokeGate = slowRevoke;

      bloc.add(const PushNotificationSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.hasActiveRegistration, isFalse);

      // User B logs in while User A's unregister/revoke are still in-flight!
      adapter.unregisterGate = null;
      binding.revokeGate = null;
      bloc.add(PushNotificationSessionUpdated(_parentPushSession(userId: 'user-b')));
      await Future<void>.delayed(const Duration(milliseconds: 15));

      // Now User A's slow unregister & revoke finish, emitting stale onUnregisteredFid from A,
      // followed by User B's onRegisteredFid.
      slowUnregister.complete();
      slowRevoke.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      adapter.registeredCtrl.add('fid_user_b_2222');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Late stale onUnregisteredFid from User A arriving after B's registration started must NOT wipe B!
      adapter.unregisteredCtrl.add('fid_user_a_1111');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.hasActiveRegistration, isTrue);
      expect(bloc.state.maskedRegistrationTail, '••••2222');
      expect(bloc.state.backendBindingStatus, PushBackendBindingStatus.linked);
      // Causal order: A's revoke MUST complete BEFORE B's upsert!
      final revokeIdx = binding.callOrder.indexOf('binding.revoke');
      final upsertBIdx = binding.callOrder.indexOf('binding.upsert:fid_user_b_2222');
      expect(revokeIdx, greaterThanOrEqualTo(0));
      expect(upsertBIdx, greaterThan(revokeIdx));
    });

    test('AUD-05a & AUD-05b: NotificationsMapper preserves invoiceId/taskId/conversationId and parent-portal tabs', () {
      final mapped = NotificationsMapper.item({
        '_id': 'n-1',
        'title': 'Học phí tháng 12',
        'message': 'Đã phát hành phiếu thu',
        'type': 'tuition',
        'link': '/parent-portal',
        'isRead': false,
        'metadata': {
          'invoiceId': 'inv-2026-12',
          'taskId': 'task-99',
          'conversationId': '65f000000000000000000042',
          'tab': 'care',
        },
      });
      expect(mapped.metadata['invoiceId'], 'inv-2026-12');
      expect(mapped.metadata['taskId'], 'task-99');
      expect(mapped.metadata['conversationId'], '65f000000000000000000042');

      final session = _parentPushSession();
      final careTarget = resolvePushTarget(
        const PushPayloadEnvelope(
          version: '1',
          type: 'care.updated',
          eventId: 'evt_care_01',
          tenantId: 'tenant-a',
          studentId: 'stu-1',
        ),
        session,
      );
      expect(careTarget?.path, '/parent/care');

      final annTarget = resolvePushTarget(
        const PushPayloadEnvelope(
          version: '1',
          type: 'announcement.published',
          eventId: 'evt_ann_01',
          tenantId: 'tenant-a',
        ),
        session,
      );
      expect(annTarget?.path, '/parent/announcements');
    });

    test(
      'A06-T01..T03 & AUD-06b: Malformed/missing scope, exact expiry==now, unverified parent child scope & cold-start local route leak',
      () async {
        final now = DateTime.utc(2026, 12, 8, 4, 0, 0);

        // Malformed tenantId or studentId must be rejected (NOT silently turned into null).
        expect(
          PushPayloadParser.parse({
            'v': '1',
            'type': 'attendance.updated',
            'eventId': 'evt_malformed_tenant',
            'tenantId': '../../evil tenant',
          }, now: now).status,
          PushPayloadParseStatus.malformedScope,
        );
        expect(
          PushPayloadParser.parse({
            'v': '1',
            'type': 'care.updated',
            'eventId': 'evt_malformed_student',
            'tenantId': 'tenant-a',
            'studentId': 'bad/student/id',
          }, now: now).status,
          PushPayloadParseStatus.malformedScope,
        );

        // Business event missing tenantId must be rejected fail-closed.
        expect(
          PushPayloadParser.parse({
            'v': '1',
            'type': 'tuition.updated',
            'eventId': 'evt_missing_tenant',
          }, now: now).status,
          PushPayloadParseStatus.missingRequiredScope,
        );

        // Exact boundary expiresAt == now must be rejected as expired.
        expect(
          PushPayloadParser.parse({
            'v': '1',
            'type': 'notification.refresh',
            'eventId': 'evt_exact_expiry',
            'expiresAt': '2026-12-08T04:00:00Z',
          }, now: now).status,
          PushPayloadParseStatus.expired,
        );

        // Recipient mismatch in same tenant must be rejected.
        expect(
          isPushEnvelopeAllowedInSession(
            const PushPayloadEnvelope(
              version: '1',
              type: 'tuition.updated',
              eventId: 'evt_wrong_recipient',
              tenantId: 'tenant-a',
              recipientUserId: 'parent-other',
              studentId: 'stu-1',
            ),
            _parentPushSession(userId: 'parent-1', allowedStudentIds: const {'stu-1'}),
          ),
          isFalse,
        );

        // Parent with unverified/loading child scope (allowedStudentIds == null) or 0 children must NOT allow child-scoped push.
        final loadingParentSession = _parentPushSession(allowedStudentIds: null);
        final zeroChildParentSession = _parentPushSession(allowedStudentIds: const <String>{});
        const childScopedEnvelope = PushPayloadEnvelope(
          version: '1',
          type: 'attendance.updated',
          eventId: 'evt_child_unverified',
          tenantId: 'tenant-a',
          studentId: 'stu-other',
        );
        expect(isPushEnvelopeAllowedInSession(childScopedEnvelope, loadingParentSession), isFalse);
        expect(isPushEnvelopeAllowedInSession(childScopedEnvelope, zeroChildParentSession), isFalse);

        // A06-T02: Cold-start / deferred tap for Parent waits when initial session has allowedStudentIds == null,
        // and only navigates once ChildSelectorBloc verifies allowedStudentIds containing stu-1!
        final deferredAdapter = _ControllablePushMessagingAdapter()
          ..initialMessage = const RawPushMessage(
            data: {
              'v': '1',
              'type': 'care.updated',
              'eventId': 'evt_deferred_child_tap',
              'tenantId': 'tenant-a',
              'studentId': 'stu-1',
            },
          );
        addTearDown(deferredAdapter.dispose);
        final deferredBloc = PushNotificationBloc(
          notificationService: notifService,
          preferences: prefs,
          messagingAdapter: deferredAdapter,
        );
        addTearDown(deferredBloc.close);

        deferredBloc.add(const PushNotificationStarted());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        // Step 1: SchoolApp syncs session BEFORE ChildSelectorBloc loads -> pendingRoute stays null!
        deferredBloc.add(PushNotificationSessionUpdated(_parentPushSession(allowedStudentIds: null)));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(deferredBloc.state.pendingRoute, isNull);

        // Step 2: SessionScope syncs verified allowedStudentIds: {'stu-1'} -> pendingRoute resolves to /parent/care!
        deferredBloc.add(PushNotificationSessionUpdated(_parentPushSession(allowedStudentIds: const {'stu-1'})));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(deferredBloc.state.pendingRoute, '/parent/care');

        // AUD-06b: Cold-start localInitialRoute must be cleared if AuthStarted resolves unauthenticated.
        when(() => notifService.consumeInitialRoute()).thenAnswer((_) async => '/parent/tuition');
        final bloc = PushNotificationBloc(notificationService: notifService, preferences: prefs);
        addTearDown(bloc.close);

        bloc.add(const PushNotificationStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const PushNotificationSessionUpdated(null));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.pendingRoute, isNull);
      },
    );

    test(
      'NEW-RBAC-02: RoleNavRegistry.destinationForPath normalizes query string and enforces user & tenant visibility',
      () {
        final careDest = RoleNavRegistry.destinationForPath(UserRole.parent, '/parent/care?date=2026-12-08');
        expect(careDest, isNotNull);
        expect(careDest!.path, '/parent/care');

        const disabledCareTenant = Tenant(
          id: 't1',
          code: 'HN',
          name: 'Hoa Nắng',
          status: 'active',
          enabledModules: [TenantModules.attendance],
          moduleGateConfigured: true,
        );
        expect(
          RoleNavRegistry.destinationForPath(
            UserRole.parent,
            '/parent/care',
            tenant: disabledCareTenant,
            onlyVisible: true,
          ),
          isNull,
        );

        const cleanerUser = AuthUser(
          id: 'u-clean',
          username: 'cleaner1',
          fullName: 'Nhân viên vệ sinh',
          role: UserRole.guard,
          rawRole: 'guard',
          position: 'cleaner',
        );
        expect(
          RoleNavRegistry.destinationForPath(UserRole.guard, '/guard/gate', user: cleanerUser, onlyVisible: true),
          isNull,
        );
      },
    );

    testWidgets(
      'A08-T01 & A08-T02: Post-frame pending notification route is aborted on account switch or module revoke',
      (tester) async {
        final authBloc = _MockAuthBloc();
        final settingsBloc = _MockSettingsBloc();
        final pushBloc = _MockPushBloc();
        final childBloc = _MockChildSelectorBloc();
        final classBloc = _MockClassSelectorBloc();
        final homeBloc = _MockParentHomeBloc();

        final authCtrl = StreamController<AuthState>.broadcast(sync: true);
        final pushCtrl = StreamController<PushNotificationState>.broadcast(sync: true);
        addTearDown(authCtrl.close);
        addTearDown(pushCtrl.close);

        var currentAuth = _authedParentState(userId: 'parent-a');
        var currentPush = const PushNotificationState(sessionGeneration: 1);

        when(() => authBloc.state).thenAnswer((_) => currentAuth);
        whenListen(authBloc, authCtrl.stream, initialState: currentAuth);
        when(() => settingsBloc.state).thenReturn(const SettingsState());
        whenListen(settingsBloc, const Stream<SettingsState>.empty(), initialState: const SettingsState());
        when(() => pushBloc.state).thenAnswer((_) => currentPush);
        whenListen(pushBloc, pushCtrl.stream, initialState: currentPush);

        when(() => childBloc.state).thenReturn(const ChildSelectorState(status: LoadStatus.empty));
        whenListen(childBloc, const Stream<ChildSelectorState>.empty(), initialState: const ChildSelectorState());
        when(childBloc.close).thenAnswer((_) async {});
        when(() => classBloc.state).thenReturn(const ClassSelectorState());
        whenListen(classBloc, const Stream<ClassSelectorState>.empty(), initialState: const ClassSelectorState());
        when(classBloc.close).thenAnswer((_) async {});
        when(() => homeBloc.state).thenReturn(const ParentHomeState());
        whenListen(homeBloc, const Stream<ParentHomeState>.empty(), initialState: const ParentHomeState());
        when(homeBloc.close).thenAnswer((_) async {});

        sl
          ..registerSingleton<PreferencesStorage>(prefs)
          ..registerSingleton<AuthBloc>(authBloc)
          ..registerSingleton<SettingsBloc>(settingsBloc)
          ..registerSingleton<PushNotificationBloc>(pushBloc)
          ..registerFactory<ChildSelectorBloc>(() => childBloc)
          ..registerFactory<ClassSelectorBloc>(() => classBloc)
          ..registerFactory<ParentHomeBloc>(() => homeBloc);

        await tester.pumpWidget(const SchoolApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        const convRouteA = '/parent/messages/65f000000000000000000042';
        // 1) A08-T01: Emit pendingRoute for User A (schedules addPostFrameCallback in microtask)
        // AND switch AuthBloc to User B (same parent role) BEFORE the frame pumps!
        currentPush = const PushNotificationState(sessionGeneration: 1, pendingRoute: convRouteA);
        pushCtrl.add(currentPush);
        currentAuth = _authedParentState(userId: 'parent-b');
        currentPush = const PushNotificationState(sessionGeneration: 2);
        authCtrl.add(currentAuth);
        pushCtrl.add(currentPush);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        var routerContext = rootNavigatorKey.currentContext!;
        var location = GoRouter.of(routerContext).routeInformationProvider.value.uri.toString();
        expect(location.contains('65f000000000000000000042'), isFalse);

        // 2) A08-T02: Same user 'parent-b' schedules route to chat, then chat module is revoked BEFORE post-frame fires!
        currentPush = const PushNotificationState(sessionGeneration: 2, pendingRoute: convRouteA);
        pushCtrl.add(currentPush);
        currentAuth = _authedParentState(
          userId: 'parent-b',
          enabledModules: const [TenantModules.notifications, TenantModules.dailyCare],
        );
        authCtrl.add(currentAuth);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        routerContext = rootNavigatorKey.currentContext!;
        location = GoRouter.of(routerContext).routeInformationProvider.value.uri.toString();
        expect(location.contains('65f000000000000000000042'), isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    test(
      'A05-T03..T05 & A10-T03 & AUD-10b: Binding timeout failure honesty, position change gen bump, single-flight permission & background poll pause',
      () async {
        final adapter = _ControllablePushMessagingAdapter();
        final binding = _ControllableBindingGateway()
          ..upsertGate = Completer<PushBackendBindingStatus>(); // simulate hanging upsert -> timeout!
        addTearDown(adapter.dispose);

        final bloc = PushNotificationBloc(
          notificationService: notifService,
          preferences: prefs,
          messagingAdapter: adapter,
          bindingGateway: binding,
          bindingTimeout: const Duration(milliseconds: 35),
        );
        addTearDown(bloc.close);

        bloc
          ..add(const PushNotificationStarted())
          ..add(
            const PushNotificationSessionUpdated(
              PushSessionContext(tenantId: 't1', userId: 'pr1', role: UserRole.principal, position: 'principal'),
            ),
          );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        adapter.registeredCtrl.add('fid_principal_1234');
        await Future<void>.delayed(const Duration(milliseconds: 70));

        // A05-T04: Upsert timed out -> backendBindingStatus MUST be failure, NEVER fake linked!
        expect(bloc.state.backendBindingStatus, PushBackendBindingStatus.failure);
        expect(bloc.state.isServerPushConnected, isFalse);

        // A05-T05: Same userId/role but position changed (principal -> vice_principal) -> sessionGeneration MUST advance!
        final genBefore = bloc.state.sessionGeneration;
        bloc.add(
          const PushNotificationSessionUpdated(
            PushSessionContext(tenantId: 't1', userId: 'pr1', role: UserRole.principal, position: 'vice_principal'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(bloc.state.sessionGeneration, greaterThan(genBefore));

        // A10-T03: Rapid 4x permission taps -> single-flight (requestPermission called once)!
        var permCalls = 0;
        final permGate = Completer<SystemNotificationPermission>();
        when(() => notifService.requestPermission()).thenAnswer((_) {
          permCalls++;
          return permGate.future;
        });
        bloc
          ..add(const PushNotificationPermissionRequested())
          ..add(const PushNotificationPermissionRequested())
          ..add(const PushNotificationPermissionRequested())
          ..add(const PushNotificationPermissionRequested());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(permCalls, 1);
        permGate.complete(SystemNotificationPermission.denied);
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.requesting, isFalse);

        // AUD-10b: UnreadBadgesBloc pauses polling timer on background and resumes on foreground.
        final notifRepo = _MockNotificationsRepository();
        final chatRepo = _MockChatRepository();
        when(
          () => notifRepo.getNotifications(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            unreadOnly: any(named: 'unreadOnly'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false)),
        );
        final unreadBloc = UnreadBadgesBloc(
          notificationsRepository: notifRepo,
          chatRepository: chatRepo,
          pollInterval: const Duration(seconds: 20),
        );
        addTearDown(unreadBloc.close);

        unreadBloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(unreadBloc.isPollingActive, isTrue);

        unreadBloc.add(const UnreadBadgesLifecycleChanged(paused: true));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(unreadBloc.isPollingActive, isFalse);

        unreadBloc.add(const UnreadBadgesLifecycleChanged(paused: false));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(unreadBloc.isPollingActive, isTrue);
      },
    );

    test(
      'A10-T01 & A10-T02: Permission request clears requesting flag on session clear and native exception',
      () async {
        final permCompleter = Completer<SystemNotificationPermission>();
        when(() => notifService.requestPermission()).thenAnswer((_) => permCompleter.future);

        final bloc = PushNotificationBloc(notificationService: notifService, preferences: prefs);
        addTearDown(bloc.close);

        bloc
          ..add(PushNotificationSessionUpdated(_parentPushSession(userId: 'user-a')))
          ..add(const PushNotificationPermissionRequested());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.requesting, isTrue);

        // Logout while OS permission dialog is pending -> requesting must reset to false immediately!
        bloc.add(const PushNotificationSessionCleared());
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(bloc.state.requesting, isFalse);

        // Native throw on a new permission request -> requesting must recover to false!
        when(
          () => notifService.requestPermission(),
        ).thenAnswer((_) async => throw PlatformException(code: 'OS_ERR', message: 'Dialog failed'));
        bloc
          ..add(PushNotificationSessionUpdated(_parentPushSession(userId: 'user-b')))
          ..add(const PushNotificationPermissionRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.requesting, isFalse);
      },
    );

    test(
      'AUD-10a: UnreadBadgesBloc routes OTP-only pickup notifications to notifications inbox for detail sheet',
      () async {
        final notifRepo = _MockNotificationsRepository();
        final chatRepo = _MockChatRepository();

        var call = 0;
        when(
          () => notifRepo.getNotifications(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            unreadOnly: any(named: 'unreadOnly'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          call++;
          if (call == 1) {
            return const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false));
          }
          return const Result.success(
            NotificationPage(
              items: [
                AppNotification(
                  id: 'notif-otp-1',
                  title: 'Mã đón bé hôm nay',
                  message: 'Mã OTP 654321 có hiệu lực 10 phút',
                  type: 'pickup_otp',
                  link: '/pickups',
                  isRead: false,
                  metadata: {'otpChallengeId': 'otp-99', 'studentId': 'stu-1'},
                ),
              ],
              unreadCount: 1,
              page: 1,
              hasMore: false,
            ),
          );
        });

        final unreadBloc = UnreadBadgesBloc(
          notificationsRepository: notifRepo,
          chatRepository: chatRepo,
          notificationService: notifService,
          preferences: prefs,
        );
        addTearDown(unreadBloc.close);

        unreadBloc
          ..add(const UnreadSessionContextUpdated(role: UserRole.parent, allowedStudentIds: {'stu-1'}))
          ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        unreadBloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        verify(
          () => notifService.show(
            id: any(named: 'id'),
            channel: SystemNotificationChannel.school,
            title: any(named: 'title'),
            body: any(named: 'body'),
            route: '/parent/notifications',
            tag: 'notif:notif-otp-1',
          ),
        ).called(1);
      },
    );

    testWidgets(
      'NEW-NT01: NotificationsView does not flash false empty state while parent ChildSelectorBloc is loading',
      (tester) async {
        final authBloc = _MockAuthBloc();
        final childBloc = _MockChildSelectorBloc();
        final notifBloc = _MockNotificationsBloc();
        final pushBloc = _MockPushBloc();

        final authed = _authedParentState(userId: 'parent-1');
        when(() => authBloc.state).thenReturn(authed);
        whenListen(authBloc, const Stream<AuthState>.empty(), initialState: authed);

        const loadingChildren = ChildSelectorState(status: LoadStatus.loading);
        when(() => childBloc.state).thenReturn(loadingChildren);
        whenListen(childBloc, const Stream<ChildSelectorState>.empty(), initialState: loadingChildren);

        const loadedNotifs = NotificationsState(
          status: LoadStatus.success,
          items: [
            AppNotification(
              id: 'n1',
              title: 'Báo cáo chăm sóc bé',
              message: 'Bé ăn ngoan',
              type: 'care',
              link: '/parent-portal?tab=care',
              isRead: false,
              metadata: {'studentId': 'stu-1'},
            ),
          ],
          unreadCount: 1,
          hasMore: false,
        );
        when(() => notifBloc.state).thenReturn(loadedNotifs);
        whenListen(notifBloc, const Stream<NotificationsState>.empty(), initialState: loadedNotifs);

        const pushState = PushNotificationState(promptDismissed: true);
        when(() => pushBloc.state).thenReturn(pushState);
        whenListen(pushBloc, const Stream<PushNotificationState>.empty(), initialState: pushState);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<NotificationsBloc>.value(value: notifBloc),
              BlocProvider<PushNotificationBloc>.value(value: pushBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const NotificationsView(),
            ),
          ),
        );
        await tester.pump();

        final l10n = lookupAppLocalizations(const Locale('vi'));
        expect(find.text(l10n.notificationsEmptyTitle), findsNothing);
      },
    );
  });
}
