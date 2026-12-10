import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/pending_write_marker_tracker.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/accounting_overview_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/expense_payroll_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockGuardRepo extends Mock implements GuardOpsRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockKitchenRepo extends Mock implements KitchenOpsRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

const _dec2026 = AccountingMonth(year: 2026, month: 12);
const _openPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open', revision: 1);

PayrollRecord _payroll({
  String id = 'pr-1',
  String status = 'draft',
  int otherAllowance = 0,
  bool insuranceConfirmed = false,
  String insuranceBasisNote = '',
}) => PayrollRecord(
  id: id,
  employeeId: 'emp-1',
  employeeCode: 'NV-01',
  employeeName: 'Cô Mai',
  month: 12,
  year: 2026,
  baseSalary: 9000000,
  standardWorkDays: 22,
  actualWorkDays: 22,
  paidLeaveDays: 0,
  unpaidLeaveDays: 0,
  overtimeMinutes: 0,
  overtimePay: 0,
  positionAllowance: 500000,
  lunchAllowance: 600000,
  otherAllowance: otherAllowance,
  insuranceDeduction: 900000,
  advancePayment: 0,
  otherDeduction: 0,
  insuranceConfirmed: insuranceConfirmed,
  insuranceBasisNote: insuranceBasisNote,
  deductionShortfall: 0,
  grossSalary: 10100000 + otherAllowance,
  netSalary: 9200000 + otherAllowance,
  status: status,
);

void _stubAccountingBase(
  _MockAccountingRepo repo, {
  List<PayrollRecord> payrolls = const [],
  List<OperatingExpenseRequestItem> opRequests = const [],
  List<OperatingExpenseRecord> opExpenses = const [],
}) {
  when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success(_openPeriod));
  when(
    () => repo.getPayrollByMonth(
      month: any(named: 'month'),
      year: any(named: 'year'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async =>
        Result.success(PayrollMonthSummary(payrolls: payrolls, totalEmployees: payrolls.length, totalNet: 9200000)),
  );
  when(() => repo.getExpenseOrders(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(() => repo.getPurchaseExpenses(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success(PurchaseExpensePageData(items: [], count: 0, total: 0)));
  when(
    () => repo.getOperatingExpenseRequests(
      status: any(named: 'status'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => Result.success(opRequests));
  when(() => repo.getOperatingExpenses(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
    (_) async => Result.success(OperatingExpensePageData(items: opExpenses, count: opExpenses.length, total: 0)),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(_dec2026);
    registerFallbackValue(KitchenMealSlot.lunch);
    registerFallbackValue(
      const CreateOperatingRequestInput(
        category: 'utilities',
        payee: 'EVN',
        description: 'Điện T12',
        amount: 3200000,
        idempotencyKey: 'idem-op-req-1',
      ),
    );
    registerFallbackValue(
      const RecordOperatingExpenseInput(
        requestId: 'req-1',
        paidAt: '2026-12-10',
        method: 'transfer',
        documentNumber: 'UNC-101',
        idempotencyKey: 'idem-op-exp-1',
      ),
    );
    registerFallbackValue(
      const PayrollPayInput(
        payrollId: 'pr-1',
        paidDate: '2026-12-10',
        paymentMethod: 'transfer',
        paymentReference: 'UNC-LUONG-01',
      ),
    );
    registerFallbackValue(
      const PayrollAdjustmentInput(
        payrollId: 'pr-1',
        otherAllowance: 500000,
        insuranceDeduction: 900000,
        advancePayment: 0,
        otherDeduction: 0,
        insuranceConfirmed: true,
        insuranceBasisNote: 'BHXH T12',
      ),
    );
  });

  group('AT-38 / AT-39 (KX-14): Bất biến trọng yếu kế toán, bảo vệ, giáo viên, bếp & thông báo', () {
    test('AccountantExpensesBloc: đề xuất/giải ngân vận hành & chi lương đối soát đúng đích, giữ Idempotency-Key và chặn replay lương không idempotency', () async {
      final markerStorage = InMemoryPendingWriteMarkerStorage();
      final tracker = ScopedPendingWriteTracker(
        storage: markerStorage,
        accountResolver: () => (tenantId: 'tenant-a', userId: 'acct-1'),
        clock: () => DateTime.utc(2026, 12, 10, 8),
      );
      final repo = _MockAccountingRepo();
      _stubAccountingBase(repo, payrolls: [_payroll(status: 'confirmed')]);

      final capturedReqKeys = <String?>[];
      when(() => repo.createOperatingExpenseRequest(any())).thenAnswer((inv) async {
        final input = inv.positionalArguments.first as CreateOperatingRequestInput;
        capturedReqKeys.add(input.idempotencyKey);
        if (capturedReqKeys.length == 1) {
          return const Result.failure(TimeoutFailure(isMutation: true));
        }
        return const Result.success(null);
      });

      final bloc = AccountantExpensesBloc(repo, initialMonth: _dec2026, pendingWriteTracker: tracker)
        ..add(const AccountantExpensesStarted(month: _dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // 1. Tạo đề xuất chi vận hành timeout -> khóa pending, không mở khi GET chưa có bản ghi khớp.
      const reqInput = CreateOperatingRequestInput(
        category: 'utilities',
        payee: 'Điện lực TP',
        description: 'Tiền điện tháng 12/2026',
        amount: 4500000,
        idempotencyKey: 'idem-op-req-fixed',
      );
      bloc.add(const AccountantOperatingRequestCreated(reqInput));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.canReplayPendingWrite, isFalse);

      // GET đối soát trả danh sách trống -> vẫn giữ khóa nhưng cho phép replay đúng Idempotency-Key cũ.
      bloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.canReplayPendingWrite, isTrue);

      bloc.add(const AccountantExpensesPendingWriteRetried());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(capturedReqKeys, ['idem-op-req-fixed', 'idem-op-req-fixed']);
      expect(bloc.state.canMutate, isTrue);

      // 2. Giải ngân chi vận hành lỗi mạng -> chỉ tự mở khóa khi GET thấy DX-req-1 trong sổ chi.
      when(() => repo.recordOperatingExpense(any()))
          .thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Socket closed')));
      bloc.add(
        const AccountantOperatingExpenseRecorded(
          RecordOperatingExpenseInput(
            requestId: 'req-1',
            paidAt: '2026-12-10',
            method: 'transfer',
            documentNumber: 'UNC-OP-12',
            idempotencyKey: 'idem-op-exp-fixed',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isFalse);

      _stubAccountingBase(
        repo,
        payrolls: [_payroll(status: 'confirmed')],
        opExpenses: const [
          OperatingExpenseRecord(
            id: 'op-1',
            category: 'utilities',
            payee: 'Điện lực TP',
            description: 'Tiền điện tháng 12/2026',
            amount: 4500000,
            method: 'transfer',
            documentNumber: 'UNC-OP-12',
            approvalReference: 'DX-req-1',
          ),
        ],
      );
      bloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isTrue);

      // 3. Chi lương timeout -> KHÔNG cho phép replay tự động (PATCH payroll không có Idempotency-Key),
      //    chỉ mở khóa khi GET payroll xác nhận status == 'paid'.
      when(() => repo.markPayrollPaid(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      bloc.add(
        const AccountantPayrollMarkedPaid(
          PayrollPayInput(
            payrollId: 'pr-1',
            paidDate: '2026-12-10',
            paymentMethod: 'transfer',
            paymentReference: 'UNC-PAY-01',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isFalse);
      expect(bloc.state.canReplayPendingWrite, isFalse);

      bloc.add(const AccountantExpensesPendingWriteRetried());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verify(() => repo.markPayrollPaid(any())).called(1);
      expect(bloc.state.submitFailure, isA<ConflictFailure>());

      _stubAccountingBase(repo, payrolls: [_payroll(status: 'paid')]);
      bloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.canMutate, isTrue);
      await bloc.close();

      // 4. Khôi phục marker sau process-death cho operating_expense & xác nhận thủ công khi sổ chưa có bản ghi.
      await tracker.record(
        domain: PendingWriteDomain.expenses,
        operationKind: 'operating_expense',
        targetId: 'req-99',
        scopeKey: '2026-12',
      );
      _stubAccountingBase(repo, payrolls: [_payroll(status: 'paid')]);
      final restarted = AccountantExpensesBloc(repo, initialMonth: _dec2026, pendingWriteTracker: tracker)
        ..add(const AccountantExpensesStarted(month: _dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(restarted.state.canMutate, isFalse);
      expect(restarted.state.restoredMarkerReadSucceeded, isTrue);

      restarted.add(const AccountantExpensesRestoredMarkerReconciled());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(restarted.state.canMutate, isTrue);
      await restarted.close();

      // 5. Điều chỉnh lương & duyệt bảng lương timeout -> đối soát khớp phụ cấp/BHXH và trạng thái reviewed;
      //    replay giải ngân vận hành với đúng Idempotency-Key; tự mở khóa marker payroll_reviewed khi sổ đã reviewed.
      final payrollBloc = AccountantExpensesBloc(repo, initialMonth: _dec2026, pendingWriteTracker: tracker);
      _stubAccountingBase(repo, payrolls: [_payroll(status: 'draft')]);
      payrollBloc.add(const AccountantExpensesStarted(month: _dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      when(() => repo.updatePayrollAdjustments(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      payrollBloc.add(
        const AccountantPayrollAdjusted(
          PayrollAdjustmentInput(
            payrollId: 'pr-1',
            otherAllowance: 400000,
            insuranceDeduction: 900000,
            advancePayment: 0,
            otherDeduction: 0,
            insuranceConfirmed: true,
            insuranceBasisNote: 'Đối chiếu BHXH T12',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(payrollBloc.state.canMutate, isFalse);

      _stubAccountingBase(
        repo,
        payrolls: [
          _payroll(
            status: 'draft',
            otherAllowance: 400000,
            insuranceConfirmed: true,
            insuranceBasisNote: 'Đối chiếu BHXH T12',
          ),
        ],
      );
      payrollBloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(payrollBloc.state.canMutate, isTrue);

      when(() => repo.markPayrollReviewed(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      payrollBloc.add(const AccountantPayrollMarkedReviewed('pr-1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(payrollBloc.state.canMutate, isFalse);

      _stubAccountingBase(repo, payrolls: [_payroll(status: 'reviewed')]);
      payrollBloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(payrollBloc.state.canMutate, isTrue);

      final opExpKeys = <String?>[];
      when(() => repo.recordOperatingExpense(any())).thenAnswer((inv) async {
        final input = inv.positionalArguments.first as RecordOperatingExpenseInput;
        opExpKeys.add(input.idempotencyKey);
        if (opExpKeys.length == 1) {
          return const Result.failure(TimeoutFailure(isMutation: true));
        }
        return const Result.success(null);
      });
      payrollBloc.add(
        const AccountantOperatingExpenseRecorded(
          RecordOperatingExpenseInput(
            requestId: 'req-replay',
            paidAt: '2026-12-10',
            method: 'transfer',
            documentNumber: 'UNC-REPLAY',
            idempotencyKey: 'idem-op-exp-replay',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      payrollBloc.add(const AccountantExpensesRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(payrollBloc.state.canReplayPendingWrite, isTrue);
      payrollBloc.add(const AccountantExpensesPendingWriteRetried());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(opExpKeys, ['idem-op-exp-replay', 'idem-op-exp-replay']);
      expect(payrollBloc.state.canMutate, isTrue);
      await payrollBloc.close();

      await tracker.record(
        domain: PendingWriteDomain.expenses,
        operationKind: 'payroll_reviewed',
        targetId: 'pr-1',
        scopeKey: '2026-12',
      );
      _stubAccountingBase(repo, payrolls: [_payroll(status: 'reviewed')]);
      final autoCleared = AccountantExpensesBloc(repo, initialMonth: _dec2026, pendingWriteTracker: tracker)
        ..add(const AccountantExpensesStarted(month: _dec2026));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(autoCleared.state.canMutate, isTrue);
      await autoCleared.close();
    });

    test('GuardGatePickupBloc & TeacherPickupBloc: khôi phục marker sau process-death cho undo và đối soát hoàn tác đúng học sinh', () async {
      final markerStorage = InMemoryPendingWriteMarkerStorage();
      var activeUserId = 'guard-1';
      final tracker = ScopedPendingWriteTracker(
        storage: markerStorage,
        accountResolver: () => (tenantId: 'tenant-a', userId: activeUserId),
        clock: () => DateTime.utc(2026, 12, 10, 9),
      );

      await tracker.record(
        domain: PendingWriteDomain.guardPickup,
        operationKind: 'undo',
        targetId: 's1',
        secondaryId: 'rec1',
        classroomId: 'c1',
        scopeKey: '2026-12-10',
      );

      final guardRepo = _MockGuardRepo();
      when(() => guardRepo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([GuardClassroom(id: 'c1', name: 'Lớp Mầm 1')]));
      when(
        () => guardRepo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => guardRepo.searchGuardStudents(
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => guardRepo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => guardRepo.getPickupRoster(
          classroomId: any(named: 'classroomId'),
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: '2026-12-10',
            totalStudents: 1,
            presentCount: 1,
            departedCount: 1,
            waitingCount: 0,
            items: [
              GuardPickupRosterItem(studentId: 's1', fullName: 'Bé An', confirmedPickupId: 'rec1', departed: true),
            ],
          ),
        ),
      );

      final guardBloc =
          GuardGatePickupBloc(guardRepo, pendingWriteTracker: tracker, clock: () => DateTime.utc(2026, 12, 10, 9))
            ..add(const GuardGateStarted(dateKey: '2026-12-10'))
            ..add(const GuardGateClassroomSelected('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 40));

      // Sổ vẫn đang departed=true -> undo chưa được xác nhận, giữ unknownOutcome=true!
      expect(guardBloc.state.unknownOutcome, isTrue);

      // Khi sổ server phản ánh departed=false và không còn rec1 -> tự gỡ khóa undo!
      when(
        () => guardRepo.getPickupRoster(
          classroomId: any(named: 'classroomId'),
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: '2026-12-10',
            totalStudents: 1,
            presentCount: 1,
            departedCount: 0,
            waitingCount: 1,
            items: [GuardPickupRosterItem(studentId: 's1', fullName: 'Bé An', departed: false)],
          ),
        ),
      );
      guardBloc.add(const GuardGateRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(guardBloc.state.unknownOutcome, isFalse);
      await guardBloc.close();

      // TeacherPickupBloc: khôi phục marker undo sau process-death & đối soát khi bé trở lại trạng thái chờ đón.
      activeUserId = 'teacher-1';
      await tracker.record(
        domain: PendingWriteDomain.teacherPickup,
        operationKind: 'undo',
        targetId: 'stu-1',
        secondaryId: 'cp-1',
        classroomId: 'c1',
        scopeKey: '2026-12-10',
      );
      final pickupRepo = _MockPickupRepo();
      when(
        () => pickupRepo.getClassRoster(
          classroomId: any(named: 'classroomId'),
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PickupClassRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: '2026-12-10',
            summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
            roster: [
              PickupRosterItem(
                studentId: 'stu-1',
                fullName: 'Bé Minh',
                attendanceStatus: 'present',
                isPresentToday: true,
                departed: false,
              ),
            ],
          ),
        ),
      );
      final teacherBloc =
          TeacherPickupBloc(
              getRoster: GetPickupClassRoster(pickupRepo),
              confirmPickup: ConfirmPickup(pickupRepo),
              directHandover: DirectHandover(pickupRepo),
              undoHandover: UndoHandover(pickupRepo),
              pendingWriteTracker: tracker,
              today: () => '2026-12-10',
              now: () => DateTime.utc(2026, 12, 10, 9),
            )
            ..add(const TeacherPickupClassChanged('c1'))
            ..add(const TeacherPickupFilterChanged(PickupRosterFilter.waiting))
            ..add(const TeacherPickupSearchChanged('Minh'))
            ..add(const TeacherPickupAbsentConfirmationDismissed());
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(teacherBloc.state.needsVerificationReload, isFalse);
      expect(teacherBloc.state.searchQuery, 'Minh');
      await teacherBloc.close();
    });

    test('ChefSafetyInventoryBloc & ChefDailyBloc: phân quyền phụ bếp chặn ATTP/lưu mẫu, ghi kho FEFO & đối soát suất ăn cuối ngày', () async {
      final repo = _MockKitchenRepo();
      when(
        () => repo.getSafetyDay(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-10')));
      when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getIngredients(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
      when(
        () => repo.getInventoryTransactions(
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getProcurementItems(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getSuppliers(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.getEquipments(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));

      // Phụ bếp (isKitchenHelper: true) KHÔNG được ký bước kiểm thực ATTP hay lưu mẫu 24h (chefOnly: true).
      final helperBloc = ChefSafetyInventoryBloc(
        repo,
        isKitchenHelper: true,
        clock: () => DateTime.utc(2026, 12, 10, 7),
      )..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      helperBloc.add(
        const ChefFoodSampleCreated(
          sampleCode: 'M-01',
          mealType: KitchenMealSlot.lunch,
          dishName: 'Canh bí đỏ thịt bằm',
          sampleWeightGram: 150,
          storageTemperature: 4.0,
          storageFridge: 'Tủ mẫu A',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 25));
      verifyNever(
        () => repo.createFoodSample(
          sampleCode: any(named: 'sampleCode'),
          mealDateKey: any(named: 'mealDateKey'),
          mealType: any(named: 'mealType'),
          dishName: any(named: 'dishName'),
          sampleWeightGram: any(named: 'sampleWeightGram'),
          storageTemperature: any(named: 'storageTemperature'),
          storageFridge: any(named: 'storageFridge'),
        ),
      );
      expect(helperBloc.state.submitFailure, isA<ForbiddenFailure>());
      await helperBloc.close();

      // Bếp trưởng thực hiện lưu mẫu, xuất/hoàn kho FEFO và gửi đề xuất mua sắm thành công.
      when(
        () => repo.createFoodSample(
          sampleCode: any(named: 'sampleCode'),
          mealDateKey: any(named: 'mealDateKey'),
          mealType: any(named: 'mealType'),
          dishName: any(named: 'dishName'),
          dishCategory: any(named: 'dishCategory'),
          sampleWeightGram: any(named: 'sampleWeightGram'),
          sampleUnit: any(named: 'sampleUnit'),
          storageTemperature: any(named: 'storageTemperature'),
          storageFridge: any(named: 'storageFridge'),
          notes: any(named: 'notes'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenFoodSample(
            id: 'smp-1',
            sampleCode: 'M-01',
            mealType: 'lunch',
            dishName: 'Canh bí đỏ thịt bằm',
            sampleWeightGram: 150,
            storageTemperature: 4.0,
            storageFridge: 'Tủ mẫu A',
            status: 'stored',
          ),
        ),
      );
      when(
        () => repo.exportInventoryFefo(
          ingredientId: any(named: 'ingredientId'),
          quantity: any(named: 'quantity'),
          mealDateKey: any(named: 'mealDateKey'),
          mealType: any(named: 'mealType'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenInventoryTransaction(
            id: 'tx-1',
            type: 'export',
            ingredientId: 'ing-1',
            ingredientName: 'Thịt heo',
            quantity: 5,
            unit: 'kg',
          ),
        ),
      );
      when(
        () => repo.returnInventoryLot(
          lotId: any(named: 'lotId'),
          quantity: any(named: 'quantity'),
          sourceExportTransactionId: any(named: 'sourceExportTransactionId'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenInventoryLot(
            id: 'lot-1',
            ingredientId: 'ing-1',
            ingredientName: 'Thịt heo',
            batchNumber: 'B-01',
            quantity: 2,
            unit: 'kg',
            status: 'available',
          ),
        ),
      );
      when(
        () => repo.createKitchenRequest(
          requestCode: any(named: 'requestCode'),
          requestType: any(named: 'requestType'),
          title: any(named: 'title'),
          items: any(named: 'items'),
          priority: any(named: 'priority'),
          neededByDateKey: any(named: 'neededByDateKey'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenRequest(
            id: 'kr-1',
            requestCode: 'YC-01',
            requestType: 'supply',
            title: 'Bổ sung hộp lưu mẫu',
            status: 'pending',
            priority: 'high',
            items: [],
          ),
        ),
      );
      when(
        () => repo.createProcurementRequest(
          category: any(named: 'category'),
          reason: any(named: 'reason'),
          items: any(named: 'items'),
          urgency: any(named: 'urgency'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenProcurementRequest(
            id: 'prq-1',
            category: 'food',
            reason: 'Thực phẩm tươi ngày mai',
            status: 'pending',
            urgency: 'normal',
          ),
        ),
      );

      final chefBloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime.utc(2026, 12, 10, 7))
        ..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      chefBloc.add(
        const ChefFoodSampleCreated(
          sampleCode: 'M-01',
          mealType: KitchenMealSlot.lunch,
          dishName: 'Canh bí đỏ thịt bằm',
          sampleWeightGram: 150,
          storageTemperature: 4.0,
          storageFridge: 'Tủ mẫu A',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      chefBloc.add(const ChefInventoryExported(ingredientId: 'ing-1', quantity: 5, reason: 'Nấu bữa trưa'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      chefBloc.add(
        const ChefInventoryReturned(
          lotId: 'lot-1',
          quantity: 1,
          sourceExportTransactionId: 'tx-1',
          reason: 'Dư sơ chế',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      chefBloc.add(
        const ChefKitchenRequestCreated(
          requestCode: 'YC-01',
          requestType: 'supply',
          title: 'Bổ sung hộp lưu mẫu',
          items: [],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      chefBloc.add(const ChefProcurementRequestCreated(category: 'food', reason: 'Thực phẩm tươi ngày mai', items: []));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      chefBloc.add(const ChefSafetyInventoryRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(chefBloc.state.status, LoadStatus.success);
      await chefBloc.close();

      // ChefDailyBloc: giao suất ăn & chốt đối soát cuối ngày, khớp thực đơn theo thứ trong tuần nằm trong khoảng ngày.
      when(
        () => repo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          DailyServingPlan(
            dateKey: '2026-12-10',
            totalStudentsPresent: 25,
            totalRecommendedServings: 25,
            classBreakdown: [
              ClassroomServingPlan(
                classroomId: 'c1',
                className: 'Lớp Mầm 1',
                actualPresentStudents: 25,
                recommendedServings: 25,
              ),
            ],
          ),
        ),
      );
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
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenReconciliationReport(dateKey: '2026-12-10', totalPlanned: 25, totalCooked: 25, totalDelivered: 25),
        ),
      );
      when(() => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([KitchenClassroomSummary(id: 'c1', name: 'Lớp Mầm 1')]));
      when(
        () => repo.getClassroomDietaryAlerts(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success(ClassroomAllergySummary(classroomId: 'c1', classroomName: 'Lớp Mầm 1', alerts: [])),
      );
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => Result.success([
          KitchenWeeklyMenu(
            id: 'm1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            weekNumber: 50,
            schoolYear: '2026-2027',
            status: 'published',
            startDate: DateTime.utc(2026, 12, 7),
            endDate: DateTime.utc(2026, 12, 12),
            days: const [KitchenMenuDay(dayOfWeek: 'thursday')],
          ),
        ]),
      );
      when(
        () => repo.recordDelivered(
          classroomId: any(named: 'classroomId'),
          dateKey: any(named: 'dateKey'),
          count: any(named: 'count'),
          note: any(named: 'note'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          MealServingOperation(
            id: 'op-c1',
            dateKey: '2026-12-10',
            classroomId: 'c1',
            plannedAtCook: 25,
            cookedCount: 25,
            deliveredCount: 25,
          ),
        ),
      );
      when(
        () => repo.closeReconciliation(
          dateKey: any(named: 'dateKey'),
          leftoverCookedCount: any(named: 'leftoverCookedCount'),
          disposedCookedCount: any(named: 'disposedCookedCount'),
          note: any(named: 'note'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenDayClosing(id: 'close-1', dateKey: '2026-12-10', leftoverCookedCount: 0, disposedCookedCount: 0),
        ),
      );

      final dailyBloc = ChefDailyBloc(repo, clock: () => DateTime.utc(2026, 12, 10, 7))
        ..add(const ChefDailyLoaded(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(dailyBloc.state.activeMenu?.id, 'm1');

      dailyBloc.add(const ChefDailyDeliveredRecorded(classroomId: 'c1', count: 25));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      dailyBloc.add(const ChefDailyReconciliationClosed(leftoverCookedCount: 0, disposedCookedCount: 0));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verify(
        () => repo.closeReconciliation(dateKey: '2026-12-10', leftoverCookedCount: 0, disposedCookedCount: 0, note: ''),
      ).called(1);
      await dailyBloc.close();
    });

    testWidgets(
      'NotificationsView: phụ huynh không thấy thông báo của trẻ đã bị thu hồi quyền (không chéo trẻ) và tự tải thêm khi trang bị lọc',
      (tester) async {
        final authBloc = _MockAuthBloc();
        final notifBloc = _MockNotificationsBloc();
        final childBloc = _MockChildSelectorBloc();

        const parentSession = AuthSession(
          user: AuthUser(id: 'u1', username: 'parent1', role: UserRole.parent, rawRole: 'parent', fullName: 'Mẹ An'),
          tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Kindexa A', status: 'active'),
        );
        const allowedChild = StudentSummary(
          id: 'child-allowed',
          fullName: 'Bé An',
          classroomId: 'c1',
          className: 'Mầm 1',
        );
        const items = [
          AppNotification(
            id: 'n-allowed',
            title: 'Bé An đã điểm danh đến lớp',
            message: '07:45 sáng nay',
            metadata: {'studentId': 'child-allowed'},
          ),
          AppNotification(
            id: 'n-revoked',
            title: 'Thông báo của trẻ đã thu hồi liên kết',
            message: 'Không được hiển thị',
            metadata: {'studentId': 'child-revoked'},
          ),
        ];

        when(() => authBloc.state)
            .thenReturn(const AuthState(status: AuthStatus.authenticated, session: parentSession));
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(status: LoadStatus.success, children: [allowedChild], selectedId: 'child-allowed'),
        );
        const baseState = NotificationsState(status: LoadStatus.success, items: items, unreadCount: 1, hasMore: true);
        whenListen(
          notifBloc,
          Stream<NotificationsState>.fromIterable([
            baseState.copyWith(
              failedMarkSeq: 1,
              failedMarkNotification: items[1], // child-revoked -> PHẢI BỊ CHẶN mở sheet chi tiết!
            ),
            baseState.copyWith(markAllStatus: SubmitStatus.success, unreadCount: 0),
            baseState.copyWith(actionFailure: const NetworkFailure(message: 'Mất kết nối mạng')),
            baseState.copyWith(
              failedMarkSeq: 2,
              failedMarkNotification: items[0], // child-allowed -> ĐƯỢC mở sheet chi tiết!
            ),
          ]),
          initialState: baseState,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                BlocProvider<NotificationsBloc>.value(value: notifBloc),
              ],
              child: const NotificationsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1 ở thẻ danh sách + 1 ở bottom sheet chi tiết khi đánh dấu đã đọc lỗi (còn trẻ bị thu hồi quyền = 0!).
        expect(find.text('Bé An đã điểm danh đến lớp'), findsNWidgets(2));
        expect(find.text('Thông báo của trẻ đã thu hồi liên kết'), findsNothing);
        verify(() => notifBloc.add(const NotificationsMoreRequested())).called(greaterThanOrEqualTo(1));
      },
    );

    test('ExpensePayrollMapper, AccountingOverviewMapper & ChefMenusBloc: từ chối tiền âm/sai kiểu, bảo toàn dòng tiền âm recordedNet < 0 và cập nhật thực đơn/món ăn dị ứng', () async {
      // 1. ExpensePayrollMapper: parse đúng sổ chi mua sắm & vận hành, từ chối số tiền âm (fail-closed).
      final purchasePage = ExpensePayrollMapper.purchaseExpensePageFromJson({
        'data': [
          {
            '_id': 'pe-1',
            'orderId': 'ord-1',
            'orderCode': 'PO-01',
            'supplierName': 'Thực phẩm Sạch',
            'amount': 2450000,
            'paidAt': '2026-12-10T08:00:00.000Z',
            'method': 'transfer',
            'transactionRef': 'FT-123',
            'documentNumber': 'UNC-01',
            'note': 'Đợt 1',
            'recordedByName': 'Kế toán Lan',
          },
        ],
        'summary': {'count': 1, 'total': 2450000},
      });
      expect(purchasePage.total, 2450000);
      expect(purchasePage.items.single.documentNumber, 'UNC-01');

      final opPage = ExpensePayrollMapper.operatingExpensePageFromJson({
        'data': [
          {
            '_id': 'oe-1',
            'category': 'utilities',
            'payee': 'EVN',
            'description': 'Tiền điện T12',
            'amount': 3100000,
            'paidAt': '2026-12-10T09:00:00.000Z',
            'method': 'transfer',
            'transactionRef': 'FT-456',
            'documentNumber': 'UNC-02',
            'approvalReference': 'DX-req-1',
            'note': 'Đã duyệt',
            'recordedByName': 'Kế toán Lan',
          },
        ],
        'summary': {'count': 1, 'total': 3100000},
      });
      expect(opPage.total, 3100000);
      expect(opPage.items.single.approvalReference, 'DX-req-1');

      expect(
        () => ExpensePayrollMapper.purchaseExpenseFromJson({'_id': 'bad', 'amount': -500}),
        throwsA(isA<AppException>()),
      );

      // 2. AccountingOverviewMapper: lịch sử khóa kỳ, thống kê theo lớp & dòng tiền thâm hụt recordedNet < 0 (KX-07).
      final period = AccountingOverviewMapper.periodFromJson({
        'month': '2026-12',
        'status': 'closed',
        'revision': 3,
        'sourceChanged': true,
        'history': [
          {
            'action': 'close',
            'actorName': 'Hiệu trưởng Thu',
            'at': '2026-12-31T10:00:00.000Z',
            'reason': 'Chốt sổ cuối tháng',
            'revision': 3,
          },
        ],
      });
      expect(period.isOpen, isFalse);
      expect(period.history.single.actorName, 'Hiệu trưởng Thu');

      final report = AccountingOverviewMapper.financeReportFromJson({
        'period': '2026-12',
        'totalInvoices': 20,
        'totalAmount': 80000000,
        'totalPaid': 60000000,
        'totalRemaining': 20000000,
        'statusCounts': {'paid': 14, 'partial': 4, 'unpaid': 2},
        'byClass': [
          {
            'classroomId': 'c1',
            'className': 'Lớp Mầm 1',
            'totalStudents': 20,
            'totalAmount': 80000000,
            'paidAmount': 60000000,
            'paidCount': 14,
          },
        ],
      });
      expect(report.paidCount, 14);
      expect(report.byClass.single.paidAmount, 60000000);

      final summary = AccountingOverviewMapper.accountingSummaryFromJson({
        'month': '2026-12',
        'period': '2026-12',
        'invoicePeriod': {'billed': 50000000, 'paidToDate': 30000000, 'remaining': 20000000, 'overdue': 5000000},
        'payrollPeriod': {'count': 12, 'totalNet': 42000000},
        'cashFlow': {
          'tuitionIncome': 30000000,
          'tuitionRefundOutflow': 1000000,
          'purchaseOutflow': 4000000,
          'operatingOutflow': 3000000,
          'payrollOutflow': 42000000,
          'recordedNet': -20000000,
          'reconciliation': {'matched': 25, 'difference': 1, 'not_recorded': 4},
        },
      });
      expect(summary.recordedNet, -20000000);
      expect(summary.reconciliationDifference, 1);

      // 3. ChefMenusBloc: cập nhật thực đơn & cập nhật món ăn có khai báo dị ứng.
      final kitchenRepo = _MockKitchenRepo();
      when(() => kitchenRepo.getKitchenClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([KitchenClassroomSummary(id: 'c1', name: 'Lớp Mầm 1')]));
      when(
        () => kitchenRepo.getClassroomDietaryAlerts(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success(ClassroomAllergySummary(classroomId: 'c1', classroomName: 'Lớp Mầm 1', alerts: [])),
      );
      when(
        () => kitchenRepo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => kitchenRepo.getDishes(
          search: any(named: 'search'),
          category: any(named: 'category'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => kitchenRepo.updateMenu(
          menuId: any(named: 'menuId'),
          days: any(named: 'days'),
          dietaryType: any(named: 'dietaryType'),
          medicalNotes: any(named: 'medicalNotes'),
          allergensExcluded: any(named: 'allergensExcluded'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          KitchenWeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 50),
        ),
      );
      when(
        () => kitchenRepo.updateDish(
          dishId: any(named: 'dishId'),
          name: any(named: 'name'),
          category: any(named: 'category'),
          calories: any(named: 'calories'),
          servingSizeGram: any(named: 'servingSizeGram'),
          protein: any(named: 'protein'),
          fat: any(named: 'fat'),
          carbs: any(named: 'carbs'),
          allergens: any(named: 'allergens'),
          recipe: any(named: 'recipe'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success(KitchenDish(id: 'd1', name: 'Sữa đậu nành ấm', category: 'drink', allergens: ['soy'])),
      );

      final menusBloc = ChefMenusBloc(kitchenRepo)..add(const ChefMenusStarted());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      menusBloc.add(
        const ChefMenuUpdated(
          menuId: 'm1',
          days: [KitchenMenuDay(dayOfWeek: 'monday')],
          dietaryType: 'allergy_free',
          medicalNotes: 'Không đậu phộng',
          allergensExcluded: ['peanut'],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      menusBloc.add(
        const ChefDishSaved(
          dishId: 'd1',
          name: 'Sữa đậu nành ấm',
          category: 'drink',
          calories: 110,
          allergens: ['soy'],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verify(
        () => kitchenRepo.updateDish(
          dishId: 'd1',
          name: 'Sữa đậu nành ấm',
          category: 'drink',
          calories: 110,
          servingSizeGram: any(named: 'servingSizeGram'),
          protein: any(named: 'protein'),
          fat: any(named: 'fat'),
          carbs: any(named: 'carbs'),
          allergens: const ['soy'],
          recipe: any(named: 'recipe'),
        ),
      ).called(1);
      await menusBloc.close();
    });
  });
}
