import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_pickup_entities.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_confirm_pickup_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_visitor_delivery_detail_sheet.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_profile_page.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _MockPushBloc extends MockBloc<PushNotificationEvent, PushNotificationState> implements PushNotificationBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockNotifRepo extends Mock implements NotificationsRepository {}

class _MockChatUnreadRepo extends Mock implements ChatRepository, ChatUnreadDetailsRepository {}

class _MockSystemNotificationService extends Mock implements SystemNotificationService {}

class _MockPersonalProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState>
    implements PersonalProfileBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockStudentHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockTuitionBloc extends MockBloc<AccountantTuitionEvent, AccountantTuitionState>
    implements AccountantTuitionBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

const _tenant = Tenant(id: 'tn-hn', code: 'KINDEXA-A', name: 'Trường Mầm non Kindexa', status: 'active');

const _parentA = AuthSession(
  user: AuthUser(id: 'u-pa', username: '0912000001', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh A'),
  tenant: _tenant,
);

const _parentB = AuthSession(
  user: AuthUser(id: 'u-pb', username: '0912000002', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh B'),
  tenant: _tenant,
);

Widget _wrap(Widget child, {Locale locale = const Locale('vi'), AuthBloc? authBloc}) {
  final app = MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
  if (authBloc == null) return app;
  return BlocProvider<AuthBloc>.value(value: authBloc, child: app);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(SystemNotificationChannel.school);
    registerFallbackValue(const ParentHomeStarted(studentId: 's1'));
    registerFallbackValue(const PushNotificationSessionCleared());
    registerFallbackValue(const PersonalProfileSubmitCleared());
    registerFallbackValue(
      const AccountantTuitionRefundPaid(
        PayRefundInput(refundId: 'r', paidDate: '2026-12-07', method: 'cash', documentNumber: 'PC'),
      ),
    );
    registerFallbackValue(
      const AccountantOperatingRequestCreated(
        CreateOperatingRequestInput(category: 'utilities', payee: 'EVN', description: 'Điện', amount: 1000),
      ),
    );
  });

  tearDown(sl.reset);

  testWidgets('A2-P0-01 (HN-SEC-09): đổi trực tiếp Tài khoản A -> B không điều hướng pendingRoute cũ của A sang B', (
    tester,
  ) async {
    await sl.reset();
    final authBloc = _MockAuthBloc();
    final settingsBloc = _MockSettingsBloc();
    final pushBloc = _MockPushBloc();
    final parentHomeBloc = _MockParentHomeBloc();
    final authStream = StreamController<AuthState>.broadcast();
    final pushStream = StreamController<PushNotificationState>.broadcast();
    addTearDown(authStream.close);
    addTearDown(pushStream.close);

    const authA = AuthState(status: AuthStatus.authenticated, session: _parentA);
    const authB = AuthState(status: AuthStatus.authenticated, session: _parentB);
    // Phiên A đang còn 1 pendingRoute chưa tiêu thụ trước thời điểm đổi sang B.
    const stalePush = PushNotificationState(
      permission: SystemNotificationPermission.granted,
      pendingRoute: '/parent/notifications',
    );
    whenListen(authBloc, authStream.stream, initialState: authA);
    when(() => authBloc.state).thenReturn(authA);
    when(() => settingsBloc.state).thenReturn(const SettingsState());
    whenListen(pushBloc, pushStream.stream, initialState: stalePush);
    when(() => pushBloc.state).thenReturn(stalePush);
    when(() => parentHomeBloc.state).thenReturn(
      const ParentHomeState(
        studentId: 's1',
        attendance: HomeSectionState(status: LoadStatus.empty),
        todayPickup: HomeSectionState(status: LoadStatus.empty),
        personalCare: HomeSectionState(status: LoadStatus.empty),
        classCare: HomeSectionState(status: LoadStatus.empty),
        care: HomeSectionState(status: LoadStatus.empty),
        announcements: HomeSectionState(status: LoadStatus.empty),
        menu: HomeSectionState(status: LoadStatus.empty),
        tuition: HomeSectionState(status: LoadStatus.empty),
      ),
    );

    final studentRepo = _MockStudentRepo();
    final classroomRepo = _MockClassroomRepo();
    final notifRepo = _MockNotifRepo();
    final chatRepo = _MockChatUnreadRepo();
    when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => const Result.success([StudentSummary(id: 's1', fullName: 'Bé Minh Anh', className: 'Mầm 1')]),
    );
    when(() => classroomRepo.getMyClassrooms(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([]));
    when(() => notifRepo.getNotifications(page: 1, limit: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false)),
    );
    when(() => chatRepo.getUnreadSnapshot(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success(UnreadChatSnapshot(total: 0)));

    sl
      ..registerSingleton<AuthBloc>(authBloc)
      ..registerSingleton<SettingsBloc>(settingsBloc)
      ..registerSingleton<PushNotificationBloc>(pushBloc)
      ..registerFactory<ParentHomeBloc>(() => parentHomeBloc)
      ..registerFactory<ChildSelectorBloc>(() => ChildSelectorBloc(GetMyChildren(studentRepo)))
      ..registerFactory<ClassSelectorBloc>(() => ClassSelectorBloc(GetMyClassrooms(classroomRepo)))
      ..registerFactory<UnreadBadgesBloc>(
        () => UnreadBadgesBloc(notificationsRepository: notifRepo, chatRepository: chatRepo),
      );

    await tester.pumpWidget(const SchoolApp());
    await tester.pumpAndSettle();

    // Chuyển trực tiếp từ Phụ huynh A sang Phụ huynh B khi pushBloc.state.pendingRoute vẫn chưa kịp xử lý clear bất đồng bộ.
    clearInteractions(pushBloc);
    when(() => authBloc.state).thenReturn(authB);
    authStream.add(authB);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Phải xóa phiên thông báo, KHÔNG được tiêu thụ/đẩy pendingRoute cũ của A sang phiên B!
    verify(() => pushBloc.add(const PushNotificationSessionCleared())).called(1);
    verifyNever(() => pushBloc.add(const PushNotificationPendingRouteConsumed()));
    expect(find.byType(ParentHomePage), findsOneWidget);
    expect(find.byType(NotificationsPage), findsNothing);
  });

  test(
    'A2-P0-02 (HN-SEC-05/PRV-07): UnreadBadgesBloc che mọi mã OTP 6 chữ số và che PII trong cả title lẫn body',
    () async {
      AppLocale.setLanguageCode('vi');
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      final notifRepo = _MockNotifRepo();
      final chatRepo = _MockChatUnreadRepo();
      final service = _MockSystemNotificationService();

      when(() => service.activeConversationId).thenReturn(null);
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

      var step = 0;
      when(
        () => notifRepo.getNotifications(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        step++;
        if (step == 1) {
          return const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false));
        }
        return Result.success(
          NotificationPage(
            unreadCount: 2,
            page: 1,
            hasMore: false,
            items: [
              // Không có metadata otpChallengeId nhưng nội dung chứa OTP 6 số + tiêu đề chứa SĐT.
              AppNotification(
                id: 'n-otp-no-meta',
                title: 'Xác nhận đón bé - SĐT 0901234567',
                message: 'Mã đón bé: 654321 (hiệu lực 5 phút)',
                type: 'pickup_alert',
                isRead: false,
                metadata: const {'studentId': 'stu-own'},
                createdAt: DateTime.utc(2026, 12, 7, 3),
              ),
              // Nội dung chứa từ khóa otp đi kèm mã 6 số -> RedactedLogger đổi thành [REDACTED_OTP].
              AppNotification(
                id: 'n-otp-redacted-tag',
                title: 'OTP bàn giao 123456',
                message: 'OTP: 123456',
                type: 'security',
                isRead: false,
                metadata: const {'studentId': 'stu-own'},
                createdAt: DateTime.utc(2026, 12, 7, 3, 1),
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
        ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: false));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc.add(const UnreadBadgesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final captured = verify(
        () => service.show(
          id: any(named: 'id'),
          channel: SystemNotificationChannel.school,
          title: captureAny(named: 'title'),
          body: captureAny(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      ).captured;

      // 2 thông báo => 4 giá trị captured [title1, body1, title2, body2].
      expect(captured, hasLength(4));
      final allText = captured.join(' | ');
      expect(allText, isNot(contains('654321')));
      expect(allText, isNot(contains('123456')));
      expect(allText, isNot(contains('0901234567')));
      expect(allText, isNot(contains('[REDACTED_OTP]')));
      expect(captured[1], 'Đã có mã xác nhận đón bé — chạm để mở an toàn trong ứng dụng.');
      expect(captured[3], 'Đã có mã xác nhận đón bé — chạm để mở an toàn trong ứng dụng.');
    },
  );

  test('A2-P0-03 (HN-REL-09): bản build Production Store mặc định tắt tự cập nhật GitHub ngoài Store', () async {
    final prodConfig = AppConfig.parse(env: 'prod', baseUrl: 'https://api.kindexa.vn/api/v1', isReleaseMode: true);
    expect(prodConfig.enableGitHubSelfUpdate, isFalse);

    SharedPreferences.setMockInitialValues(const {});
    await sl.reset();
    await configureDependencies(prodConfig, tokenStorage: InMemoryTokenStorage(), networkInfo: _AlwaysOnline());
    expect(sl.isRegistered<AppUpdateBloc>(), isFalse);

    expect(
      () => AppConfig.parse(
        env: 'prod',
        baseUrl: 'https://api.kindexa.vn/api/v1',
        isReleaseMode: true,
        enableGitHubSelfUpdate: 'true',
      ),
      throwsA(isA<AppConfigException>()),
    );

    final internalConfig = AppConfig.parse(
      env: 'prod',
      channel: 'internal',
      baseUrl: 'https://api.kindexa.vn/api/v1',
      isReleaseMode: true,
      enableGitHubSelfUpdate: 'true',
    );
    expect(internalConfig.channel, AppDistributionChannel.internal);
    expect(internalConfig.enableGitHubSelfUpdate, isTrue);
  });

  testWidgets(
    'A2-P0-04 (HN-012): AccountantTuitionView và AccountantExpensesPayrollView giữ nguyên Idempotency-Key qua TimeoutFailure',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final tuitionBloc = _MockTuitionBloc();
      final tuitionCtrl = StreamController<AccountantTuitionState>.broadcast();
      addTearDown(tuitionCtrl.close);

      const refund = TuitionRefundEntry(
        id: 'rf-1',
        invoiceId: 'inv-1',
        studentName: 'Bé Gia Hân',
        className: 'Lớp Mầm 1',
        period: '12-2026',
        amount: 500000,
        invoicePaidAmount: 1000000,
        reason: 'Nghỉ dài ngày',
        status: 'approved',
        requestedByName: 'KT Lan',
      );
      final baseTuitionState = AccountantTuitionState(
        status: LoadStatus.success,
        periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'open'),
        segment: TuitionSegment.refunds,
        refundRequests: const [refund],
      );
      whenListen(tuitionBloc, tuitionCtrl.stream, initialState: baseTuitionState);
      when(() => tuitionBloc.state).thenReturn(baseTuitionState);

      final refundKeys = <String?>[];
      when(() => tuitionBloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is AccountantTuitionRefundPaid) refundKeys.add(ev.input.idempotencyKey);
      });

      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'ac1', username: 'kt', role: UserRole.accountant, rawRole: 'accountant', fullName: 'KT'),
            tenant: _tenant,
          ),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<AccountantTuitionBloc>.value(value: tuitionBloc, child: const AccountantTuitionView()),
          authBloc: authBloc,
        ),
      );
      await tester.pumpAndSettle();

      // Mở sheet chi trả hoàn phí từ nút thật trên AccountantTuitionView.
      final payBtn = find.byIcon(Icons.payments_outlined);
      await tester.ensureVisible(payBtn.first);
      await tester.tap(payBtn.first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiền mặt'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Số chứng từ chi *'), 'PC-HP-99');
      await tester.pumpAndSettle();

      final thumb1 = find.byIcon(Icons.double_arrow_rounded);
      await tester.ensureVisible(thumb1);
      await tester.drag(thumb1, const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(refundKeys, hasLength(1));
      expect(refundKeys.first, isNotEmpty);

      // Gặp TimeoutFailure -> sheet KHÔNG được tự đóng sớm làm mất Idempotency-Key!
      final failedState = baseTuitionState.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: const TimeoutFailure(),
      );
      when(() => tuitionBloc.state).thenReturn(failedState);
      tuitionCtrl.add(failedState);
      await tester.pumpAndSettle();

      expect(find.text('Chi trả hoàn học phí'), findsOneWidget);
      final thumb2 = find.byIcon(Icons.double_arrow_rounded);
      await tester.ensureVisible(thumb2);
      await tester.drag(thumb2, const Offset(700, 0));
      await tester.pumpAndSettle();
      expect(refundKeys, hasLength(2));
      expect(refundKeys[1], equals(refundKeys[0]));

      // Đóng sheet hoàn phí trước khi dựng màn tiếp theo.
      final tuitionSuccess = baseTuitionState.copyWith(submitStatus: SubmitStatus.success);
      when(() => tuitionBloc.state).thenReturn(tuitionSuccess);
      tuitionCtrl.add(tuitionSuccess);
      await tester.pumpAndSettle();

      // Kiểm tra tương tự với AccountantExpensesPayrollView -> Tạo đề xuất chi vận hành.
      final expBloc = _MockExpensesBloc();
      final expCtrl = StreamController<AccountantExpensesState>.broadcast();
      addTearDown(expCtrl.close);
      final baseExpState = AccountantExpensesState(
        status: LoadStatus.success,
        periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'open'),
        segment: ExpensesSegment.operating,
      );
      whenListen(expBloc, expCtrl.stream, initialState: baseExpState);
      when(() => expBloc.state).thenReturn(baseExpState);
      final opKeys = <String?>[];
      when(() => expBloc.add(any())).thenAnswer((inv) {
        final ev = inv.positionalArguments.first;
        if (ev is AccountantOperatingRequestCreated) opKeys.add(ev.input.idempotencyKey);
      });

      await tester.pumpWidget(
        _wrap(
          BlocProvider<AccountantExpensesBloc>.value(value: expBloc, child: const AccountantExpensesPayrollView()),
          authBloc: authBloc,
        ),
      );
      await tester.pumpAndSettle();

      final createOpBtn = find.byIcon(Icons.add_rounded);
      await tester.ensureVisible(createOpBtn.first);
      await tester.tap(createOpBtn.first);
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Đơn vị / người nhận tiền *'), 'EVN');
      await tester.enterText(find.widgetWithText(TextField, 'Nội dung khoản chi *'), 'Điện T12');
      await tester.enterText(find.widgetWithText(TextField, 'Số tiền đề xuất (VNĐ) *'), '1500000');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Gửi đề xuất chờ duyệt'));
      await tester.tap(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      expect(opKeys, hasLength(1));

      final expFailed = baseExpState.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: const TimeoutFailure(),
      );
      when(() => expBloc.state).thenReturn(expFailed);
      expCtrl.add(expFailed);
      await tester.pumpAndSettle();

      expect(find.text('Tạo đề xuất chi vận hành'), findsOneWidget);
      await tester.ensureVisible(find.text('Gửi đề xuất chờ duyệt'));
      await tester.tap(find.text('Gửi đề xuất chờ duyệt'));
      await tester.pumpAndSettle();
      expect(opKeys, hasLength(2));
      expect(opKeys[1], equals(opKeys[0]));
    },
  );

  testWidgets(
    'A2-P1-05 (HN-UX-C13/I02): PersonalProfileEditPage hiển thị AppUnknownWriteState khi TimeoutFailure và dịch đúng dân tộc sang EN',
    (tester) async {
      final profileBloc = _MockPersonalProfileBloc();
      const initialProfile = PersonalProfile(
        userId: 'u1',
        username: 'parent1',
        fullName: 'Nguyễn Văn A',
        phone: '0901234567',
        email: 'a@example.com',
        role: 'parent',
        gender: 'male',
        ethnicity: 'Khác',
        address: 'Q1, TP.HCM',
        hometown: 'Hà Nội',
      );
      when(() => profileBloc.state).thenReturn(
        const PersonalProfileState(
          status: LoadStatus.success,
          profile: initialProfile,
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(isMutation: true),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<PersonalProfileBloc>.value(
            value: profileBloc,
            child: const PersonalProfileEditPage(initial: initialProfile),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Other'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Other'), findsWidgets);
    },
  );

  testWidgets(
    'A2-P1-06 (HN-SEC-01/BIZ-10): GuardOps che số điện thoại khách/giao hàng/đón trẻ và Phụ huynh xem được mã BHYT của con theo yêu cầu',
    (tester) async {
      const visitor = GuardVisitor(
        id: 'v1',
        fullName: 'Khách Liên Hệ',
        hostName: 'BGH',
        phone: '0987654321',
        purpose: 'Làm việc',
        visitDate: '2026-12-07',
        status: 'inside',
      );
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showGuardVisitorDetailSheet(ctx, visitor: visitor),
              child: const Text('Mở khách'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở khách'));
      await tester.pumpAndSettle();
      expect(find.text('0987654321'), findsNothing);

      Navigator.of(tester.element(find.text('Khách Liên Hệ'))).pop();
      await tester.pumpAndSettle();

      final pickupBloc = _MockGuardGatePickupBloc();
      when(() => pickupBloc.state).thenReturn(
        const GuardGatePickupState(status: LoadStatus.success, dateKey: '2026-12-07', todayKey: '2026-12-07'),
      );
      const pickupRecord = GuardPickupRecord(
        id: 'pk1',
        studentId: 's1',
        pickupDate: '2026-12-07',
        studentName: 'Bé An',
        className: 'Mầm 1',
        status: 'waiting',
        picker: GuardPickupPicker(fullName: 'Ông Nội', relationship: 'Ông', phone: '0911222333'),
      );
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showGuardConfirmPickupSheet(ctx, bloc: pickupBloc, record: pickupRecord),
              child: const Text('Mở đón'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở đón'));
      await tester.pumpAndSettle();
      expect(find.textContaining('0911222333'), findsNothing);
      Navigator.of(tester.element(find.text('Ông Nội'))).pop();
      await tester.pumpAndSettle();

      // Kiểm tra StudentProfileView cho phép Phụ huynh bấm hiện mã BHYT của con mình.
      final childBloc = _MockChildSelectorBloc();
      final healthBloc = _MockStudentHealthBloc();
      const child = StudentSummary(id: 's1', fullName: 'Bé Minh Anh', className: 'Mầm 1');
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [child], selectedId: 's1'));
      when(() => healthBloc.state).thenReturn(
        const StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: StudentDetail(summary: child, healthInsuranceCode: 'GD4791234567890'),
        ),
      );

      await tester.pumpWidget(
        _wrap(
          MultiBlocProvider(
            providers: [
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<StudentHealthBloc>.value(value: healthBloc),
            ],
            child: const StudentProfileView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mặc định bị che:
      expect(find.text('GD4791234567890'), findsNothing);
      // Có nút hiện thông tin nhạy cảm (visibility_outlined):
      final revealIcon = find.byIcon(Icons.visibility_outlined);
      expect(revealIcon, findsOneWidget);
      await tester.ensureVisible(revealIcon);
      await tester.tap(revealIcon);
      await tester.pump();
      expect(find.text('GD4791234567890'), findsOneWidget);
    },
  );
}
