import 'dart:async';
import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/network/auth_interceptor.dart';
import 'package:school_mobile/core/network/failure_mapper.dart';
import 'package:school_mobile/core/network/retry_policy.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/guard.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/expense_payroll_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_draft_memory.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_pickup_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_inventory_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/domain/repositories/staff_payroll_repository.dart';
import 'package:school_mobile/features/staff_payroll/domain/usecases/staff_payroll_usecases.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/tuition/data/repositories/tuition_repository_impl.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options, int callIndex) handler;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) {
    calls++;
    return handler(options, calls);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(int status, String body) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

class _MockPrefs extends Mock implements PreferencesStorage {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockAttendanceRepository extends Mock implements AttendanceRepository {}

class _MockTeacherHomeRepository extends Mock implements TeacherHomeRepository {}

class _MockStudentRepository extends Mock implements StudentRepository {}

class _MockDailyCareRepository extends Mock implements DailyCareRepository {}

class _MockLeaveRequestRepository extends Mock implements LeaveRequestRepository {}

class _MockChatRepository extends Mock implements ChatRepository {}

class _MockNotificationsRepository extends Mock implements NotificationsRepository {}

class _MockPersonalProfileRepository extends Mock implements PersonalProfileRepository {}

class _MockProfileRequestRepository extends Mock implements ProfileRequestRepository {}

class _MockStaffPayrollRepository extends Mock implements StaffPayrollRepository {}

class _MockAccountingOpsRepository extends Mock implements AccountingOpsRepository {}

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

class _MockStaffTimekeepingRepository extends Mock implements StaffTimekeepingRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

class _MockPushNotificationBloc extends MockBloc<PushNotificationEvent, PushNotificationState>
    implements PushNotificationBloc {}

class _ControllableTokenStorage implements TokenStorage {
  String? token;
  Completer<String?>? pendingRead;
  bool throwOnRead = false;

  @override
  Future<String?> readToken() async {
    if (throwOnRead) throw const AppException(StorageFailure(code: 'KEYSTORE_CORRUPTED'));
    if (pendingRead != null) return pendingRead!.future;
    return token;
  }

  @override
  Future<void> writeToken(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}

class _DelayedNotificationService implements SystemNotificationService {
  Completer<void>? showGate;
  final List<String> shownTitles = <String>[];

  @override
  String? activeConversationId;

  @override
  Stream<String> get onNotificationTapRoute => const Stream<String>.empty();

  @override
  Future<SystemNotificationPermission> getPermissionStatus() async => SystemNotificationPermission.granted;

  @override
  Future<SystemNotificationPermission> requestPermission() async => SystemNotificationPermission.granted;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> show({
    required int id,
    required SystemNotificationChannel channel,
    required String title,
    required String body,
    String? route,
    String? tag,
  }) async {
    shownTitles.add(title);
    if (showGate != null) await showGate!.future;
  }

  @override
  Future<void> cancelByTag(String tag, {int? id}) async {}

  @override
  Future<void> cancelAll() async {
    shownTitles.clear();
  }

  @override
  Future<String?> consumeInitialRoute() async => null;

  @override
  void dispose() {}
}

class _FakeAppUpdateRepo extends AppUpdateRepository {
  _FakeAppUpdateRepo({this.lastAutoCheckAt, required this.onCheck});

  @override
  String get currentVersion => '0.2.1';

  @override
  String? dismissedVersion;

  @override
  DateTime? lastAutoCheckAt;

  int calls = 0;
  final Future<Result<AppReleaseInfo?>> Function(Cancellation? cancellation) onCheck;

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) {
    calls++;
    return onCheck(cancellation);
  }

  @override
  Future<void> dismissVersion(String version) async => dismissedVersion = version;

  @override
  Future<void> markAutoChecked(DateTime at) async => lastAutoCheckAt = at;
}

void main() {
  setUpAll(() {
    registerFallbackValue(AttendanceStatus.present);
    registerFallbackValue(const AccountingMonth(year: 2026, month: 12));
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Test'));
    registerFallbackValue(const CareReportDraft(classroomId: 'cls-1', dateKey: '2026-12-07'));
    registerFallbackValue(
      const CorrectionRequestInput(
        workDate: '2026-12-07',
        adjustmentType: 'MISSING_CHECK_IN',
        requestedTime: '07:30',
        reason: 'Quên chấm công',
      ),
    );
  });

  group('HARDEN-01: AuthRepositoryImpl sessionGeneration race & bounded logout timeout', () {
    test(
      'restoreSession chậm (đang đợi Keychain) không được gọi /auth/me hoặc xóa JWT của phiên đăng nhập mới',
      () async {
        final tokens = _ControllableTokenStorage()..pendingRead = Completer<String?>();
        final prefs = _MockPrefs();
        when(() => prefs.setLastSchoolCode(any())).thenAnswer((_) async {});
        final events = SessionEvents();
        addTearDown(events.dispose);

        final adapter = _ScriptedAdapter((options, _) async {
          if (options.path.endsWith('/auth/login')) {
            return _jsonBody(
              200,
              '{"success":true,"token":"jwt-user-b","tenant":{"_id":"t1","code":"HOANANG-A","name":"Hoa Nắng","status":"active"},"user":{"_id":"u2","username":"userb","role":"teacher"}}',
            );
          }
          return _jsonBody(401, '{"code":"SESSION_REVOKED","message":"Thu hồi"}');
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
        final client = ApiClient(dio);
        final repo = AuthRepositoryImpl(
          remote: AuthRemoteDataSource(client),
          tokenStorage: tokens,
          preferences: prefs,
          apiClient: client,
          sessionEvents: events,
        );

        final staleRestoreFuture = repo.restoreSession();
        await Future<void>.delayed(Duration.zero);

        final loginRes = await repo.login(const LoginCredentials(username: 'userb', password: 'secret'));
        expect(loginRes.isSuccess, isTrue);
        expect(tokens.token, 'jwt-user-b');

        tokens.pendingRead!.complete('jwt-user-a');
        final staleRes = await staleRestoreFuture;
        expect(staleRes.failureOrNull, isA<CancelledFailure>());
        expect(tokens.token, 'jwt-user-b');
      },
    );

    test('logout khi mạng treo đen không khóa quá 6 giây và xóa ngay bộ nhớ nháp phiên', () async {
      final tokens = InMemoryTokenStorage();
      await tokens.writeToken('jwt-user-a');
      final prefs = _MockPrefs();
      when(() => prefs.setLastSchoolCode(any())).thenAnswer((_) async {});
      final events = SessionEvents();
      addTearDown(events.dispose);
      ChatDraftMemory.write('conv-1', 'Nháp nhạy cảm của User A');
      events.registerCacheClearer(ChatDraftMemory.clearAll);

      final logoutHang = Completer<ResponseBody>();
      final adapter = _ScriptedAdapter((options, _) {
        if (options.path.endsWith('/auth/logout')) return logoutHang.future;
        return Future.value(_jsonBody(200, '{"success":true}'));
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
      final client = ApiClient(dio);
      final repo = AuthRepositoryImpl(
        remote: AuthRemoteDataSource(client),
        tokenStorage: tokens,
        preferences: prefs,
        apiClient: client,
        sessionEvents: events,
      );

      final sw = Stopwatch()..start();
      final outcome = await repo.logout(allDevices: true);
      sw.stop();

      expect(sw.elapsed, lessThan(const Duration(seconds: 6)));
      expect(outcome.localSessionCleared, isTrue);
      expect(outcome.remoteRevocation, RemoteRevocationStatus.unconfirmed);
      expect(await tokens.readToken(), isNull);
      expect(ChatDraftMemory.read('conv-1'), isEmpty);
    });
  });

  group('HARDEN-02: RetryPolicyInterceptor clamps per-attempt timeout to totalDeadline', () {
    test(
      'lần retry cuối chỉ được cấp receiveTimeout/connectTimeout bằng phần ngân sách còn lại của totalDeadline',
      () async {
        var now = DateTime.utc(2026, 12, 7, 9, 0, 0);
        final seenReceiveTimeouts = <Duration?>[];
        final seenConnectTimeouts = <Duration?>[];

        final adapter = _ScriptedAdapter((options, call) async {
          seenReceiveTimeouts.add(options.receiveTimeout);
          seenConnectTimeouts.add(options.connectTimeout);
          if (call == 1) {
            now = now.add(const Duration(seconds: 22));
            throw DioException(requestOptions: options, type: DioExceptionType.receiveTimeout);
          }
          return _jsonBody(200, '{"success":true}');
        });

        final dio = Dio(
          BaseOptions(
            baseUrl: 'https://api.school.test/api/v1',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
          ),
        )..httpClientAdapter = adapter;
        dio.interceptors.add(
          RetryPolicyInterceptor(
            dio: dio,
            random: Random(0),
            now: () => now,
            totalDeadline: const Duration(seconds: 25),
            delay: (d) async => now = now.add(d),
          ),
        );

        final res = await dio.get<Object?>('/students');
        expect(res.statusCode, 200);
        expect(seenReceiveTimeouts, hasLength(2));
        expect(seenReceiveTimeouts[1], lessThanOrEqualTo(const Duration(seconds: 3)));
        expect(seenConnectTimeouts[1], lessThanOrEqualTo(const Duration(seconds: 3)));
      },
    );
  });

  group('HARDEN-03: AuthInterceptor, mapDioException & guardResult resilience', () {
    test(
      'AuthInterceptor bọc lỗi đọc Keystore thành StorageFailure (không biến thành NetworkFailure) và lọc CRLF',
      () async {
        final tokens = _ControllableTokenStorage()..throwOnRead = true;
        RequestOptions? capturedOptions;
        final adapter = _ScriptedAdapter((options, _) async {
          capturedOptions = options;
          return _jsonBody(200, '{"success":true}');
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))
          ..httpClientAdapter = adapter
          ..interceptors.add(
            AuthInterceptor(tokenStorage: tokens, apiUri: Uri.parse('https://api.school.test/api/v1')),
          );
        final client = ApiClient(dio);

        await expectLater(
          client.get('/students'),
          throwsA(
            isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'KEYSTORE_CORRUPTED')),
          ),
        );

        tokens
          ..throwOnRead = false
          ..token = '  jwt-clean\r\n ';
        await client.get('/students');
        expect(capturedOptions?.headers['Authorization'], 'Bearer jwt-clean');

        final mapped = mapDioException(
          DioException(
            requestOptions: RequestOptions(path: '/x'),
            error: const AppException(StorageFailure(code: 'KEYCHAIN_ERR')),
          ),
        );
        expect(mapped, const StorageFailure(code: 'KEYCHAIN_ERR'));
      },
    );

    test('guardResult bắt an toàn RangeError / ArgumentError / PlatformException thay vì làm treo BLoC', () async {
      final rangeRes = await guardResult<int>(() async => const <int>[][5]);
      expect(rangeRes.failureOrNull, isA<MalformedResponseFailure>());

      final platformRes = await guardResult<int>(
        () async => throw PlatformException(code: 'CHANNEL_BROKEN', message: '0901234567 lỗi kênh'),
      );
      expect(platformRes.failureOrNull, isA<Failure>());
    });
  });

  group('HARDEN-04: TuitionRepositoryImpl financial scope isolation', () {
    test('getInvoicePayments/Adjustments lọc bỏ bản ghi sai invoiceId và chặn ID rỗng không gọi mạng', () async {
      final client = _MockApiClient();
      final repo = TuitionRepositoryImpl(client);

      expect((await repo.getStudentInvoices('   ')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.getInvoicePayments('')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.getInvoiceAdjustments(' ')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.getPaymentReceipt('')).failureOrNull, isA<ValidationFailure>());
      verifyZeroInteractions(client);

      when(
        () => client.get(ApiEndpoints.paymentsByInvoice('inv-1'), cancellation: any(named: 'cancellation')),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'p1', 'invoiceId': 'inv-1', 'receiptNumber': 'PT-1', 'amount': 1000000, 'method': 'cash'},
            {
              '_id': 'p-leak',
              'invoiceId': 'inv-other-child',
              'receiptNumber': 'PT-9',
              'amount': 2000000,
              'method': 'cash',
            },
          ],
        },
      );
      when(
        () => client.get(ApiEndpoints.invoiceAdjustments('inv-1'), cancellation: any(named: 'cancellation')),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'a1', 'invoiceId': 'inv-1', 'type': 'discount', 'amount': 200000, 'reason': 'Giảm học phí'},
            {'_id': 'a-leak', 'invoiceId': 'inv-other', 'type': 'refund', 'amount': 500000, 'reason': 'Rò rỉ'},
          ],
        },
      );

      // AUD-03 fail-closed upgrade: mixed response containing cross-invoice record MUST fail closed with ForbiddenFailure.
      expect((await repo.getInvoicePayments('inv-1')).failureOrNull, isA<ForbiddenFailure>());
      expect((await repo.getInvoiceAdjustments('inv-1')).failureOrNull, isA<ForbiddenFailure>());
    });
  });

  group('HARDEN-05: AppUpdateBloc & SessionEvents concurrency and negative clock-skew protection', () {
    test(
      'AppUpdateAutoCheckRequested không hủy lượt kiểm tra thủ công đang bay và tự phục hồi khi đồng hồ lùi',
      () async {
        final manualGate = Completer<Result<AppReleaseInfo?>>();
        final now = DateTime.utc(2026, 12, 7, 10, 0);
        final repo = _FakeAppUpdateRepo(lastAutoCheckAt: DateTime.utc(2028, 1, 1), onCheck: (_) => manualGate.future);
        final bloc = AppUpdateBloc(repository: repo, now: () => now);
        addTearDown(bloc.close);

        bloc.add(const AppUpdateAutoCheckRequested());
        await Future<void>.delayed(Duration.zero);
        expect(repo.calls, 1);

        const release = AppReleaseInfo(
          tagName: 'v0.3.0',
          version: '0.3.0',
          releaseNotes: 'Bản mới',
          htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.3.0',
        );
        manualGate.complete(const Result.success(release));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        final secondManualGate = Completer<Result<AppReleaseInfo?>>();
        final repo2 = _FakeAppUpdateRepo(onCheck: (_) => secondManualGate.future);
        final bloc2 = AppUpdateBloc(repository: repo2, now: () => now);
        addTearDown(bloc2.close);

        bloc2.add(const AppUpdateManualCheckRequested());
        await Future<void>.delayed(Duration.zero);
        expect(bloc2.state.isChecking, isTrue);

        bloc2.add(const AppUpdateAutoCheckRequested());
        await Future<void>.delayed(Duration.zero);
        secondManualGate.complete(const Result.success(null));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(bloc2.state.manualCheckResultTick, 1);
        expect(bloc2.state.manualStatus, AppUpdateManualStatus.upToDate);
      },
    );

    test('SessionEvents.notifyModuleGateDesync không bị khóa vĩnh viễn khi đồng hồ thiết bị lùi giờ', () async {
      var now = DateTime.utc(2026, 12, 7, 12, 0);
      final events = SessionEvents(clock: () => now);
      var count = 0;
      final sub = events.onModuleGateDesync.listen((_) => count++);
      addTearDown(() async {
        await sub.cancel();
        await events.dispose();
      });

      events.notifyModuleGateDesync();
      await Future<void>.delayed(Duration.zero);
      expect(count, 1);

      now = now.subtract(const Duration(hours: 1));
      events.notifyModuleGateDesync();
      await Future<void>.delayed(Duration.zero);
      expect(count, 2);
    });
  });

  group('HARDEN-06: UnreadBadgesBloc post-close OS notification suppression', () {
    test('đóng UnreadBadgesBloc khi đang hiển thị thông báo chậm KHÔNG được bắn tiếp banner của phiên cũ', () async {
      final notifRepo = _MockNotificationsRepository();
      final chatRepo = _MockChatRepository();
      final notifService = _DelayedNotificationService();
      var call = 0;
      when(
        () => notifRepo.getNotifications(
          page: 1,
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
              AppNotification(id: 'n1', title: 'Thông báo 1', message: 'Nội dung 1'),
              AppNotification(id: 'n2', title: 'Thông báo 2', message: 'Nội dung 2'),
            ],
            unreadCount: 2,
            page: 1,
            hasMore: false,
          ),
        );
      });

      final bloc = UnreadBadgesBloc(
        notificationsRepository: notifRepo,
        chatRepository: chatRepo,
        notificationService: notifService,
      );
      bloc.add(
        const UnreadSessionContextUpdated(
          role: UserRole.teacher,
          enabledModules: {'notifications'},
          moduleGateConfigured: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      notifService.showGate = Completer<void>();
      bloc.add(const UnreadBadgesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      await bloc.close();
      await notifService.cancelAll();
      notifService.showGate!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(notifService.shownTitles, isEmpty);
    });
  });

  group('HARDEN-07: NotificationsPage fail-closed student filter when unlinked/loading', () {
    testWidgets('Phụ huynh có 0 con liên kết (LoadStatus.empty) KHÔNG thấy thông báo gắn studentId / OTP của trẻ', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final childBloc = _MockChildSelectorBloc();
      final notifBloc = _MockNotificationsBloc();
      final pushBloc = _MockPushNotificationBloc();

      const parentSession = AuthSession(
        user: AuthUser(id: 'p1', username: '0901112222', role: UserRole.parent, rawRole: 'parent', fullName: 'Mẹ Bé'),
        tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Hoa Nắng', status: 'active'),
      );
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: parentSession));
      when(() => childBloc.state).thenReturn(const ChildSelectorState(status: LoadStatus.empty, children: []));
      when(() => pushBloc.state).thenReturn(const PushNotificationState());
      when(() => notifBloc.state).thenReturn(
        const NotificationsState(
          status: LoadStatus.success,
          items: [
            AppNotification(
              id: 'otp-leak',
              title: 'Mã OTP đón hộ',
              message: 'Mã xác nhận đón bé: 654321',
              metadata: {'studentId': 'unlinked-stu-1', 'otpChallengeId': 'ch-1'},
            ),
            AppNotification(
              id: 'school-wide',
              title: 'Thông báo nghỉ lễ toàn trường',
              message: 'Nhà trường nghỉ lễ theo lịch chung.',
            ),
          ],
          unreadCount: 2,
          page: 1,
          hasMore: false,
        ),
      );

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
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: const NotificationsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mã OTP đón hộ'), findsNothing);
      expect(find.text('Thông báo nghỉ lễ toàn trường'), findsOneWidget);
    });
  });

  group('HARDEN-08: TeacherCareBloc preserves afternoon draft on unknown-write refresh', () {
    test('timeout khi lưu sổ buổi chiều KHÔNG xóa mất nháp mới khi server đã có bản lưu buổi sáng cùng ngày', () async {
      final careRepo = _MockDailyCareRepository();
      final stuRepo = _MockStudentRepository();
      const dateKey = '2026-12-07';
      const morningReport = ClassCareReport(
        id: 'rep-1',
        classroomId: 'cls-1',
        dateKey: dateKey,
        content: CareContent(meals: 'Ăn sáng hết suất'),
      );

      when(
        () => careRepo.getClassCareReports('cls-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([morningReport]));
      when(
        () => stuRepo.getClassStudents(
          classroomId: 'cls-1',
          search: any(named: 'search'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          StudentPage(
            items: [StudentSummary(id: 'stu-1', fullName: 'Bé An', classroomId: 'cls-1')],
            page: 1,
            hasMore: false,
            total: 1,
          ),
        ),
      );
      when(
        () => careRepo.saveClassCareReport(any()),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

      final bloc = TeacherCareBloc(
        getReports: GetClassCareReports(careRepo),
        saveReport: SaveClassCareReport(careRepo),
        getStudents: GetClassStudents(stuRepo),
        today: () => dateKey,
      );
      addTearDown(bloc.close);

      bloc.add(const TeacherCareClassChanged('cls-1', loadDietaryAlerts: false));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      bloc
        ..add(const TeacherCareFieldChanged(CareField.sleep, 'Ngủ trưa 90 phút'))
        ..add(const TeacherCareNoteChanged('stu-1', 'Bé hơi ấm trán 37.3 độ'))
        ..add(const TeacherCareSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<TimeoutFailure>());

      bloc.add(const TeacherCareRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.draft?.content.sleep, 'Ngủ trưa 90 phút');
      expect(bloc.state.draft?.notes['stu-1'], 'Bé hơi ấm trán 37.3 độ');
      expect(bloc.state.isDirty, isTrue);
    });
  });

  group('HARDEN-09: Financial & operational monetary mapper strictness & payroll period verification', () {
    test('KitchenInventoryMapper, TuitionOpsMapper & ExpensePayrollMapper chặn số âm, chuỗi lỗi và NaN', () {
      expect(
        () => KitchenInventoryMapper.transaction({'_id': 'tx-1', 'type': 'import', 'totalAmount': 'sai-dinh-dang'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => KitchenInventoryMapper.inventoryLot({'_id': 'lot-1', 'costPerUnit': -5000}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TuitionOpsMapper.invoiceFromJson({'_id': 'inv-1', 'totalAmount': 4000000, 'paidAmount': -500000}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      final payroll = ExpensePayrollMapper.payrollFromJson({
        '_id': 'pr-1',
        'baseSalary': 8000000,
        'netSalary': 7500000,
        'actualWorkDays': 'NaN',
        'paidLeaveDays': 'Infinity',
      });
      expect(payroll.actualWorkDays.isFinite, isTrue);
      expect(payroll.actualWorkDays, 0);
      expect(payroll.paidLeaveDays.isFinite, isTrue);
    });

    test('MyPayrollBloc từ chối phiếu lương trả sai kỳ tháng/năm so với bộ lọc đang chọn', () async {
      final repo = _MockStaffPayrollRepository();
      when(() => repo.getMyPayroll(month: 12, year: 2026, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          MyPayrollData(
            employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Lan'),
            month: 10,
            year: 2026,
            payroll: PayrollSlip(
              id: 'slip-oct',
              month: 10,
              year: 2026,
              baseSalary: 9000000,
              netSalary: 8500000,
              actualWorkDays: 24,
              standardWorkDays: 26,
            ),
          ),
        ),
      );

      final bloc = MyPayrollBloc(GetMyPayroll(repo), clock: () => DateTime.utc(2026, 12, 7));
      addTearDown(bloc.close);
      bloc.add(const MyPayrollRequested(month: 12, year: 2026));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.status, LoadStatus.failure);
      expect(bloc.state.failure, isA<MalformedResponseFailure>());
      expect(bloc.state.payroll, isNull);
    });
  });

  group('HARDEN-10: Dead-network short-circuiting in SaveClassAttendance & TeacherHomeBloc', () {
    test('SaveClassAttendance ngắt vòng lặp PUT ngay sau TimeoutFailure đầu tiên thay vì khóa UI N×20s', () async {
      final repo = _MockAttendanceRepository();
      var updateCalls = 0;
      when(
        () => repo.update(
          any(),
          status: any(named: 'status'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async {
        updateCalls++;
        return const Result.failure(TimeoutFailure(isMutation: true));
      });

      final useCase = SaveClassAttendance(repo);
      final changes = [
        for (var i = 1; i <= 15; i++)
          AttendanceChange(studentId: 's$i', recordId: 'rec-$i', status: AttendanceStatus.present),
      ];
      final outcome = await useCase(classroomId: 'cls-1', dateKey: '2026-12-07', changes: changes);

      expect(updateCalls, 1);
      expect(outcome.rows, hasLength(15));
      expect(outcome.rows.first.status, RowSaveStatus.unknown);
      expect(outcome.rows.skip(1).every((r) => r.status == RowSaveStatus.notAttempted), isTrue);
    });

    test(
      'TeacherHomeBloc không gọi fallback getAttendanceClassOverview khi getClassOverview bị TimeoutFailure',
      () async {
        final repo = _MockTeacherHomeRepository();
        when(
          () => repo.getClassOverview('cls-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure()));
        when(
          () => repo.getPendingLeaves('cls-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getPickupOverview(
            'cls-1',
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupOverview(totalStudents: 20, presentCount: 18, departedCount: 0, waitingCount: 18),
          ),
        );
        when(
          () => repo.getTodayCareOverview(
            'cls-1',
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(TodayCareOverview(hasSentClassReport: false)));
        when(
          () => repo.getDietaryAlerts('cls-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(DietaryAlertsOverview(classroomName: 'Mầm 1', count: 0)));
        when(
          () => repo.getUnreadNotificationCount(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(0));
        when(
          () => repo.getOperationalAlerts(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));

        final bloc = TeacherHomeBloc(repository: repo, clock: () => DateTime.utc(2026, 12, 7, 8));
        addTearDown(bloc.close);
        bloc.add(const TeacherHomeStarted('cls-1', className: 'Mầm 1', fallbackStudentCount: 20));
        await Future<void>.delayed(const Duration(milliseconds: 25));

        verifyNever(
          () => repo.getAttendanceClassOverview(
            any(),
            dateKey: any(named: 'dateKey'),
            canReadStudents: any(named: 'canReadStudents'),
            fallbackStudentCount: any(named: 'fallbackStudentCount'),
            className: any(named: 'className'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );
  });

  group('HARDEN-11 & HARDEN-12: Concurrent BLoC bucket races & offline unknown-write lock', () {
    test(
      'ClassStudentsBloc gõ rồi xóa nhanh ô tìm kiếm khi đang tải ban đầu KHÔNG bị kẹt vĩnh viễn ở loading',
      () async {
        final stuRepo = _MockStudentRepository();
        final attRepo = _MockAttendanceRepository();
        final firstLoad = Completer<Result<StudentPage>>();
        var calls = 0;
        when(
          () => stuRepo.getClassStudents(
            classroomId: 'cls-1',
            search: any(named: 'search'),
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) {
          calls++;
          if (calls == 1) return firstLoad.future;
          return Future.value(
            const Result.success(
              StudentPage(
                items: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'cls-1')],
                page: 1,
                hasMore: false,
                total: 1,
              ),
            ),
          );
        });
        when(
          () => attRepo.getClassAttendance(
            'cls-1',
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));

        final bloc = ClassStudentsBloc(
          getClassStudents: GetClassStudents(stuRepo),
          getClassAttendance: GetClassAttendance(attRepo),
          debounceDuration: const Duration(milliseconds: 20),
        );
        addTearDown(bloc.close);

        bloc.add(const ClassStudentsScopeChanged('cls-1', nutritionEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        expect(bloc.state.status, LoadStatus.loading);

        bloc
          ..add(const ClassStudentsSearchChanged('a'))
          ..add(const ClassStudentsSearchChanged(''));
        await Future<void>.delayed(const Duration(milliseconds: 45));

        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.students, hasLength(1));
      },
    );

    test('LeaveRequestListBloc hủy đơn của Bé A phản hồi trễ sau khi đổi sang Bé B KHÔNG rò lỗi sang Bé B', () async {
      final repo = _MockLeaveRequestRepository();
      final cancelGate = Completer<Result<void>>();
      when(
        () => repo.getLeaveRequests(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.cancelLeaveRequest('lr-a')).thenAnswer((_) => cancelGate.future);

      final bloc = LeaveRequestListBloc(
        GetLeaveRequests(repo),
        cancelLeaveRequest: CancelLeaveRequest(repo),
        canCancelPendingLeave: true,
      );
      addTearDown(bloc.close);

      bloc.add(const LeaveRequestListStarted(studentId: 'stu-a'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      bloc.add(const LeaveRequestCancelRequested('lr-a'));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const LeaveRequestListStarted(studentId: 'stu-b'));
      await Future<void>.delayed(const Duration(milliseconds: 15));

      cancelGate.complete(const Result.failure(TimeoutFailure(isMutation: true)));
      await Future<void>.delayed(const Duration(milliseconds: 15));

      expect(bloc.state.studentId, 'stu-b');
      expect(bloc.state.cancelFailure, isNull);
    });

    test('ChatContactsBloc & PersonalProfileBloc chặn GET cũ đến trễ ghi đè kết quả tìm kiếm / PUT mới', () async {
      final chatRepo = _MockChatRepository();
      final initialContactsGate = Completer<Result<List<ChatContact>>>();
      when(
        () => chatRepo.getContacts(search: null, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => initialContactsGate.future);
      when(
        () => chatRepo.getContacts(
          search: 'An',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          ChatContact(userId: 'u-an', fullName: 'Cô An', studentId: 's1', studentName: 'Bé An'),
        ]),
      );

      final contactsBloc = ChatContactsBloc(
        GetChatContacts(chatRepo),
        OpenConversation(chatRepo),
        searchDebounce: const Duration(milliseconds: 30),
      );
      addTearDown(contactsBloc.close);

      contactsBloc.add(const ChatContactsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      contactsBloc.add(const ChatContactsSearchChanged('An'));
      initialContactsGate.complete(
        const Result.success([
          ChatContact(userId: 'u-all-1', fullName: 'Cô Bình', studentId: 's2', studentName: 'Bé Bình'),
          ChatContact(userId: 'u-all-2', fullName: 'Cô Chi', studentId: 's3', studentName: 'Bé Chi'),
        ]),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(contactsBloc.state.contacts.map((c) => c.fullName), ['Cô An']);

      final profileRepo = _MockPersonalProfileRepository();
      final slowGet = Completer<Result<PersonalProfile>>();
      when(() => profileRepo.getMyProfile(cancellation: any(named: 'cancellation'))).thenAnswer((_) => slowGet.future);
      when(() => profileRepo.updateMyProfile(any())).thenAnswer(
        (_) async => const Result.success(
          PersonalProfile(userId: 'u1', username: 'ph', role: 'parent', fullName: 'Tên Đã Lưu Mới'),
        ),
      );

      final profileBloc = PersonalProfileBloc(
        getProfile: GetPersonalProfile(profileRepo),
        updateProfile: UpdatePersonalProfile(profileRepo),
      );
      addTearDown(profileBloc.close);

      profileBloc.add(const PersonalProfileStarted());
      await Future<void>.delayed(Duration.zero);
      profileBloc.add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Tên Đã Lưu Mới')));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      slowGet.complete(
        const Result.success(
          PersonalProfile(userId: 'u1', username: 'ph', role: 'parent', fullName: 'Tên Cũ Trước Lưu'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(profileBloc.state.profile?.fullName, 'Tên Đã Lưu Mới');
    });

    test('ProfileRequestFormBloc giữ nguyên khóa unknown-write khi bấm đối chiếu lúc vẫn mất mạng', () async {
      final stuRepo = _MockStudentRepository();
      final reqRepo = _MockProfileRequestRepository();
      const baseline = StudentDetail(
        summary: StudentSummary(id: 'stu-1', fullName: 'Bé An', classroomId: 'cls-1'),
      );
      var detailCall = 0;
      when(() => stuRepo.getStudentDetail('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
        detailCall++;
        if (detailCall == 1) return const Result.success(baseline);
        return const Result.failure(NetworkFailure());
      });
      when(
        () => reqRepo.createRequest(
          studentId: any(named: 'studentId'),
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

      final bloc = ProfileRequestFormBloc(
        getStudentDetail: GetStudentDetail(stuRepo),
        createRequest: CreateProfileChangeRequest(reqRepo),
      );
      addTearDown(bloc.close);

      bloc.add(const ProfileRequestFormStarted('stu-1'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      bloc.add(
        const ProfileRequestFormSubmitted(
          studentId: 'stu-1',
          input: ProfileChangeFormInput(
            address: '123 Đường Hoa Nắng',
            bloodType: 'O',
            allergiesRaw: 'Đậu phộng',
            diseaseNote: '',
            emergencyName: 'Mẹ Bé',
            emergencyPhone: '0901112222',
            authorizedPickers: [],
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.submitFailure, isA<TimeoutFailure>());

      bloc.add(const ProfileRequestFormReconcileRequested('stu-1'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.submitStatus, SubmitStatus.failure);
      expect(bloc.state.submitFailure, isNotNull);
    });
  });

  group('HARDEN-14 & HARDEN-17: Operational scope isolation, partial-error honesty & submitting guard', () {
    test(
      'AccountantTuitionBloc đổi lớp khi API hóa đơn lớp B lỗi KHÔNG hiển thị hóa đơn lớp A dưới bộ lọc lớp B',
      () async {
        final repo = _MockAccountingOpsRepository();
        const month = AccountingMonth(year: 2026, month: 12);
        const invClassA = AccountantInvoice(
          id: 'inv-a',
          studentId: 's-a',
          studentName: 'Bé Lớp A',
          classroomId: 'cls-a',
          className: 'Mầm A',
          period: '12-2026',
          tuitionBase: 3000000,
          mealFee: 0,
          busFee: 0,
          extraFee: 0,
          discount: 0,
          totalAmount: 3000000,
          paidAmount: 0,
          status: 'unpaid',
        );

        when(
          () => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));
        when(
          () => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: 'cls-a',
            status: any(named: 'status'),
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success(InvoicePageData(items: [invClassA], page: 1, limit: 50, total: 1, totalPages: 1)),
        );
        when(
          () => repo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: 'cls-b',
            status: any(named: 'status'),
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

        final bloc = AccountantTuitionBloc(repo, initialMonth: month);
        addTearDown(bloc.close);

        bloc.add(const AccountantTuitionClassroomChanged('cls-a'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.invoices.map((e) => e.id), ['inv-a']);

        bloc.add(const AccountantTuitionClassroomChanged('cls-b'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.classroomFilter, 'cls-b');
        expect(bloc.state.invoices, isEmpty);
      },
    );

    test('AccountantCashbookBloc hủy trang 2 cũ khi Refreshed hoàn tất giữa lúc đang tải thêm', () async {
      final repo = _MockAccountingOpsRepository();
      const month = AccountingMonth(year: 2026, month: 12);
      const totals = CashMethodTotals.empty;
      const entryOld = CashbookLedgerEntry(
        id: 'old-1',
        source: 'tuition',
        direction: 'in',
        amount: 1000,
        method: 'cash',
        party: 'Cũ',
      );
      const entryFresh = CashbookLedgerEntry(
        id: 'fresh-1',
        source: 'tuition',
        direction: 'in',
        amount: 2000,
        method: 'cash',
        party: 'Mới',
      );
      const entryStalePage2 = CashbookLedgerEntry(
        id: 'stale-p2',
        source: 'tuition',
        direction: 'in',
        amount: 500,
        method: 'cash',
        party: 'Trang 2 Cũ',
      );

      final page2Gate = Completer<Result<CashbookSnapshot>>();
      var page1Call = 0;
      when(
        () => repo.getCashbook(
          fromDateKey: any(named: 'fromDateKey'),
          toDateKey: any(named: 'toDateKey'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        final page = inv.namedArguments[#page] as int? ?? 1;
        if (page == 2) return page2Gate.future;
        page1Call++;
        return Future.value(
          Result.success(
            CashbookSnapshot(
              entries: [page1Call == 1 ? entryOld : entryFresh],
              daily: const [],
              overall: totals,
              totalEntries: 2,
              page: 1,
              totalPages: 2,
            ),
          ),
        );
      });
      when(
        () => repo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));
      when(
        () => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));
      when(
        () => repo.getPayrollAuditLogs(
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));

      final bloc = AccountantCashbookBloc(repo, initialMonth: month);
      addTearDown(bloc.close);

      bloc.add(const AccountantCashbookStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.cashbook?.entries.single.id, 'old-1');

      bloc.add(const AccountantCashbookMoreEntriesLoaded());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AccountantCashbookRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      page2Gate.complete(
        const Result.success(
          CashbookSnapshot(
            entries: [entryStalePage2],
            daily: [],
            overall: totals,
            totalEntries: 2,
            page: 2,
            totalPages: 2,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.cashbook?.entries.map((e) => e.id), ['fresh-1']);
    });

    test('ChefDailyBloc đổi sang ngày mới mà API lỗi KHÔNG giữ servingPlan của ngày cũ dưới ngày mới', () async {
      final repo = _MockKitchenOpsRepository();
      when(
        () => repo.getDailyServingPlan(
          dateKey: '2026-12-01',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          DailyServingPlan(
            dateKey: '2026-12-01',
            classBreakdown: [ClassroomServingPlan(classroomId: 'c1', className: 'Mầm 1', recommendedServings: 25)],
          ),
        ),
      );
      when(
        () => repo.getDailyServingPlan(
          dateKey: '2026-12-02',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getServingOperations(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getReconciliation(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getClassroomDietaryAlerts(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));

      final bloc = ChefDailyBloc(repo, clock: () => DateTime.utc(2026, 12, 1, 7));
      addTearDown(bloc.close);

      bloc.add(const ChefDailyLoaded(dateKey: '2026-12-01'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.servingPlan?.dateKey, '2026-12-01');

      bloc.add(const ChefDailyLoaded(dateKey: '2026-12-02'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.dateKey, '2026-12-02');
      expect(bloc.state.status, LoadStatus.failure);
      expect(bloc.state.servingPlan, isNull);
    });

    test('GuardDashboardBloc giữ nguyên lịch đón cũ và báo cảnh báo khi getScheduledPickups lỗi lúc refresh', () async {
      final repo = _MockGuardOpsRepository();
      var pickupCall = 0;
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getDashboard(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(GuardDashboardSummary(dateKey: '2026-12-07')));
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getIncidents(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardSupplierDelivery>[]));
      when(
        () => repo.getLiveScanEvents(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        pickupCall++;
        if (pickupCall == 1) {
          return const Result.success([
            GuardPickupRecord(
              id: 'pk-1',
              studentId: 'stu-1',
              pickupDate: '2026-12-07',
              picker: GuardPickupPicker(fullName: 'Ông Nội', relationship: 'Ông'),
              studentName: 'Bé An',
              className: 'Mầm 1',
              status: 'waiting',
            ),
          ]);
        }
        return const Result.failure(NetworkFailure());
      });

      final bloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 7, 16));
      addTearDown(bloc.close);

      bloc.add(const GuardDashboardLoaded());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.scheduledPickups, hasLength(1));

      bloc.add(const GuardDashboardRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.scheduledPickups, hasLength(1));
      expect(bloc.state.emergencyFailure, isA<NetworkFailure>());
    });

    test('MyTimekeepingBloc không xóa SubmitStatus.submitting khi MyTimekeepingRefreshed chạy song song', () async {
      final repo = _MockStaffTimekeepingRepository();
      final submitGate = Completer<Result<TimekeepingCorrection>>();
      when(
        () => repo.getMyTimekeeping(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(MyTimekeepingData(records: [], corrections: [])));
      when(
        () => repo.getAdjustments(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.submitCorrection(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => submitGate.future);

      final bloc = MyTimekeepingBloc(
        getMyTimekeeping: GetMyTimekeeping(repo),
        submitCorrection: SubmitTimekeepingCorrection(repo),
        repository: repo,
      );
      addTearDown(bloc.close);

      bloc.add(const MyTimekeepingLoaded());
      await Future<void>.delayed(const Duration(milliseconds: 15));

      bloc.add(
        const TimekeepingCorrectionSubmitted(
          CorrectionRequestInput(
            workDate: '2026-12-07',
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            reason: 'Máy chấm công mất điện',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.submitStatus, SubmitStatus.submitting);

      bloc.add(const MyTimekeepingRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.submitStatus, SubmitStatus.submitting);

      submitGate.complete(const Result.failure(CancelledFailure()));
      await Future<void>.delayed(Duration.zero);
    });
  });
}
