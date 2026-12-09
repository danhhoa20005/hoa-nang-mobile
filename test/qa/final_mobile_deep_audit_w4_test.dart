import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_inventory_safety_page.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/day_menu_card.dart';
import 'package:school_mobile/features/parent_home/data/repositories/parent_home_repository_impl.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_status_hero.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_catalog.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _NonlinearAccessibilityTextScaler extends TextScaler {
  const _NonlinearAccessibilityTextScaler();

  @override
  double get textScaleFactor => 2.0;

  @override
  double scale(double fontSize) {
    // Simulates iOS/Android 14+ nonlinear accessibility curve:
    // small body text (<=14pt) scales 2.0x, large display headings (>=24pt) scale 1.5x.
    if (fontSize >= 24.0) return fontSize * 1.5;
    return fontSize * 2.0;
  }
}

class _FakeConnectivity extends Fake implements Connectivity {
  _FakeConnectivity(this._stream);

  final Stream<List<ConnectivityResult>> _stream;
  Completer<List<ConnectivityResult>>? initialCheckGate;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => _stream;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() {
    if (initialCheckGate != null) return initialCheckGate!.future;
    return Future<List<ConnectivityResult>>.value(const [ConnectivityResult.wifi]);
  }
}

class _MockApiClient extends Mock implements ApiClient {}

class _MockChatRepository extends Mock implements ChatRepository {}

class _MockAccountingOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const RecordPaymentInput(invoiceId: 'x', amount: 1000, method: 'cash'));
  });

  setUp(() {
    AppLocale.setLanguageCode('vi');
  });

  tearDown(() async {
    await sl.reset();
  });

  group('Wave 4 Deep Audit Reproduction & Regression (AUD-13, AUD-15, R01..R28 NEW-xxx)', () {
    test('A13-T02: AppTextScale.clampToMinimum preserves nonlinear accessibility curves and does not cap OS >2.6x', () {
      const nonlinear = _NonlinearAccessibilityTextScaler();
      final effective = AppTextScale.clampToMinimum(nonlinear, extraFactor: 1.0);

      // Small text scales 2.0x (14 -> 28), while 28pt heading preserves nonlinear 1.5x (28 -> 42, NOT flattened 56).
      expect(effective.scale(14.0), closeTo(28.0, 1e-4));
      expect(effective.scale(28.0), closeTo(42.0, 1e-4));

      // High OS accessibility scale (3.0x) must not be artificially capped down to 2.6x.
      final highOs = AppTextScale.clampToMinimum(const TextScaler.linear(3.0), extraFactor: 1.0);
      expect(highOs.scale(14.0), closeTo(42.0, 1e-4));

      // Minimum floor 0.88x is still strictly enforced across all font sizes.
      final shrunk = AppTextScale.clampToMinimum(const TextScaler.linear(0.7), extraFactor: 0.88);
      expect(shrunk.scale(14.0), closeTo(14.0 * AppTextScale.minAllowedFactor, 1e-4));
    });

    testWidgets('A13-T01 & NEW-001 & NEW-013 & NEW-N03: 320x568 @ 200% layout overflow & >=48dp retry touch target', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(const AuthState());
      whenListen(authBloc, const Stream<AuthState>.empty(), initialState: const AuthState());

      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // 1) SplashPage at 320x568 @ 200% must not overflow.
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            locale: const Locale('vi'),
            theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2.0), disableAnimations: true),
              child: child!,
            ),
            home: const SplashPage(),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // 2) DayMenuCard + ParentTodayStatusHero retry button >= 48dp at 320x568 @ 200%.
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(2.0), disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              children: [
                DayMenuCard(
                  day: DayMenu(
                    dayOfWeek: 'wednesday',
                    date: DateTime.utc(2026, 12, 9),
                    totalCalories: 1350,
                    breakfast: const MealEntry(dishes: ['Cháo cá hồi bí đỏ']),
                    morningSnack: const MealEntry(),
                    lunch: const LunchMeal(),
                    afternoonSnack: const MealEntry(),
                  ),
                  isToday: true,
                  onTap: () {},
                ),
                ParentTodayStatusHero(
                  attendance: const HomeSectionState<TodayAttendance>(
                    status: LoadStatus.success,
                    data: TodayAttendance(status: 'present'),
                  ),
                  todayPickup: const HomeSectionState<TodayPickupStatus>(
                    status: LoadStatus.failure,
                    failure: NetworkFailure(),
                  ),
                  showPickup: true,
                  onTap: () {},
                  onRetryPickup: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final l10n = lookupAppLocalizations(const Locale('vi'));
      final retryInkWell = find.ancestor(of: find.text(l10n.commonRetry), matching: find.byType(InkWell));
      expect(tester.getSize(retryInkWell.first).height, greaterThanOrEqualTo(48.0));
    });

    test(
      'A15-T01: ConnectivityNetworkInfo ignores stale initial checkConnectivity when stream already emitted offline',
      () async {
        final streamCtrl = StreamController<List<ConnectivityResult>>.broadcast();
        final fakeConn = _FakeConnectivity(streamCtrl.stream)..initialCheckGate = Completer<List<ConnectivityResult>>();
        final netInfo = ConnectivityNetworkInfo(fakeConn);

        final emissions = <bool>[];
        final sub = netInfo.onStatusChanged.listen(emissions.add);
        addTearDown(() async {
          await sub.cancel();
          await streamCtrl.close();
        });

        // Real-time stream immediately reports offline while initial checkConnectivity() is still in-flight!
        streamCtrl.add(const [ConnectivityResult.none]);
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(emissions, [false]);

        // Stale initial snapshot resolves late with old Wi-Fi state -> MUST NOT overwrite newer offline state!
        fakeConn.initialCheckGate!.complete(const [ConnectivityResult.wifi]);
        await Future<void>.delayed(const Duration(milliseconds: 15));
        expect(emissions, [false]);
      },
    );

    test(
      'NEW-014: TeacherHomeMapper.dietaryAlerts never reports count=0 when allergy records or blockedAllergens exist',
      () {
        final mapped = TeacherHomeMapper.dietaryAlerts({
          'classroomName': 'Lớp Mầm 1',
          'count': 0,
          'blockedAllergens': ['Đậu phộng'],
          'data': [
            {
              'studentId': 'stu-allergy-1',
              'studentName': 'Bé Minh An',
              'allergies': ['Đậu phộng'],
              'medicalNote': 'Sốc phản vệ',
            },
          ],
        });
        expect(mapped.alerts, hasLength(1));
        expect(mapped.count, greaterThanOrEqualTo(1));
      },
    );

    testWidgets(
      'NEW-P01 & NEW-RBAC-01 & NEW-004: TeacherPickupOtpSheet pop safety, kitchen_helper safety lock & principal menu',
      (tester) async {
        final otpBloc = _MockTeacherPickupOtpBloc();
        const otpState = TeacherPickupOtpState(
          selectedStudent: PickupStudentSearchItem(
            id: 'stu-1',
            fullName: 'Bé Minh Anh',
            studentCode: 'HS01',
            className: 'Mầm 1',
          ),
          requestStatus: SubmitStatus.failure,
          unknownOutcome: true,
        );
        when(() => otpBloc.state).thenReturn(otpState);
        whenListen(otpBloc, const Stream<TeacherPickupOtpState>.empty(), initialState: otpState);
        when(otpBloc.close).thenAnswer((_) async {});
        sl.registerFactory<TeacherPickupOtpBloc>(() => otpBloc);

        late BuildContext hostCtx;
        List<FacebookMenuShortcut> principalShortcuts = const [];
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (ctx) {
                hostCtx = ctx;
                principalShortcuts = FacebookAllShortcutsCatalog.forRole(ctx, UserRole.principal);
                return const Scaffold(body: SizedBox.shrink());
              },
            ),
          ),
        );

        final l10n = lookupAppLocalizations(const Locale('vi'));
        // NEW-004: Principal cannot submit personal staff leave -> shortcut must not appear.
        expect(principalShortcuts.any((s) => s.title == l10n.settingsStaffLeave), isFalse);

        // NEW-P01: Tapping reload status on unknown-write in TeacherPickupOtpSheet must NOT throw TypeError!
        final sheetFuture = showTeacherPickupOtpSheet(hostCtx);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l10n.attendanceReloadStatus));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.attendanceReloadStatus));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(await sheetFuture, isNull);

        // NEW-RBAC-01: kitchen_helper must not see enabled "Thêm mẫu lưu" action on ChefSafetyTab.
        final safetyBloc = _MockChefSafetyInventoryBloc();
        const safetyState = ChefSafetyInventoryState(status: LoadStatus.success, dateKey: '2026-12-08');
        when(() => safetyBloc.state).thenReturn(safetyState);
        whenListen(safetyBloc, const Stream<ChefSafetyInventoryState>.empty(), initialState: safetyState);

        await tester.pumpWidget(
          BlocProvider<ChefSafetyInventoryBloc>.value(
            value: safetyBloc,
            child: MaterialApp(
              locale: const Locale('vi'),
              theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: ChefInventorySafetyView(isKitchenHelper: true, now: DateTime.utc(2026, 12, 8, 2)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(l10n.kitchAddSampleAction), findsNothing);
      },
    );

    test(
      'NEW-010 & NEW-011 & NEW-F02: Blank classroomId/studentId never leaks unscoped multi-class/multi-child queries',
      () async {
        final client = _MockApiClient();
        final studentRepo = StudentRepositoryImpl(client);
        final parentHomeRepo = ParentHomeRepositoryImpl(client);
        final feedbackRepo = FeedbackRepositoryImpl(client);

        expect((await studentRepo.getClassStudents(classroomId: '   ')).failureOrNull, isA<ValidationFailure>());
        expect((await feedbackRepo.getFeedback(studentId: '  ')).failureOrNull, isA<ValidationFailure>());

        final unassignedMenu = await parentHomeRepo.getTodayMenu(classroomId: null, today: DateTime.utc(2026, 12, 8));
        final unassignedAnn = await parentHomeRepo.getRecentAnnouncements(classroomId: '  ');
        expect(unassignedMenu.isSuccess, isTrue);
        expect(unassignedMenu.valueOrNull, isNull);
        expect(unassignedAnn.valueOrNull, isEmpty);

        // Zero unscoped network calls allowed!
        verifyZeroInteractions(client);
      },
    );

    test(
      'NEW-C01: ChatThreadRefreshed during in-flight sendMessage does not deadlock message in DeliveryState.sending',
      () async {
        final chatRepo = _MockChatRepository();
        final sendCompleter = Completer<Result<ChatMessage>>();

        when(() => chatRepo.getConversation('conv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            Conversation(id: 'conv-1', otherUserId: 'gv-1', otherName: 'Cô Lan', studentId: 'stu-1', studentName: 'An'),
          ),
        );
        when(
          () => chatRepo.getMessages(
            'conv-1',
            before: any(named: 'before'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(MessageBatch(items: <ChatMessage>[], hasMore: false)));
        when(() => chatRepo.markRead('conv-1', upTo: any(named: 'upTo')))
            .thenAnswer((_) async => const Result.success(0));
        when(() => chatRepo.sendMessage('conv-1', 'Xin chào cô ạ')).thenAnswer((_) => sendCompleter.future);

        final bloc = ChatThreadBloc(
          getConversation: GetConversation(chatRepo),
          getMessages: GetMessages(chatRepo),
          sendMessage: SendMessage(chatRepo),
          editMessage: EditMessage(chatRepo),
          deleteMessage: DeleteMessage(chatRepo),
          markRead: MarkConversationRead(chatRepo),
          chatRepository: chatRepo,
          pollInterval: const Duration(minutes: 5),
        );
        addTearDown(bloc.close);

        bloc.add(const ChatThreadStarted(conversationId: 'conv-1', myUserId: 'p-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        bloc.add(const ChatMessageSubmitted('Xin chào cô ạ'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(bloc.state.isSending, isTrue);

        // Pull-to-refresh or external refresh runs while POST /messages is still in flight!
        bloc.add(const ChatThreadRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Now POST /messages resolves with the saved server message -> MUST NOT be orphaned in sending!
        sendCompleter.complete(
          Result.success(
            ChatMessage(
              id: 'msg-srv-1',
              senderId: 'p-1',
              body: 'Xin chào cô ạ',
              createdAt: DateTime.utc(2026, 12, 8, 4),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.isSending, isFalse);
        expect(bloc.state.items.single.message.id, 'msg-srv-1');
      },
    );

    test(
      'NEW-R22: AccountantTuitionBloc preserves writeRecoveryFailure lock when reconcile refresh fails offline',
      () async {
        final repo = _MockAccountingOpsRepo();
        const month = AccountingMonth(year: 2026, month: 12);

        when(() => repo.recordPayment(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(() => repo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            status: any(named: 'status'),
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure()));

        final bloc = AccountantTuitionBloc(repo, initialMonth: month);
        addTearDown(bloc.close);

        bloc.add(
          const AccountantTuitionPaymentRecorded(
            RecordPaymentInput(invoiceId: 'inv-1', amount: 1500000, method: 'transfer'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isNotNull);
        expect(bloc.state.canMutate, isFalse);
        expect(bloc.state.pendingPaymentReadSucceeded, isFalse);

        // Reconcile refresh while still offline -> writeRecoveryFailure MUST remain active!
        bloc.add(const AccountantTuitionRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.writeRecoveryFailure, isNotNull);
        expect(bloc.state.canMutate, isFalse);
        expect(bloc.state.pendingPaymentReadSucceeded, isFalse);
        verify(() => repo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation'))).called(1);
        verify(() => repo.recordPayment(any())).called(1);
      },
    );

    test('NEW-C02 & NEW-C03 & NEW-C04: Chat unknown-write blocks blind retry until refresh, unarchives on send & checks ID', () async {
      final chatRepo = _MockChatRepository();
      var sendCalls = 0;

      // NEW-C04: Mismatched conversation ID fails closed with ForbiddenFailure.
      when(() => chatRepo.getConversation('conv-mismatch', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          Conversation(
            id: 'conv-OTHER',
            otherUserId: 'gv-1',
            otherName: 'Cô Lan',
            studentId: 'stu-1',
            studentName: 'An',
          ),
        ),
      );
      when(
        () => chatRepo.getMessages(
          'conv-mismatch',
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(MessageBatch(items: <ChatMessage>[], hasMore: false)));

      final mismatchBloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        chatRepository: chatRepo,
        pollInterval: const Duration(minutes: 5),
      );
      addTearDown(mismatchBloc.close);
      mismatchBloc.add(const ChatThreadStarted(conversationId: 'conv-mismatch', myUserId: 'p-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(mismatchBloc.state.status, LoadStatus.failure);
      expect(mismatchBloc.state.failure, isA<ForbiddenFailure>());

      // NEW-C02 & NEW-C03: Archived thread + TimeoutFailure -> unknown -> retry blocked -> refresh -> failed -> retry unarchives.
      when(() => chatRepo.getConversation('conv-2', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          Conversation(
            id: 'conv-2',
            otherUserId: 'gv-1',
            otherName: 'Cô Lan',
            studentId: 'stu-1',
            studentName: 'An',
            archived: true,
          ),
        ),
      );
      when(
        () => chatRepo.getMessages(
          'conv-2',
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(MessageBatch(items: <ChatMessage>[], hasMore: false)));
      when(() => chatRepo.sendMessage('conv-2', 'Tin cần đối soát')).thenAnswer((_) async {
        sendCalls++;
        if (sendCalls == 1) return const Result.failure(TimeoutFailure(isMutation: true));
        return Result.success(
          ChatMessage(
            id: 'msg-srv-2',
            senderId: 'p-1',
            body: 'Tin cần đối soát',
            createdAt: DateTime.utc(2026, 12, 8, 5),
          ),
        );
      });

      final bloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        chatRepository: chatRepo,
        pollInterval: const Duration(minutes: 5),
      );
      addTearDown(bloc.close);

      bloc.add(const ChatThreadStarted(conversationId: 'conv-2', myUserId: 'p-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ChatMessageSubmitted('Tin cần đối soát'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final localKey = bloc.state.items.single.key;
      expect(bloc.state.items.single.delivery, DeliveryState.unknown);

      // Blind retry while DeliveryState.unknown must be ignored (no duplicate POST!).
      bloc.add(ChatMessageRetried(localKey));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sendCalls, 1);

      // Reconcile refresh sees message was NOT saved on server -> unlocks DeliveryState.failed.
      bloc.add(const ChatThreadRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.items.single.delivery, DeliveryState.failed);

      // Now manual retry succeeds and clears archived flag!
      bloc.add(ChatMessageRetried(localKey));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sendCalls, 2);
      expect(bloc.state.items.single.delivery, DeliveryState.sent);
      expect(bloc.state.conversation?.archived, isFalse);
      expect(bloc.state.archived, isFalse);
    });
  });
}
