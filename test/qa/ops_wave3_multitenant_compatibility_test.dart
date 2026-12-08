import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/shell/selection_scope.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/failure_mapper.dart';
import 'package:school_mobile/core/network/retry_policy.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _FakeAuthRepo implements AuthRepository {
  Result<AuthSession?> nextRestore = const Result.success(null);
  int clearLocalCalls = 0;

  @override
  Future<Result<void>> changePassword({required String currentPassword, required String newPassword}) async =>
      const Result.success(null);

  @override
  Future<bool> clearLocalSession() async {
    clearLocalCalls++;
    return true;
  }

  @override
  Future<Result<AuthSession>> login(LoginCredentials credentials) async => const Result.failure(UnauthorizedFailure());

  @override
  Future<LogoutOutcome> logout({bool allDevices = false}) async =>
      const LogoutOutcome(localSessionCleared: true, remoteRevocation: RemoteRevocationStatus.confirmed);

  @override
  Future<Result<AuthSession?>> restoreSession() async => nextRestore;
}

class _FakeClassroomRepo implements ClassroomRepository {
  List<Classroom> items = const [];

  @override
  Future<Result<Map<String, ClassroomStudentDietFlag>>> getClassroomDietaryAlertMap(
    String classroomId, {
    Cancellation? cancellation,
  }) async => const Result.success({});

  @override
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation}) async => Result.success(items);
}

class _FakeStudentRepo implements StudentRepository {
  List<StudentSummary> items = const [];

  @override
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation}) async => Result.success(items);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthSession _buildSession({required String tenantId, required String userId, List<String> modules = const ['chat']}) =>
    AuthSession(
      user: AuthUser(
        id: userId,
        username: 'gv.test',
        role: UserRole.teacher,
        rawRole: 'teacher',
        fullName: 'Cô Giáo Kiểm Thử',
      ),
      tenant: Tenant(
        id: tenantId,
        code: 'HOANANG',
        name: 'Mầm non Hoa Nắng',
        status: 'active',
        moduleGateConfigured: true,
        enabledModules: modules,
      ),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  group('OPS-06 Backend Compatibility & Correlation Request ID', () {
    test(
      'OPS-NEW-010: HTTP 426 / CLIENT_UPDATE_REQUIRED maps to VersionIncompatibleFailure with sanitized requestId',
      () {
        final f = mapStatus(426, const <String, Object?>{
          'code': 'CLIENT_UPDATE_REQUIRED',
          'message': 'Phiên bản cũ không còn hỗ trợ',
          'requestId': 'req-20261208-abc123',
        });
        expect(f, isA<VersionIncompatibleFailure>());
        expect(f.code, 'CLIENT_UPDATE_REQUIRED');
        expect(f.requestId, 'req-20261208-abc123');

        // Sanitizer blocks JWT, email, VN phone, and CCCD smuggled inside x-request-id:
        expect(Failure.sanitizeRequestId('eyJhbGciOiJIUzI1NiJ9.payload.sig'), isNull);
        expect(Failure.sanitizeRequestId('user@school.edu.vn'), isNull);
        expect(Failure.sanitizeRequestId('0912345678'), isNull);
        expect(Failure.sanitizeRequestId('079200012345'), isNull);
        expect(Failure.sanitizeRequestId('trace:9f8e7d6c-01'), 'trace:9f8e7d6c-01');
      },
    );

    test('Incompatible/maintenance/unsupported statuses (410, 426, 501, 503 MAINTENANCE) never auto-retry', () {
      DioException badResp(int status, [Map<String, Object?>? data]) {
        final opts = RequestOptions(path: '/students', method: 'GET');
        return DioException(
          requestOptions: opts,
          type: DioExceptionType.badResponse,
          response: Response<Object?>(requestOptions: opts, statusCode: status, data: data),
        );
      }

      expect(RetryPolicyInterceptor.shouldRetry(badResp(426)), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(badResp(410)), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(badResp(501)), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(badResp(503, const {'code': 'MAINTENANCE_MODE'})), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(badResp(503, const {'code': 'CLIENT_UPDATE_REQUIRED'})), isFalse);
      expect(RetryPolicyInterceptor.shouldRetry(badResp(502)), isTrue);
      expect(UserRole.fromApi('future_unknown_role_v9'), UserRole.unsupported);
    });
  });

  group('OPS-07 SchoolTime Timezone Discipline & Multi-Tenant Scope Lifecycle', () {
    test('OPS-NEW-011: Formatters.time & dateTime do not double-add +7h on naive SchoolTime under TZ=UTC', () {
      final utcInstant = DateTime.utc(2026, 11, 30, 0, 35); // 07:35 Vietnam time
      final schoolWall = SchoolTime.toSchool(utcInstant); // naive 2026-11-30 07:35
      expect(Formatters.time(utcInstant), '07:35');
      expect(Formatters.time(schoolWall), '07:35');
      expect(Formatters.dateTime(schoolWall), '07:35 30/11/2026');
    });

    testWidgets('OPS-NEW-012: ClassScope & ChildScope fire onChanged on schoolYear rollover and child withdrawal', (
      tester,
    ) async {
      final classRepo = _FakeClassroomRepo()
        ..items = const [Classroom(id: 'cls_1', name: 'Lá 1', schoolYear: '2025-2026')];
      final childRepo = _FakeStudentRepo()
        ..items = const [StudentSummary(id: 'stu_1', fullName: 'Bé An', classroomId: 'cls_1', status: 'enrolled')];

      final classBloc = ClassSelectorBloc(GetMyClassrooms(classRepo))..add(const ClassSelectorStarted());
      final childBloc = ChildSelectorBloc(GetMyChildren(childRepo))..add(const ChildSelectorStarted());
      addTearDown(() async {
        await classBloc.close();
        await childBloc.close();
      });

      final observedSchoolYears = <String>[];
      final observedChildStatuses = <String>[];

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  ClassScope(
                    onChanged: (c) => observedSchoolYears.add(c.schoolYear),
                    builder: (_, c) => Text('YEAR:${c.schoolYear}'),
                  ),
                  ChildScope(
                    onChanged: (s) => observedChildStatuses.add(s.status),
                    builder: (_, s) => Text('STATUS:${s.status}'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      classRepo.items = const [Classroom(id: 'cls_1', name: 'Lá 1', schoolYear: '2026-2027')];
      childRepo.items = const [
        StudentSummary(id: 'stu_1', fullName: 'Bé An', classroomId: 'cls_1', status: 'withdrawn'),
      ];
      classBloc.add(const ClassSelectorRefreshed());
      childBloc.add(const ChildSelectorRefreshed());
      await tester.pumpAndSettle();

      expect(observedSchoolYears, contains('2026-2027'));
      expect(observedChildStatuses, contains('withdrawn'));
    });

    test(
      'OPS-NEW-014a & Module Revocation: live TenantModules revocation blocks deep links & tenant drift fails closed',
      () async {
        final repo = _FakeAuthRepo()
          ..nextRestore = Result.success(_buildSession(tenantId: 'tenant_A', userId: 'u_1', modules: const ['chat']));
        final events = SessionEvents();
        addTearDown(events.dispose);

        final bloc = AuthBloc(login: LoginUseCase(repo), repository: repo, sessionEvents: events);
        addTearDown(bloc.close);

        bloc.add(const AuthStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.status, AuthStatus.authenticated);
        expect(resolveRedirect(bloc.state, '/teacher/chat'), isNull);

        // 1. Live TenantModules revocation (403 MODULE_DISABLED_BY_SUPERADMIN -> onModuleGateDesync):
        repo.nextRestore = Result.success(_buildSession(tenantId: 'tenant_A', userId: 'u_1', modules: const []));
        events.notifyModuleGateDesync();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.session?.tenant.enabledModules, isEmpty);
        expect(resolveRedirect(bloc.state, '/teacher/chat'), '/module-unavailable');

        // 2. Cross-tenant drift on /auth/me MUST fail closed and wipe local session immediately:
        repo.nextRestore = Result.success(_buildSession(tenantId: 'tenant_B', userId: 'u_1'));
        bloc.add(const AuthSessionRevalidated());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.clearLocalCalls, 1);
        expect(bloc.state.status, AuthStatus.unauthenticated);
        expect(bloc.state.sessionExpiredFailure?.code, 'TENANT_MISMATCH');
      },
    );
  });
}
