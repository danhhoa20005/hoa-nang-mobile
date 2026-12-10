import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/pending_write_marker_storage.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_disburse_sheets.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/data/repositories/pickup_repository_impl.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockGuardRepo extends Mock implements GuardOpsRepository {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

const _dec2026 = AccountingMonth(year: 2026, month: 12);
const _nov2026 = AccountingMonth(year: 2026, month: 11);
const _openPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open', revision: 1);

PickupClassRoster _teacherRoster({
  required String classroomId,
  required String dateKey,
  bool s1Departed = false,
  String? s1ConfirmedId,
  bool s2Departed = true,
  String? s2ConfirmedId = 'cp2',
}) => PickupClassRoster(
  classroomId: classroomId,
  classroomName: 'Lớp $classroomId',
  pickupDate: dateKey,
  summary: PickupRosterSummary(
    totalStudents: 2,
    presentCount: 2,
    departedCount: (s1Departed ? 1 : 0) + (s2Departed ? 1 : 0),
    waitingCount: (s1Departed ? 0 : 1) + (s2Departed ? 0 : 1),
  ),
  roster: [
    PickupRosterItem(
      studentId: 'stu-1',
      fullName: 'Bé Nguyễn Gia Hân',
      attendanceStatus: 'present',
      isPresentToday: true,
      departed: s1Departed,
      confirmedPickupId: s1ConfirmedId,
      pickerOptions: const [PickupOption(key: 'pk-1', pickerId: 'pk-1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
    ),
    PickupRosterItem(
      studentId: 'stu-2',
      fullName: 'Bé Lê Bảo Ngọc',
      attendanceStatus: 'present',
      isPresentToday: true,
      departed: s2Departed,
      confirmedPickupId: s2ConfirmedId,
    ),
  ],
);

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const ConfirmPickupParams(pickupId: 'sp-1'));
    registerFallbackValue(const DirectHandoverParams(studentId: 'stu-1', pickupDate: '2026-12-10', pickerId: 'pk-1'));
    registerFallbackValue(const ConfirmGuardPickupParams(pickupId: 'gp-1', identityVerified: true));
    registerFallbackValue(
      const GuardDirectHandoverParams(studentId: 'stu-1', pickupDate: '2026-12-10', identityVerified: true),
    );
    registerFallbackValue(
      const RecordPurchaseExpenseInput(
        orderId: 'po-1',
        amount: 1200000,
        paidAt: '2026-12-10',
        method: 'cash',
        documentNumber: 'PC-101',
        idempotencyKey: 'idem-po-101',
      ),
    );
    registerFallbackValue(
      const RecordOperatingExpenseInput(
        requestId: 'opreq-1',
        paidAt: '2026-12-10',
        method: 'bank_transfer',
        documentNumber: 'PC-OP-01',
        transactionRef: 'FT-01',
        idempotencyKey: 'idem-op-01',
      ),
    );
    registerFallbackValue(
      const RecordPaymentInput(invoiceId: 'inv-1', amount: 2000000, method: 'cash', idempotencyKey: 'idem-pay-01'),
    );
  });

  group('KX-01 (AT-01..AT-04) — AccountantExpensesBloc shared write lock & immutable intent', () {
    late _MockAccountingRepo repo;

    void stubAllSix({
      Result<AccountingPeriodInfo> period = const Result.success(_openPeriod),
      Result<PayrollMonthSummary> payroll = const Result.success(
        PayrollMonthSummary(payrolls: [], totalEmployees: 0, totalNet: 0),
      ),
      Result<List<ExpenseOrderItem>> orders = const Result.success([]),
      Result<PurchaseExpensePageData> purchases = const Result.success(
        PurchaseExpensePageData(items: [], count: 0, total: 0),
      ),
      Result<List<OperatingExpenseRequestItem>> opRequests = const Result.success([]),
      Result<OperatingExpensePageData> opExpenses = const Result.success(
        OperatingExpensePageData(items: [], count: 0, total: 0),
      ),
    }) {
      when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => period);
      when(
        () => repo.getPayrollByMonth(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => payroll);
      when(() => repo.getExpenseOrders(cancellation: any(named: 'cancellation'))).thenAnswer((_) async => orders);
      when(() => repo.getPurchaseExpenses(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => purchases);
      when(
        () => repo.getOperatingExpenseRequests(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => opRequests);
      when(() => repo.getOperatingExpenses(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => opExpenses);
    }

    setUp(() {
      repo = _MockAccountingRepo();
      stubAllSix();
    });

    test('AT-01 + AT-02: timeout giữ nguyên pendingWrite + key, chặn mọi loại ghi khác, không mở khóa khi partial load hoặc đổi tháng, và chỉ giải phóng khi chứng từ mục tiêu xác minh hoặc replay đúng key', () async {
      when(() => repo.recordPurchaseExpense(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

      final bloc = AccountantExpensesBloc(repo, initialMonth: _dec2026);
      addTearDown(bloc.close);

      bloc.add(const AccountantExpensesStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.canMutate, isTrue);

      const pinnedInput = RecordPurchaseExpenseInput(
        orderId: 'po-77',
        amount: 2500000,
        paidAt: '2026-12-10',
        method: 'bank_transfer',
        documentNumber: 'PC-PO-77',
        transactionRef: 'FT998877',
        note: 'Đợt 1',
        idempotencyKey: 'idem-fixed-po-77',
      );
      bloc.add(const AccountantPurchaseExpenseRecorded(pinnedInput));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());
      expect(bloc.state.pendingWrite, isA<PendingPurchaseExpenseWrite>());
      expect(bloc.state.pendingWrite!.idempotencyKey, 'idem-fixed-po-77');
      expect(bloc.state.canReplayPendingWrite, isFalse);

      // AT-01: Thử gửi các thao tác ghi khác (lương, chi vận hành, chi mua sắm mới với key khác) đều bị từ chối!
      bloc
        ..add(const AccountantPayrollMarkedReviewed('pr-1'))
        ..add(
          const AccountantPayrollMarkedPaid(
            PayrollPayInput(
              payrollId: 'pr-1',
              paidDate: '2026-12-10',
              paymentMethod: 'cash',
              paymentReference: 'PC-LUONG',
            ),
          ),
        )
        ..add(
          const AccountantOperatingExpenseRecorded(
            RecordOperatingExpenseInput(
              requestId: 'opreq-9',
              paidAt: '2026-12-10',
              method: 'cash',
              documentNumber: 'PC-OP-9',
              idempotencyKey: 'idem-different-key',
            ),
          ),
        )
        ..add(
          const AccountantPurchaseExpenseRecorded(
            RecordPurchaseExpenseInput(
              orderId: 'po-77',
              amount: 2500000,
              paidAt: '2026-12-10',
              method: 'bank_transfer',
              documentNumber: 'PC-PO-77-NEW',
              transactionRef: 'FT998877',
              idempotencyKey: 'idem-second-intent-forbidden',
            ),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verifyNever(() => repo.markPayrollReviewed(any()));
      verifyNever(() => repo.recordOperatingExpense(any()));
      verify(() => repo.recordPurchaseExpense(any())).called(1);
      expect(bloc.state.pendingWrite!.idempotencyKey, 'idem-fixed-po-77');
      expect(bloc.state.writeRecoveryFailure, isA<TimeoutFailure>());

      // AT-02: Partial load (getPurchaseExpenses lỗi nhưng payroll thành công) KHÔNG mở khóa và KHÔNG bật replay!
      stubAllSix(purchases: const Result.failure(NetworkFailure()));
      bloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.canReplayPendingWrite, isFalse);
      expect(bloc.state.pendingWrite!.idempotencyKey, 'idem-fixed-po-77');

      // AT-02: Đổi sang tháng khác (11/2026) KHÔNG xóa pendingWrite của tháng 12/2026!
      stubAllSix();
      bloc.add(const AccountantExpensesMonthChanged(_nov2026));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.month, _nov2026);
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.pendingWrite!.month, _dec2026);

      // Quay về tháng 12/2026, GET sổ chi thành công nhưng CHƯA thấy chứng từ PC-PO-77 -> vẫn khóa, cho phép replay cùng key!
      bloc.add(const AccountantExpensesMonthChanged(_dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.pendingWriteReadSucceeded, isTrue);
      expect(bloc.state.canReplayPendingWrite, isTrue);

      // Replay gửi ĐÚNG payload + ĐÚNG Idempotency-Key đã ghim
      RecordPurchaseExpenseInput? replayedInput;
      when(() => repo.recordPurchaseExpense(any())).thenAnswer((inv) async {
        replayedInput = inv.positionalArguments.first as RecordPurchaseExpenseInput;
        return const Result.success(null);
      });
      bloc.add(const AccountantExpensesPendingWriteRetried());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(replayedInput, pinnedInput);
      expect(replayedInput?.idempotencyKey, 'idem-fixed-po-77');
      expect(bloc.state.pendingWrite, isNull);
      expect(bloc.state.writeRecoveryFailure, isNull);
      expect(bloc.state.canMutate, isTrue);
    });

    testWidgets(
      'AT-03: mở lại showHardenedPurchaseExpenseSheet khi đang có pendingWrite hiển thị thẻ đóng băng, không mở form tạo Idempotency-Key mới',
      (tester) async {
        final bloc = _MockExpensesBloc();
        final frozenState = AccountantExpensesState(
          month: _dec2026,
          writeRecoveryFailure: const TimeoutFailure(isMutation: true),
          pendingWrite: const PendingPurchaseExpenseWrite(
            month: _dec2026,
            input: RecordPurchaseExpenseInput(
              orderId: 'po-1',
              amount: 1200000,
              paidAt: '2026-12-10',
              method: 'cash',
              documentNumber: 'PC-101',
              idempotencyKey: 'idem-frozen-sheet-01',
            ),
          ),
        );
        when(() => bloc.state).thenReturn(frozenState);
        whenListen(bloc, const Stream<AccountantExpensesState>.empty(), initialState: frozenState);

        const order = ExpenseOrderItem(
          id: 'po-1',
          orderCode: 'PO-2026-01',
          supplierName: 'Công ty Thực phẩm Xanh',
          totalAmount: 2000000,
          paidAmount: 0,
          status: 'delivered',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<AccountantExpensesBloc>.value(
              value: bloc,
              child: Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => showHardenedPurchaseExpenseSheet(ctx, order: order, bloc: bloc),
                    child: const Text('Mở chi mua sắm'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Mở chi mua sắm'));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('accounting.pendingExpenseWrite')), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('accounting.reloadPendingExpense')), findsOneWidget);
        // Không xuất hiện ô nhập số chứng từ mới để sửa payload hay sinh key thứ hai
        expect(find.text('Trượt để xác nhận chi mua sắm'), findsNothing);
      },
    );
  });

  group('KX-02 (AT-05..AT-07) — TeacherPickupBloc preserves pending target across class/date changes', () {
    late _MockPickupRepo repo;

    setUp(() => repo = _MockPickupRepo());

    test('AT-05 + AT-06 + AT-07: đổi lớp ngay khi request bàn giao đang bay vẫn bắt giữ pendingWrite khi timeout, đổi ngày không xóa khóa, và chỉ mở khi roster đúng lớp/ngày chứng minh hậu điều kiện', () async {
      final handoverCompleter = Completer<Result<String?>>();
      when(() => repo.directHandover(any())).thenAnswer((_) => handoverCompleter.future);
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(_teacherRoster(classroomId: 'c1', dateKey: '2026-12-10')));
      when(
        () => repo.getClassRoster(
          classroomId: 'c2',
          pickupDate: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(_teacherRoster(classroomId: 'c2', dateKey: '2026-12-10')));
      when(
        () => repo.getClassRoster(
          classroomId: 'c2',
          pickupDate: '2026-12-09',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(_teacherRoster(classroomId: 'c2', dateKey: '2026-12-09')));

      final bloc = TeacherPickupBloc(
        getRoster: GetPickupClassRoster(repo),
        confirmPickup: ConfirmPickup(repo),
        directHandover: DirectHandover(repo),
        undoHandover: UndoHandover(repo),
        today: () => '2026-12-10',
        now: () => DateTime(2026, 12, 10, 16, 45),
      );
      addTearDown(bloc.close);

      bloc.add(const TeacherPickupClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.canMutate('2026-12-10'), isTrue);

      // Gửi bàn giao trực tiếp cho stu-1 ở lớp c1
      bloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 'stu-1',
            studentName: 'Bé Nguyễn Gia Hân',
            identityVerified: true,
            pickerId: 'pk-1',
            pickerKey: 'pk-1',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // AT-06: Đổi sang lớp c2 NGAY LÚC request bàn giao của lớp c1 vẫn chưa trả về!
      bloc.add(const TeacherPickupClassChanged('c2'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.classroomId, 'c2');

      // Request bàn giao ở c1 bị timeout -> BLoC PHẢI ghi nhận pendingWrite cho (c1, 2026-12-10, stu-1)!
      handoverCompleter.complete(const Result.failure(TimeoutFailure(isMutation: true)));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.hasPendingWrite, isTrue);
      expect(bloc.state.pendingWrite?.classroomId, 'c1');
      expect(bloc.state.pendingWrite?.studentId, 'stu-1');
      expect(bloc.state.canMutate('2026-12-10'), isFalse);

      // AT-06: Đổi ngày sang hôm qua rồi quay lại hôm nay KHÔNG xóa pendingWrite!
      bloc.add(const TeacherPickupDateChanged('2026-12-09'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasPendingWrite, isTrue);
      expect(bloc.state.pendingWrite?.classroomId, 'c1');

      bloc.add(const TeacherPickupDateChanged('2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // c1 roster vẫn trả stu-1 departed=false -> khóa PHẢI giữ nguyên (AT-05)!
      expect(bloc.state.hasPendingWrite, isTrue);
      expect(bloc.state.canMutate('2026-12-10'), isFalse);

      // AT-07: Khi c1 roster xác nhận stu-1 đã departed với confirmedPickupId -> tự mở khóa dù đang xem c2!
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          _teacherRoster(classroomId: 'c1', dateKey: '2026-12-10', s1Departed: true, s1ConfirmedId: 'cp-stu-1'),
        ),
      );
      bloc.add(const TeacherPickupRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.hasPendingWrite, isFalse);
      expect(bloc.state.pendingWrite, isNull);
      expect(bloc.state.canMutate('2026-12-10'), isTrue);
    });
  });

  group('KX-03 (AT-08..AT-10) — Zero-PII PendingWriteMarkerStorage & process-death recovery', () {
    test('AT-09 + AT-10: lưu trữ không chứa bất kỳ PII/số tiền nào, phân vùng chặt theo (tenantId, userId) và fail-closed khi Keystore lỗi', () async {
      final memStorage = InMemoryPendingWriteMarkerStorage();
      PendingWriteAccountScope? activeAccount = (tenantId: 'tenant-A', userId: 'user-acc-1');
      final tracker = ScopedPendingWriteTracker(
        storage: memStorage,
        accountResolver: () => activeAccount,
        clock: () => DateTime.utc(2026, 12, 10, 8),
      );

      // Thử truyền chuỗi chứa dấu cách / tiếng Việt (PII) vào targetId -> bị lọc sạch rỗng, không bao giờ xuống đĩa!
      await tracker.record(
        domain: PendingWriteDomain.tuition,
        operationKind: 'record_payment',
        targetId: 'inv-2026-9001',
        secondaryId: 'Bé Nguyễn Gia Hân - 0909123456',
        scopeKey: '2026-12',
        idempotencyKey: 'idem-uuid-1234',
      );

      final rawJson = memStorage.rawEntries.values.single;
      expect(rawJson, contains('"targetId":"inv-2026-9001"'));
      expect(rawJson, contains('"secondaryId":""'));
      expect(rawJson, isNot(contains('Gia Hân')));
      expect(rawJson, isNot(contains('0909123456')));
      expect(rawJson, isNot(contains('amount')));

      // AT-10: Đổi sang User 2 hoặc Tenant B -> KHÔNG nhìn thấy và KHÔNG xóa được marker của (tenant-A, user-acc-1)
      activeAccount = (tenantId: 'tenant-A', userId: 'user-acc-2');
      expect(await tracker.read(PendingWriteDomain.tuition), isNull);
      await tracker.clear(PendingWriteDomain.tuition);

      activeAccount = (tenantId: 'tenant-B', userId: 'user-acc-1');
      expect(await tracker.read(PendingWriteDomain.tuition), isNull);

      // Quay lại (tenant-A, user-acc-1) -> marker vẫn còn nguyên vẹn!
      activeAccount = (tenantId: 'tenant-A', userId: 'user-acc-1');
      final restored = await tracker.read(PendingWriteDomain.tuition);
      expect(restored?.targetId, 'inv-2026-9001');
      expect(restored?.idempotencyKey, 'idem-uuid-1234');

      // Fail-closed khi FlutterSecureStorage ném PlatformException hoặc JSON hỏng
      final mockSecure = _MockFlutterSecureStorage();
      when(() => mockSecure.read(key: any(named: 'key')))
          .thenThrow(PlatformException(code: 'KEYSTORE_FAILURE', message: 'decrypt failed'));
      final failingTracker = ScopedPendingWriteTracker(
        storage: SecurePendingWriteMarkerStorage(mockSecure),
        accountResolver: () => (tenantId: 'tenant-A', userId: 'user-acc-1'),
      );
      final corrupted = await failingTracker.read(PendingWriteDomain.guardPickup);
      expect(corrupted?.storageCorrupted, isTrue);
    });

    test('AT-08: mô phỏng đóng tiến trình giữa lúc ghi thu học phí và bàn giao cổng — khởi tạo BLoC mới tự khóa đối soát trước khi cho ghi mới', () async {
      final memStorage = InMemoryPendingWriteMarkerStorage();
      final tracker = ScopedPendingWriteTracker(
        storage: memStorage,
        accountResolver: () => (tenantId: 'tenant-A', userId: 'user-1'),
      );

      // 1. Tiến trình 1: AccountantTuitionBloc gửi recordPayment rồi bị OS kill trước khi nhận phản hồi
      final acctRepo1 = _MockAccountingRepo();
      final neverCompletes = Completer<Result<void>>();
      when(() => acctRepo1.recordPayment(any())).thenAnswer((_) => neverCompletes.future);

      final tuitionBloc1 = AccountantTuitionBloc(acctRepo1, initialMonth: _dec2026, pendingWriteTracker: tracker);
      tuitionBloc1.add(
        const AccountantTuitionPaymentRecorded(
          RecordPaymentInput(invoiceId: 'inv-kill-01', amount: 3000000, method: 'cash', idempotencyKey: 'idem-kill-01'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await tuitionBloc1.close(); // Mô phỏng tiến trình 1 bị đóng

      // 2. Tiến trình 2: Khởi tạo AccountantTuitionBloc mới trên cùng storage -> PHẢI khởi động ở trạng thái khóa!
      final acctRepo2 = _MockAccountingRepo();
      when(() => acctRepo2.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(_openPeriod));
      when(() => acctRepo2.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => acctRepo2.getInvoices(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(InvoicePageData(items: [], page: 1, totalPages: 1, total: 0)));
      when(
        () => acctRepo2.getDebtReport(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
      );
      when(() => acctRepo2.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => acctRepo2.getRefundRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => acctRepo2.getInvoicePayments('inv-kill-01', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      final tuitionBloc2 = AccountantTuitionBloc(acctRepo2, initialMonth: _dec2026, pendingWriteTracker: tracker);
      addTearDown(tuitionBloc2.close);

      tuitionBloc2.add(const AccountantTuitionStarted());
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(tuitionBloc2.state.canMutate, isFalse);
      expect(tuitionBloc2.state.restoredPendingMarker?.targetId, 'inv-kill-01');
      expect(tuitionBloc2.state.writeRecoveryFailure, isA<TimeoutFailure>());

      // Thử ghi khoản thu mới ngay sau khi mở lại app -> bị chặn hoàn toàn!
      tuitionBloc2.add(
        const AccountantTuitionPaymentRecorded(
          RecordPaymentInput(
            invoiceId: 'inv-kill-01',
            amount: 3000000,
            method: 'cash',
            idempotencyKey: 'idem-new-intent',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      verifyNever(() => acctRepo2.recordPayment(any()));

      // Chỉ sau khi tải lịch sử thu của đúng hóa đơn inv-kill-01 và kế toán xác nhận đã đối soát mới mở khóa
      tuitionBloc2.add(const AccountantTuitionPaymentsLoaded('inv-kill-01'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(tuitionBloc2.state.restoredMarkerReadSucceeded, isTrue);

      tuitionBloc2.add(const AccountantTuitionRestoredMarkerReconciled());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(tuitionBloc2.state.canMutate, isTrue);
      expect(await tracker.read(PendingWriteDomain.tuition), isNull);
    });
  });

  group('KX-04 (AT-11..AT-12) — GuardGatePickupBloc & PickupRepositoryImpl post-condition status verification', () {
    test('AT-11 + AT-12: GuardOpsRepositoryImpl + GuardGatePickupBloc từ chối 200 OK thiếu status hoặc sai status hậu điều kiện trên confirm, directHandover và undoHandover', () async {
      final api = _MockApiClient();
      final realRepo = GuardOpsRepositoryImpl(api);

      when(() => api.get('/pickups/classrooms', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'cls-1', 'name': 'Lớp Mầm 1'},
          ],
        },
      );
      when(
        () => api.get(
          '/guard/gate-events',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});
      when(
        () => api.get(
          '/guard/students',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});
      when(
        () => api.get(
          '/pickups/class-roster/cls-1',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'classroom': {'_id': 'cls-1', 'name': 'Lớp Mầm 1'},
            'pickupDate': '2026-12-10',
            'roster': [
              {
                'studentId': 'stu-1',
                'fullName': 'Bé Gia Hân',
                'attendanceStatus': 'present',
                'isPresentToday': true,
                'departed': false,
                'scheduledPickup': {
                  '_id': 'gp-1',
                  'studentId': 'stu-1',
                  'classroomId': 'cls-1',
                  'pickupDate': '2026-12-10',
                  'status': 'scheduled',
                  'picker': {'pickerId': 'pk-1', 'fullName': 'Mẹ Ngọc'},
                },
              },
            ],
          },
        },
      );
      when(
        () => api.get(
          '/pickups',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});

      // Phản hồi 200 OK đúng _id, studentId, pickupDate nhưng THIẾU trường status (trước đây bị mapper gán ngầm 'scheduled' và báo thành công giả!)
      when(() => api.patch('/pickups/gp-1/confirm', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'gp-1',
            'studentId': 'stu-1',
            'studentName': 'Bé Gia Hân',
            'classroomId': 'cls-1',
            'pickupDate': '2026-12-10',
            'picker': {'pickerId': 'pk-1', 'fullName': 'Mẹ Ngọc'},
          },
        },
      );

      final bloc = GuardGatePickupBloc(realRepo, clock: () => DateTime.utc(2026, 12, 10, 9));
      addTearDown(bloc.close);

      bloc.add(const GuardGateStarted(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'gp-1',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.unknownOutcome, isTrue);
      expect(bloc.state.submitFailure, isA<MalformedResponseFailure>());
      expect(bloc.state.feedbackMessage, isNull);
      expect(bloc.state.pendingWrite?.kind, GuardPendingWriteKind.handover);

      // AT-12: Kiểm luôn undoHandover trả 200 OK nhưng status vẫn 'confirmed' -> phải vào unknownOutcome!
      final guardMockRepo = _MockGuardRepo();
      when(() => guardMockRepo.undoHandover(pickupId: 'gp-2', reason: 'Hoàn tác nhầm')).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRecord(
            id: 'gp-2',
            studentId: 'stu-2',
            classroomId: 'cls-1',
            pickupDate: '2026-12-10',
            picker: GuardPickupPicker(fullName: 'Bố Hùng'),
            status: 'confirmed',
          ),
        ),
      );
      final blocUndo = GuardGatePickupBloc(guardMockRepo, clock: () => DateTime.utc(2026, 12, 10, 9));
      addTearDown(blocUndo.close);
      when(() => guardMockRepo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([GuardClassroom(id: 'cls-1', name: 'Lớp Mầm 1')]));
      when(
        () => guardMockRepo.getGateEvents(
          dateKey: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => guardMockRepo.searchGuardStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => guardMockRepo.getPickupRoster(
          classroomId: 'cls-1',
          pickupDate: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRoster(
            classroomId: 'cls-1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: '2026-12-10',
            items: [
              GuardPickupRosterItem(
                studentId: 'stu-2',
                fullName: 'Bé Bảo Ngọc',
                departed: true,
                confirmedPickupId: 'gp-2',
              ),
            ],
          ),
        ),
      );
      when(
        () => guardMockRepo.getScheduledPickups(
          pickupDate: '2026-12-10',
          classroomId: 'cls-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      blocUndo.add(const GuardGateStarted(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      blocUndo.add(const GuardGateUndoHandoverSubmitted(pickupId: 'gp-2', reason: 'Hoàn tác nhầm'));
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(blocUndo.state.unknownOutcome, isTrue);
      expect(blocUndo.state.submitFailure, isA<MalformedResponseFailure>());
      expect(blocUndo.state.feedbackMessage, isNull);
      expect(blocUndo.state.pendingWrite?.kind, GuardPendingWriteKind.undo);

      // Đồng thời PickupRepositoryImpl (luồng giáo viên) cũng bác bỏ payload data có status trái hậu điều kiện
      final pickupRepo = PickupRepositoryImpl(api);
      when(() => api.post('/pickups/gp-1/undo-handover', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'message': 'Đã hoàn tác giả',
          'data': {'_id': 'gp-1', 'studentId': 'stu-1', 'status': 'confirmed'},
        },
      );
      final badUndo = await pickupRepo.undoHandover(pickupId: 'gp-1', reason: 'Bấm nhầm');
      expect(badUndo.failureOrNull, isA<MalformedResponseFailure>());
    });
  });
}
