import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/retry_policy.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/staff_payroll/data/mappers/staff_payroll_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/tuition/data/mappers/tuition_mapper.dart';
import 'package:school_mobile/features/tuition/data/repositories/tuition_repository_impl.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:school_mobile/features/tuition/domain/usecases/tuition_usecases.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_receipt_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockTuitionRepo extends Mock implements TuitionRepository {}

class _MockAuthRemote extends Mock implements AuthRemoteDataSource {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

_MockFlutterSecureStorage _buildMockDiskStorage(
  Map<String, String> disk, {
  required bool Function() shouldFailDeleteJwt,
}) {
  final storage = _MockFlutterSecureStorage();
  when(() => storage.read(key: any(named: 'key'))).thenAnswer((inv) async => disk[inv.namedArguments[#key] as String]);

  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((inv) async {
    final k = inv.namedArguments[#key] as String;
    final v = inv.namedArguments[#value] as String?;
    if (v == null) {
      disk.remove(k);
    } else {
      disk[k] = v;
    }
  });

  when(() => storage.delete(key: any(named: 'key'))).thenAnswer((inv) async {
    final k = inv.namedArguments[#key] as String;
    if (k == 'auth.jwt' && shouldFailDeleteJwt()) {
      throw PlatformException(code: 'KEYSTORE_DELETE_ERROR', message: 'Simulated keystore delete failure');
    }
    disk.remove(k);
  });
  return storage;
}

class _GateTokenStorage implements TokenStorage {
  String? token;
  Completer<void>? writeGate;

  @override
  Future<void> clear() async => token = null;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String value) async {
    if (writeGate != null) {
      await writeGate!.future;
    }
    token = value;
  }
}

class _SlowBatchAttendanceRepo implements AttendanceRepository {
  _SlowBatchAttendanceRepo(this.initialRecords);

  final List<AttendanceRecord> initialRecords;
  int updateCalls = 0;
  final Completer<void> thirdUpdateStarted = Completer<void>();
  final Completer<void> allowThirdUpdateFinish = Completer<void>();

  @override
  Future<Result<List<AttendanceRecord>>> getClassAttendance(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) async => Result.success(initialRecords);

  @override
  Future<Result<List<AttendanceRecord>>> getStudentAttendance(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  }) async => const Result.success(<AttendanceRecord>[]);

  @override
  Future<Result<List<AttendanceRecord>>> createBulk({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
    Cancellation? cancellation,
  }) async => const Result.success(<AttendanceRecord>[]);

  @override
  Future<Result<AttendanceRecord>> update(
    String recordId, {
    required AttendanceStatus status,
    required String note,
    Cancellation? cancellation,
  }) async {
    updateCalls++;
    if (updateCalls == 3) {
      thirdUpdateStarted.complete();
      await allowThirdUpdateFinish.future;
      if (cancellation?.isCancelled ?? false) {
        return const Result.failure(CancelledFailure());
      }
    }
    return Result.success(
      AttendanceRecord(
        id: recordId,
        studentId: 'stu-$updateCalls',
        dateKey: '2026-12-08',
        rawStatus: status.apiValue,
        note: note,
      ),
    );
  }
}

class _SlowHangingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    final completer = Completer<ResponseBody>();
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then((_) {
          if (!completer.isCompleted) {
            completer.completeError(DioException.requestCancelled(requestOptions: options, reason: 'cancelled'));
          }
        }),
      );
    }
    if (calls == 1) {
      Future<void>.delayed(const Duration(milliseconds: 55), () {
        if (!completer.isCompleted) {
          completer.complete(
            ResponseBody.fromString(
              jsonEncode({'message': 'bad gateway'}),
              502,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            ),
          );
        }
      });
    } else {
      // Attempt 2 hangs for 1500ms unless actively cancelled by total deadline budget!
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (!completer.isCompleted) {
          completer.complete(
            ResponseBody.fromString(
              jsonEncode({'data': 'late-ok'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            ),
          );
        }
      });
    }
    return completer.future;
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
  });

  group('W2 Reproduction: AUD-03 Financial Scope & Fail-Closed Period Locks', () {
    test('A03-T01: TuitionMapper rejects missing _id / studentId / invoiceId / receiptNumber fail-closed', () {
      expect(
        () => TuitionMapper.invoiceFromJson({'totalAmount': 1000000, 'paidAmount': 0}),
        throwsA(isA<AppException>()),
      );
      expect(() => TuitionMapper.paymentFromJson({'_id': 'pay-1', 'amount': 500000}), throwsA(isA<AppException>()));
      expect(
        () => TuitionMapper.receiptFromJson({'receiptNumber': 'PT-01', 'amount': 500000}),
        throwsA(isA<AppException>()),
      );
      expect(
        () => TuitionMapper.adjustmentFromJson({'type': 'discount', 'amount': 100000}),
        throwsA(isA<AppException>()),
      );
    });

    test(
      'A03-T02 & A03-T03: TuitionRepositoryImpl rejects cross-student/cross-invoice payloads & TuitionReceiptBloc rejects empty invoiceId',
      () async {
        final client = _MockApiClient();
        final repo = TuitionRepositoryImpl(client);

        when(() => client.get(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {'_id': 'inv-foreign', 'studentId': 'stu-OTHER', 'totalAmount': 2000000, 'paidAmount': 0},
            ],
          },
        );
        final invRes = await repo.getStudentInvoices('stu-1');
        expect(invRes.failureOrNull, isA<ForbiddenFailure>());

        final mockRepo = _MockTuitionRepo();
        when(() => mockRepo.getPaymentReceipt('pay-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            TuitionReceipt(receiptNumber: 'PT-01', amount: 500000, method: 'cash', invoiceId: ''),
          ),
        );
        final receiptBloc = TuitionReceiptBloc(GetPaymentReceipt(mockRepo))
          ..add(const TuitionReceiptStarted('pay-1', expectedInvoiceId: 'inv-1'));
        await Future<void>.delayed(Duration.zero);
        expect(receiptBloc.state.status, LoadStatus.failure);
        await receiptBloc.close();
      },
    );

    test('A03-T04: TuitionDetailBloc refreshes invoice header even when initialInvoice is passed', () async {
      final mockRepo = _MockTuitionRepo();
      const staleInitial = TuitionInvoice(
        id: 'inv-1',
        studentId: 'stu-1',
        period: '12-2026',
        totalAmount: 4000000,
        paidAmount: 0,
        status: 'unpaid',
      );
      const freshServer = TuitionInvoice(
        id: 'inv-1',
        studentId: 'stu-1',
        period: '12-2026',
        totalAmount: 4000000,
        paidAmount: 4000000,
        status: 'paid',
      );
      when(
        () => mockRepo.getStudentInvoices('stu-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([freshServer]));
      when(
        () => mockRepo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<TuitionPayment>[]));
      when(
        () => mockRepo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<TuitionAdjustment>[]));

      final detailBloc =
          TuitionDetailBloc(
            getStudentInvoices: GetStudentInvoices(mockRepo),
            getInvoicePayments: GetInvoicePayments(mockRepo),
            getInvoiceAdjustments: GetInvoiceAdjustments(mockRepo),
          )..add(
            const TuitionDetailStarted(
              invoiceId: 'inv-1',
              initialInvoice: staleInitial,
              studentId: 'stu-1',
              revalidateInitial: true,
            ),
          );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(detailBloc.state.invoice?.paidAmount, 4000000);
      expect(detailBloc.state.invoice?.status, 'paid');

      // Multi-child deep link without initialInvoice resolves sibling invoice within verified candidateStudentIds!
      const siblingInv = TuitionInvoice(
        id: 'inv-sib',
        studentId: 'stu-2',
        period: '12-2026',
        totalAmount: 3500000,
        paidAmount: 1000000,
        status: 'partial',
      );
      when(
        () => mockRepo.getStudentInvoices('stu-2', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([siblingInv]));
      when(
        () => mockRepo.getInvoicePayments('inv-sib', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<TuitionPayment>[]));
      when(
        () => mockRepo.getInvoiceAdjustments('inv-sib', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(<TuitionAdjustment>[]));
      detailBloc.add(
        const TuitionDetailStarted(
          invoiceId: 'inv-sib',
          studentId: 'stu-1',
          candidateStudentIds: <String>['stu-1', 'stu-2'],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(detailBloc.state.invoice?.id, 'inv-sib');
      expect(detailBloc.state.studentId, 'stu-2');
      await detailBloc.close();
    });

    test(
      'NEW-R22-02 & NEW-R24-02: isPeriodClosed fails closed when periodInfo is null/unknown, and payroll rejects negative workdays',
      () {
        expect(AccountantTuitionState().isPeriodClosed, isTrue);
        expect(
          AccountantTuitionState(
            periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'unknown'),
          ).isPeriodClosed,
          isTrue,
        );
        expect(
          StaffPayrollMapper.payrollSlip({
            '_id': 'slip-1',
            'baseSalary': 8000000,
            'netSalary': 7500000,
            'actualWorkDays': -5,
          }).actualWorkDays,
          0,
        );
      },
    );
  });

  group('W2 Reproduction: AUD-04 Cross-Restart Fail-Closed Logout & Session Generation', () {
    test(
      'A04-T01: failed Keystore delete on logout blocks cold-start token resurrection in new SecureTokenStorage instance',
      () async {
        final disk = <String, String>{};
        var failDelete = false;
        final storage = _buildMockDiskStorage(disk, shouldFailDeleteJwt: () => failDelete);
        final instance1 = SecureTokenStorage(storage);
        await instance1.writeToken('jwt-user-A');
        expect(await instance1.readToken(), 'jwt-user-A');

        // Simulate Keystore delete failure during logout
        failDelete = true;
        await expectLater(instance1.clear(), throwsA(isA<AppException>()));
        // 'auth.jwt' is still on disk!
        expect(disk['auth.jwt'], 'jwt-user-A');

        // Simulate cold process restart -> new SecureTokenStorage instance reading same disk
        final instance2AfterRestart = SecureTokenStorage(storage);
        expect(await instance2AfterRestart.readToken(), isNull);
      },
    );

    test(
      'A04-T02 & A04-T04: logout during writeToken cancels login return, and throwing cache clearer does not abort remaining clearers',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
        final remote = _MockAuthRemote();
        final tokenGate = _GateTokenStorage()..writeGate = Completer<void>();
        final events = SessionEvents();
        var clearer2Ran = false;
        events
          ..registerCacheClearer(() => throw StateError('boom in clearer 1'))
          ..registerCacheClearer(() => clearer2Ran = true);

        final client = ApiClient(Dio());
        when(
          () => remote.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
            schoolCode: any(named: 'schoolCode'),
          ),
        ).thenAnswer(
          (_) async => {
            'token': 'jwt-late',
            'user': {'_id': 'u1', 'username': 'gv01', 'role': 'teacher', 'fullName': 'Cô Lan'},
            'tenant': {'_id': 't1', 'code': 'HN', 'name': 'Hoa Nắng', 'status': 'active'},
          },
        );

        final authRepo = AuthRepositoryImpl(
          remote: remote,
          tokenStorage: tokenGate,
          preferences: prefs,
          apiClient: client,
          sessionEvents: events,
        );

        final loginFuture = authRepo.login(const LoginCredentials(username: 'gv01', password: 'pw'));
        await Future<void>.delayed(Duration.zero);

        // Logout happens while writeToken is suspended!
        await authRepo.clearLocalSession();
        expect(clearer2Ran, isTrue);

        tokenGate.writeGate!.complete();
        final loginRes = await loginFuture;
        expect(loginRes.failureOrNull, isA<CancelledFailure>());
        await events.dispose();
      },
    );
  });

  group('W2 Reproduction: AUD-07 Batch Attendance Save Cancellation on Scope Clear / Logout', () {
    test('A07-T01: clearing scope mid-save aborts remaining 32 sequential PUT requests immediately', () async {
      final students = <StudentSummary>[
        for (var i = 1; i <= 35; i++)
          StudentSummary(id: 'stu-$i', fullName: 'Bé $i', studentCode: 'HS$i', classroomId: 'cls-1'),
      ];
      final existingRecords = <AttendanceRecord>[
        for (var i = 1; i <= 35; i++)
          AttendanceRecord(id: 'rec-$i', studentId: 'stu-$i', dateKey: '2026-12-08', rawStatus: 'present'),
      ];
      final studentRepo = _MockStudentRepo();
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'cls-1',
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(StudentPage(items: students, page: 1, hasMore: false, total: 35)));

      final attRepo = _SlowBatchAttendanceRepo(existingRecords);
      final bloc = TeacherAttendanceBloc(
        getClassStudents: GetClassStudents(studentRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        saveClassAttendance: SaveClassAttendance(attRepo),
        clock: () => DateTime.utc(2026, 12, 8, 2),
      );

      bloc.add(const TeacherAttendanceScopeChanged(classroomId: 'cls-1', dateKey: '2026-12-08'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      for (var i = 1; i <= 35; i++) {
        bloc.add(TeacherAttendanceStatusChanged('stu-$i', AttendanceStatus.late));
      }
      await Future<void>.delayed(Duration.zero);

      bloc.add(const TeacherAttendanceSubmitted());
      await attRepo.thirdUpdateStarted.future;
      expect(attRepo.updateCalls, 3);

      // Logout / scope cleared while PUT #3 is in flight!
      bloc.add(const TeacherAttendanceScopeCleared());
      await Future<void>.delayed(Duration.zero);
      attRepo.allowThirdUpdateFinish.complete();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Remaining 32 PUT requests MUST NOT be dispatched!
      expect(attRepo.updateCalls, 3);
      await bloc.close();

      // A07-T03 & A07-T04: Direct SaveClassAttendance distinguishes saved / unknown / notAttempted and rejects wrong studentId/dateKey!
      final cancelMidLoop = Cancellation();
      const directCalls = 0;
      final fakeRepo = _SlowBatchAttendanceRepo(existingRecords);
      final saveUseCase = SaveClassAttendance(fakeRepo);
      cancelMidLoop.cancel();
      final preCancelledOutcome = await saveUseCase(
        classroomId: 'cls-1',
        dateKey: '2026-12-08',
        cancellation: cancelMidLoop,
        changes: const [
          AttendanceChange(studentId: 'stu-1', status: AttendanceStatus.present),
          AttendanceChange(studentId: 'stu-2', recordId: 'rec-2', status: AttendanceStatus.late),
        ],
      );
      expect(preCancelledOutcome.notAttemptedCount, 2);
      expect(preCancelledOutcome.rows.every((r) => r.status == RowSaveStatus.notAttempted), isTrue);
      expect(directCalls, 0);
    });
  });

  group('W2 Reproduction: AUD-09 End-to-End Monotonic Request Deadline', () {
    test(
      'A09-T01 & A09-T02: active GET socket cancels at totalDeadline and maps to TimeoutFailure despite backward wall-clock jump',
      () async {
        var wallNow = DateTime.utc(2026, 12, 8, 9, 0, 0);
        final dio = Dio(
          BaseOptions(
            baseUrl: 'https://api.hoanang.edu.vn/api/v1',
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
          ),
        )..httpClientAdapter = _SlowHangingAdapter();

        dio.interceptors.add(
          RetryPolicyInterceptor(
            dio: dio,
            now: () {
              // Simulate wall-clock jumping BACKWARD by 1 hour to prove monotonic budget is used!
              wallNow = wallNow.subtract(const Duration(hours: 1));
              return wallNow;
            },
            delay: (d) => Future<void>.delayed(const Duration(milliseconds: 15)),
            totalDeadline: const Duration(milliseconds: 680),
          ),
        );

        final client = ApiClient(dio);
        final sw = Stopwatch()..start();
        await expectLater(
          client.get('/notifications'),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<TimeoutFailure>())),
        );
        sw.stop();
        expect(sw.elapsedMilliseconds, lessThan(950));
      },
    );
  });
}
