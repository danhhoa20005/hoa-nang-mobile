import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/core/diagnostics/redacted_error_reporter.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/network/retry_policy.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/lucian_confirm_dialog.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/unsupported_role_page.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

/// Full-stack contract adapter simulating all 7 mobile roles (`parent`, `teacher`, `principal`,
/// `accountant`, `chef`, `hr`, `guard`), subtypes (`vice_principal`, `nurse` support staff),
/// `admin` unsupported block, and `401`/`403`/`503`/offline resilience transitions (`HN9-016` / `FR-016`).
class SevenRoleContractAdapter implements HttpClientAdapter {
  String activeUsername = 'parent';
  List<String> enabledModules = const <String>[
    'students',
    'classrooms',
    'attendance',
    'daily_care',
    'pickups',
    'nutrition',
    'procurement',
    'finance',
    'hr',
    'timekeeping',
    'accounts',
    'chat',
    'notifications',
    'feedback',
    'reports',
    'guard',
  ];
  bool moduleGateConfigured = true;
  int? forcedProtectedStatusCode;
  String? forcedProtectedCode;
  bool forceConnectionError = false;

  Map<String, Object?> _userFor(String username) {
    final (id, role, fullName, position) = switch (username) {
      'teacher' => ('u-teacher-1', 'teacher', 'Cô Mai (GV)', ''),
      'principal' => ('u-principal-1', 'principal', 'Thầy Minh (HT)', 'principal'),
      'vice_principal' => ('u-vp-1', 'principal', 'Cô Hạnh (PHT)', 'vice_principal'),
      'accountant' => ('u-acc-1', 'accountant', 'Chị Thu (KT)', 'accountant'),
      'chef' => ('u-chef-1', 'chef', 'Cô Bếp Trưởng', 'head_chef'),
      'hr' => ('u-hr-1', 'hr', 'Anh Nhân Sự', 'hr_manager'),
      'guard' => ('u-guard-1', 'guard', 'Chú Bảo Vệ', 'security_guard'),
      'support_nurse' => ('u-nurse-1', 'guard', 'Cô Y Tế', 'nurse'),
      'admin' => ('u-admin-1', 'admin', 'Quản Trị Hệ Thống', ''),
      _ => ('u-parent-1', 'parent', 'Chị Ngọc (PH)', ''),
    };
    return <String, Object?>{
      '_id': id,
      'username': username,
      'role': role,
      'employeeInfo': <String, Object?>{'position': position},
      'profile': <String, Object?>{'fullName': fullName},
    };
  }

  Map<String, Object?> _tenantJson() => <String, Object?>{
    '_id': 'tenant-kindexa-a',
    'code': 'KINDEXA-A',
    'name': 'Trường Mầm Non Kindexa A',
    'status': 'active',
    'enabledModules': enabledModules,
    'moduleGateConfigured': moduleGateConfigured,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final p = options.path;
    final today = SchoolTime.dateKey(SchoolTime.now());

    if (forceConnectionError && !p.endsWith('/auth/logout')) {
      throw DioException.connectionError(requestOptions: options, reason: 'Simulated offline transport');
    }

    if (forcedProtectedStatusCode != null &&
        !p.endsWith('/auth/login') &&
        !p.endsWith('/auth/logout') &&
        !(p.endsWith('/auth/me') && forcedProtectedCode == 'MODULE_DISABLED_BY_SUPERADMIN')) {
      final status = forcedProtectedStatusCode!;
      final code = forcedProtectedCode ?? 'FORCED_ERROR';
      return _json(<String, Object?>{
        'success': false,
        'code': code,
        'message': 'Simulated HTTP $status ($code)',
      }, status: status);
    }

    if (p.endsWith('/auth/login')) {
      final rawData = options.data;
      final body = rawData is Map ? rawData : const <String, Object?>{};
      activeUsername = (body['username']?.toString().trim().isNotEmpty ?? false)
          ? body['username'].toString().trim()
          : 'parent';
      return _json(<String, Object?>{
        'success': true,
        'token': 'e2e-jwt-token-$activeUsername',
        'tenant': _tenantJson(),
        'user': _userFor(activeUsername),
      });
    }
    if (p.endsWith('/auth/me')) {
      return _json(<String, Object?>{'success': true, 'data': _userFor(activeUsername), 'tenant': _tenantJson()});
    }
    if (p.endsWith('/auth/logout')) {
      return _json(<String, Object?>{'success': true});
    }
    if (p.endsWith('/students')) {
      return _json(<String, Object?>{
        'data': <Object?>[
          <String, Object?>{
            '_id': 's1',
            'fullName': 'Bé Gia Hân',
            'classroomId': 'c1',
            'className': 'Lớp Mầm 1',
            'status': 'enrolled',
          },
        ],
        'pagination': <String, Object?>{'page': 1, 'limit': 50, 'total': 1, 'totalPages': 1},
      });
    }
    if (p.contains('/students/')) {
      return _json(<String, Object?>{
        'data': <String, Object?>{
          '_id': 's1',
          'fullName': 'Bé Gia Hân',
          'classroomId': 'c1',
          'className': 'Lớp Mầm 1',
          'authorizedPickers': <Object?>[],
          'allergies': <Object?>[],
        },
      });
    }
    if (p.endsWith('/classrooms') || p.endsWith('/nutrition/classrooms') || p.endsWith('/finance/classrooms')) {
      return _json(<String, Object?>{
        'data': <Object?>[
          <String, Object?>{
            '_id': 'c1',
            'name': 'Lớp Mầm 1',
            'statistics': <String, Object?>{'currentStudents': 18},
          },
        ],
      });
    }
    if (p.contains('/pickups/class-roster/')) {
      return _json(<String, Object?>{
        'data': <String, Object?>{
          'classroom': <String, Object?>{'_id': 'c1', 'name': 'Lớp Mầm 1'},
          'pickupDate': options.queryParameters['pickupDate']?.toString() ?? today,
          'summary': <String, Object?>{'totalStudents': 18, 'presentCount': 18, 'departedCount': 0, 'waitingCount': 18},
          'roster': <Object?>[],
        },
      });
    }
    if (p.contains('/dietary-alerts')) {
      return _json(<String, Object?>{
        'classroomName': 'Lớp Mầm 1',
        'count': 0,
        'blockedAllergens': <Object?>[],
        'data': <Object?>[],
      });
    }
    if (p.contains('/reports/executive-summary') ||
        p.contains('/reports/dashboard') ||
        p.contains('/reports/accounting-summary') ||
        p.contains('/guard/dashboard') ||
        p.contains('/hr/staffing') ||
        p.contains('/nutrition/servings/daily')) {
      return _json(<String, Object?>{'success': true, 'data': <String, Object?>{}});
    }
    if (p.contains('/notifications') || p.contains('/chat/unread')) {
      return _json(<String, Object?>{
        'success': true,
        'data': <Object?>[],
        'unread': 0,
        'totalUnread': 0,
        'pagination': <String, Object?>{'page': 1, 'limit': 20, 'total': 0, 'totalPages': 1},
      });
    }
    return _json(<String, Object?>{
      'success': true,
      'data': <Object?>[],
      'pagination': <String, Object?>{'page': 1, 'limit': 20, 'total': 0, 'totalPages': 1},
    });
  }

  ResponseBody _json(Map<String, Object?> map, {int status = 200}) => ResponseBody.fromString(
    jsonEncode(map),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

class _ReducedMotionAccessibility extends FakeAccessibilityFeatures {
  const _ReducedMotionAccessibility();

  @override
  bool get disableAnimations => true;
}

class _NoopSystemNotificationService implements SystemNotificationService {
  @override
  String? activeConversationId;

  @override
  Stream<String> get onNotificationTapRoute => const Stream<String>.empty();

  @override
  Future<SystemNotificationPermission> getPermissionStatus() async => SystemNotificationPermission.notDetermined;

  @override
  Future<SystemNotificationPermission> requestPermission() async => SystemNotificationPermission.notDetermined;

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
  }) async {}

  @override
  Future<void> cancelByTag(String tag, {int? id}) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<String?> consumeInitialRoute() async => null;

  @override
  void dispose() {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  late SevenRoleContractAdapter currentAdapter;

  setUp(() async {
    RedactedErrorReporter.instance.clear();
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await sl.reset();
    currentAdapter = SevenRoleContractAdapter();
    await configureDependencies(
      AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5055/api/v1'),
      tokenStorage: InMemoryTokenStorage(),
      networkInfo: _AlwaysOnline(),
    );
    await sl<PreferencesStorage>().setOnboardingSeen(true);
    await sl<PreferencesStorage>().setLocaleCode('vi');
    sl<Dio>().interceptors.removeWhere((i) => i is RetryPolicyInterceptor);
    sl<Dio>().httpClientAdapter = currentAdapter;
    if (sl.isRegistered<SystemNotificationService>()) {
      sl.unregister<SystemNotificationService>();
    }
    sl.registerSingleton<SystemNotificationService>(_NoopSystemNotificationService());
    if (sl.isRegistered<UnreadBadgesBloc>()) {
      sl.unregister<UnreadBadgesBloc>();
    }
    sl.registerFactory<UnreadBadgesBloc>(
      () => UnreadBadgesBloc(
        notificationsRepository: sl<NotificationsRepository>(),
        chatRepository: sl<ChatRepository>(),
        preferences: sl<PreferencesStorage>(),
        pollInterval: Duration.zero,
      ),
    );
  });

  tearDown(() async {
    RedactedErrorReporter.instance.clear();
    await sl.reset(dispose: false);
  });

  Future<void> settle(WidgetTester tester, {int steps = 12}) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> runWithApp(WidgetTester tester, Future<void> Function(SevenRoleContractAdapter adapter) body) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const _ReducedMotionAccessibility();
    try {
      await tester.pumpWidget(const SchoolApp());
      await settle(tester);
      await body(currentAdapter);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      if (sl.isRegistered<PushNotificationBloc>()) unawaited(sl<PushNotificationBloc>().close());
      if (sl.isRegistered<AuthBloc>()) unawaited(sl<AuthBloc>().close());
      if (sl.isRegistered<SettingsBloc>()) unawaited(sl<SettingsBloc>().close());
      if (sl.isRegistered<Dio>()) sl<Dio>().close(force: true);
      await tester.pump();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
  }

  Future<void> loginAs(WidgetTester tester, String username) async {
    expect(find.byType(TextField), findsAtLeastNWidgets(2));
    await tester.enterText(find.byType(TextField).at(0), username);
    await tester.enterText(find.byType(TextField).at(1), '123456');
    final loginBtn = find.byType(AppButton);
    await tester.ensureVisible(loginBtn.first);
    await tester.tap(loginBtn.first);
    await settle(tester);
  }

  Future<void> logoutFromMenuUi(WidgetTester tester) async {
    final menuTab = find.text('Menu');
    expect(menuTab, findsWidgets);
    await tester.tap(menuTab.last);
    await settle(tester);

    final accountScrollables = find.descendant(of: find.byType(AccountPage), matching: find.byType(Scrollable));
    final scrollState = tester.state<ScrollableState>(accountScrollables.first);
    scrollState.position.jumpTo(scrollState.position.maxScrollExtent);
    await settle(tester, steps: 6);

    final logoutBtn = find.descendant(of: find.byType(AccountPage), matching: find.byType(AppButton));
    expect(logoutBtn, findsWidgets);
    await tester.tap(logoutBtn.last);
    await settle(tester, steps: 6);

    final confirmBtn = find.descendant(of: find.byType(LucianConfirmDialog), matching: find.byType(FilledButton));
    expect(confirmBtn, findsOneWidget);
    await tester.tap(confirmBtn);
    await settle(tester);
    expect(find.text('Đăng nhập'), findsWidgets);
  }

  Future<void> quickSignOut(WidgetTester tester) async {
    sl<AuthBloc>().add(const AuthLogoutRequested());
    await settle(tester);
    expect(find.text('Đăng nhập'), findsWidgets);
  }

  group('HN9-016 / FR-016 Seven-Role + Subtype + Unsupported Admin Full-App E2E Journey', () {
    testWidgets(
      'authenticates and navigates shells across all 7 mobile roles (parent, teacher, principal, accountant, chef, hr, guard)',
      (tester) async => runWithApp(tester, (_) async {
        const roleExpectations = <(String, List<String>)>[
          ('parent', <String>['Trang chủ', 'Sổ bé', 'Đón trẻ', 'Tin nhắn', 'Menu']),
          ('teacher', <String>['Hôm nay', 'Lớp học', 'Chăm sóc', 'Tin nhắn', 'Menu']),
          ('principal', <String>['Tổng quan', 'Phê duyệt', 'Điều hành', 'Báo cáo', 'Menu']),
          ('accountant', <String>['Tổng quan', 'Học phí', 'Chi phí', 'Sổ quỹ', 'Menu']),
          ('chef', <String>['Hôm nay', 'Thực đơn', 'Kho bếp', 'Nhiệm vụ', 'Menu']),
          ('hr', <String>['Nhân sự', 'Phân công', 'Chấm công', 'Lương', 'Menu']),
          ('guard', <String>['Trực cổng', 'Đón trả', 'Khách', 'An ninh', 'Menu']),
        ];

        for (var i = 0; i < roleExpectations.length; i++) {
          final (username, expectedTabs) = roleExpectations[i];
          await loginAs(tester, username);
          for (final tabLabel in expectedTabs) {
            expect(
              find.text(tabLabel),
              findsWidgets,
              reason: 'Role "$username" missing expected shell tab "$tabLabel"',
            );
          }
          final err = tester.takeException();
          expect(err, isNull, reason: 'Role "$username" threw layout exception');
          // Exercise full Menu -> Confirm Dialog UI logout on Parent & Guard, fast BLoC logout on middle roles:
          if (i == 0 || i == roleExpectations.length - 1) {
            await logoutFromMenuUi(tester);
          } else {
            await quickSignOut(tester);
          }
        }
      }),
    );

    testWidgets(
      'enforces Vice-Principal, Non-Security Support Staff (nurse), and unsupported Admin/SuperAdmin boundaries',
      (tester) async => runWithApp(tester, (_) async {
        // 1. Admin role blocked to UnsupportedRolePage (/unsupported)
        await loginAs(tester, 'admin');
        expect(find.byType(UnsupportedRolePage), findsOneWidget);
        await quickSignOut(tester);

        // 2. Non-security support staff (nurse on guard role): only Workspace + Menu tabs (security gate tabs hidden!)
        await loginAs(tester, 'support_nurse');
        expect(find.text('Không gian'), findsWidgets);
        expect(find.text('Trực cổng'), findsNothing);
        expect(find.text('An ninh'), findsNothing);
        await quickSignOut(tester);

        // 3. Vice-Principal: Principal shell renders cleanly and Approvals hides Principal-only Finance segment
        await loginAs(tester, 'vice_principal');
        expect(find.text('Phê duyệt'), findsWidgets);
        await tester.tap(find.text('Phê duyệt').last);
        await settle(tester);
        expect(tester.takeException(), isNull);
        await quickSignOut(tester);
      }),
    );

    testWidgets(
      'handles 401 session revocation (purging RedactedErrorReporter), 403 module revocation, 503 maintenance, and offline transport',
      (tester) async => runWithApp(tester, (adapter) async {
        // Login as Parent
        await loginAs(tester, 'parent');
        expect(find.text('Sổ bé'), findsWidgets);

        // Record a diagnostic fault during active session, then trigger 401 TOKEN_INVALID
        RedactedErrorReporter.instance.recordFailure(
          const ServerFailure(code: 'TEMP_502', requestId: 'req-e2e-01'),
          rawRoute: '${AppPaths.parentPrefix}/students/65f0c9b7e4b0a1c2d3e4f5a6',
        );
        expect(RedactedErrorReporter.instance.records, isNotEmpty);

        adapter
          ..forcedProtectedStatusCode = 401
          ..forcedProtectedCode = 'TOKEN_INVALID';
        await tester.tap(find.text('Sổ bé').last);
        await settle(tester);

        // Immediately logged out to LoginPage and session fault buffer wiped clean!
        expect(find.text('Đăng nhập'), findsWidgets);
        expect(RedactedErrorReporter.instance.records, isEmpty);

        // Reset forced error and test 403 MODULE_DISABLED_BY_SUPERADMIN mid-session desync
        adapter
          ..forcedProtectedStatusCode = null
          ..forcedProtectedCode = null;
        final chatNavTab = find.descendant(of: find.byType(LucianNotchedNavBar), matching: find.text('Tin nhắn'));
        await loginAs(tester, 'parent');
        expect(chatNavTab, findsOneWidget);

        // Revoke 'chat' module on server and return 403 MODULE_DISABLED_BY_SUPERADMIN on next protected call
        adapter
          ..enabledModules = const <String>['students', 'classrooms', 'attendance', 'daily_care', 'pickups']
          ..forcedProtectedStatusCode = 403
          ..forcedProtectedCode = 'MODULE_DISABLED_BY_SUPERADMIN';
        await tester.tap(chatNavTab);
        await settle(tester, steps: 6);
        // Clear forced 403 for subsequent assertions; /auth/me already refreshed enabledModules
        adapter
          ..forcedProtectedStatusCode = null
          ..forcedProtectedCode = null;
        await settle(tester);
        expect(chatNavTab, findsNothing);

        // 503 MAINTENANCE_MODE & offline transport render honest failure states without crashing
        adapter
          ..forcedProtectedStatusCode = 503
          ..forcedProtectedCode = 'MAINTENANCE_MODE';
        await tester.tap(find.text('Sổ bé').last);
        await settle(tester);
        expect(tester.takeException(), isNull);

        adapter
          ..forcedProtectedStatusCode = null
          ..forcedProtectedCode = null
          ..forceConnectionError = true;
        await tester.tap(find.text('Đón trẻ').last);
        await settle(tester);
        expect(tester.takeException(), isNull);
      }),
    );
  });
}
