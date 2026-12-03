import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_detail_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_detail_repository.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_invoice_detail_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_quick_report_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_status_helpers.dart';

class _MockOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockDetailRepo extends Mock implements AccountingDetailRepository {}

class _RecordingBlocObserver extends BlocObserver {
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(bloc, error, stackTrace);
  }
}

const _month = AccountingMonth(year: 2026, month: 12);
const _prevMonth = AccountingMonth(year: 2026, month: 11);

const _emptyPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open');
const _emptyFinance = FinanceReportSummary(
  period: '12-2026',
  totalInvoices: 1,
  totalAmount: 1000000,
  totalPaid: 1000000,
  totalRemaining: 0,
  paidCount: 1,
  partialCount: 0,
  unpaidCount: 0,
);
const _emptyProcurement = ProcurementOverview(
  period: '12-2026',
  pendingEstimate: 0,
  orderedCommitment: 0,
  requestCount: 0,
  orderCount: 0,
);
const _emptyDebt = DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0);
const _emptyPayroll = PayrollMonthSummary(payrolls: [], totalEmployees: 0, totalNet: 0);
const _emptySummary = AccountingSummaryReport(
  month: '2026-12',
  period: '12-2026',
  billed: 0,
  paidToDate: 0,
  remaining: 0,
  overdue: 0,
  payrollCount: 0,
  payrollTotalNet: 0,
  tuitionIncome: 0,
  tuitionRefundOutflow: 0,
  purchaseOutflow: 0,
  operatingOutflow: 0,
  payrollOutflow: 0,
  recordedNet: 0,
);
const _emptyCashbook = CashbookSnapshot(entries: [], daily: [], overall: CashMethodTotals.empty, totalEntries: 0);

void main() {
  late _MockOpsRepo opsRepo;
  late _MockDetailRepo detailRepo;
  late _RecordingBlocObserver observer;
  late BlocObserver previousObserver;

  setUp(() {
    opsRepo = _MockOpsRepo();
    detailRepo = _MockDetailRepo();
    previousObserver = Bloc.observer;
    observer = _RecordingBlocObserver();
    Bloc.observer = observer;
  });

  tearDown(() {
    Bloc.observer = previousObserver;
  });

  group('UX-04 Mid-flight close & restartable superseding safety (accounting_ops)', () {
    test(
      'AccountantInvoiceDetailBloc đóng giữa chừng khi tải điều chỉnh/thanh toán & học phí trẻ không ném lỗi',
      () async {
        final uncaught = <Object>[];
        await runZonedGuarded(() async {
          final adjCompleter = Completer<Result<List<InvoiceAdjustmentRecord>>>();
          final payCompleter = Completer<Result<List<InvoicePaymentRecord>>>();
          final stuCompleter = Completer<Result<List<AccountantInvoice>>>();

          when(
            () => detailRepo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation')),
          ).thenAnswer((_) => adjCompleter.future);
          when(
            () => opsRepo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')),
          ).thenAnswer((_) => payCompleter.future);
          when(
            () => detailRepo.getStudentTuition('stu-1', cancellation: any(named: 'cancellation')),
          ).thenAnswer((_) => stuCompleter.future);

          final bloc = AccountantInvoiceDetailBloc(opsRepo, detailRepo);
          bloc.add(const AccountantInvoiceDetailLoaded('inv-1'));
          bloc.add(const AccountantStudentTuitionLoaded('stu-1'));
          await Future<void>.delayed(Duration.zero);

          await bloc.close();

          adjCompleter.complete(const Result.success([]));
          payCompleter.complete(const Result.success([]));
          stuCompleter.complete(const Result.success([]));
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }, (err, _) => uncaught.add(err));

        expect(uncaught, isEmpty);
        expect(observer.errors, isEmpty);
      },
    );

    test('AccountantInvoiceDetailBloc restartable() bỏ qua kết quả cũ đến trễ mà không ném StateError', () async {
      final uncaught = <Object>[];
      late AccountantInvoiceDetailBloc bloc;
      await runZonedGuarded(() async {
        final slowFirst = Completer<Result<List<AccountantInvoice>>>();
        final fastSecond = Completer<Result<List<AccountantInvoice>>>();

        when(
          () => detailRepo.getStudentTuition('stu-1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => slowFirst.future);
        when(
          () => detailRepo.getStudentTuition('stu-2', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => fastSecond.future);

        bloc = AccountantInvoiceDetailBloc(opsRepo, detailRepo);
        bloc.add(const AccountantStudentTuitionLoaded('stu-1'));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const AccountantStudentTuitionLoaded('stu-2'));
        await Future<void>.delayed(Duration.zero);

        fastSecond.complete(
          const Result.success([
            AccountantInvoice(
              id: 'inv-2',
              studentId: 'stu-2',
              studentName: 'Bé Minh Khôi',
              classroomId: 'cls-2',
              className: 'Lớp Chồi 1',
              period: '12-2026',
              tuitionBase: 3000000,
              mealFee: 1000000,
              busFee: 0,
              extraFee: 0,
              discount: 0,
              totalAmount: 4000000,
              paidAmount: 4000000,
              status: 'paid',
            ),
          ]),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Yêu cầu cũ hoàn thành sau khi đã bị restartable() thay thế
        slowFirst.complete(const Result.success([]));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await bloc.close();
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
      expect(bloc.state.studentStatus, LoadStatus.success);
      expect(bloc.state.studentInvoices.map((e) => e.id), ['inv-2']);
    });

    test('AccountantOverviewBloc đóng giữa chừng khi 6 API tổng quan đang pending hoàn tất sạch', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final financeC = Completer<Result<FinanceReportSummary>>();
        final periodC = Completer<Result<AccountingPeriodInfo>>();
        final procC = Completer<Result<ProcurementOverview>>();
        final debtC = Completer<Result<DebtReportData>>();
        final payrollC = Completer<Result<PayrollMonthSummary>>();
        final summaryC = Completer<Result<AccountingSummaryReport>>();

        when(
          () => opsRepo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => financeC.future);
        when(
          () => opsRepo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => periodC.future);
        when(
          () => opsRepo.getProcurementOverview('12-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => procC.future);
        when(
          () => opsRepo.getDebtReport(
            periodKey: '12-2026',
            limit: 20,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => debtC.future);
        when(
          () => opsRepo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => payrollC.future);
        when(
          () => opsRepo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => summaryC.future);

        final bloc = AccountantOverviewBloc(opsRepo, initialMonth: _month);
        bloc.add(const AccountantOverviewStarted(month: _month));
        await Future<void>.delayed(Duration.zero);

        await bloc.close();

        financeC.complete(const Result.success(_emptyFinance));
        periodC.complete(const Result.success(_emptyPeriod));
        procC.complete(const Result.success(_emptyProcurement));
        debtC.complete(const Result.success(_emptyDebt));
        payrollC.complete(const Result.success(_emptyPayroll));
        summaryC.complete(const Result.success(_emptySummary));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });

    test('AccountantPendingQueueBloc & AccountantQuickReportBloc đóng giữa chừng không ném StateError', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final refundC = Completer<Result<List<TuitionRefundEntry>>>();
        final orderC = Completer<Result<List<ExpenseOrderItem>>>();
        final opReqC = Completer<Result<List<OperatingExpenseRequestItem>>>();
        final payrollC = Completer<Result<PayrollMonthSummary>>();
        final cashC = Completer<Result<CashbookSnapshot>>();
        final periodC = Completer<Result<AccountingPeriodInfo>>();
        final debtC = Completer<Result<DebtReportData>>();
        final summaryC = Completer<Result<AccountingSummaryReport>>();
        final financeC = Completer<Result<FinanceReportSummary>>();
        final reportsC = Completer<Result<List<SavedPeriodicReport>>>();
        final detailC = Completer<Result<SavedPeriodicReport>>();

        when(
          () => opsRepo.getRefundRequests(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => refundC.future);
        when(() => opsRepo.getExpenseOrders(cancellation: any(named: 'cancellation'))).thenAnswer((_) => orderC.future);
        when(
          () => opsRepo.getOperatingExpenseRequests(
            status: 'approved',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => opReqC.future);
        when(
          () => opsRepo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => payrollC.future);
        when(
          () => opsRepo.getCashbook(
            fromDateKey: any(named: 'fromDateKey'),
            toDateKey: any(named: 'toDateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => cashC.future);
        when(
          () => opsRepo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => periodC.future);
        when(
          () => opsRepo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => debtC.future);
        when(
          () => opsRepo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => summaryC.future);
        when(
          () => opsRepo.getFinanceReport(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => financeC.future);
        when(
          () => detailRepo.getSavedReports(
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => reportsC.future);
        when(
          () => detailRepo.getSavedReportDetail(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => detailC.future);

        final queueBloc = AccountantPendingQueueBloc(opsRepo);
        final reportBloc = AccountantQuickReportBloc(opsRepo, detailRepo);
        queueBloc.add(const AccountantPendingQueueLoaded(_month));
        reportBloc
          ..add(const AccountantQuickReportLoaded(_month))
          ..add(const AccountantSavedReportDetailLoaded('rep-1'));
        await Future<void>.delayed(Duration.zero);

        await queueBloc.close();
        await reportBloc.close();

        refundC.complete(const Result.success([]));
        orderC.complete(const Result.success([]));
        opReqC.complete(const Result.success([]));
        payrollC.complete(const Result.success(_emptyPayroll));
        cashC.complete(const Result.success(_emptyCashbook));
        periodC.complete(const Result.success(_emptyPeriod));
        debtC.complete(const Result.success(_emptyDebt));
        summaryC.complete(const Result.success(_emptySummary));
        financeC.complete(const Result.success(_emptyFinance));
        reportsC.complete(const Result.success([]));
        detailC.complete(
          const Result.success(
            SavedPeriodicReport(
              id: 'rep-1',
              reportType: 'finance',
              period: 'monthly',
              periodValue: '12-2026',
              generatedByName: 'KT Lan',
              status: 'draft',
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });

    test('AccountantCashbookBloc, AccountantExpensesBloc & AccountantTuitionBloc đóng giữa chừng an toàn', () async {
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        final cashC = Completer<Result<CashbookSnapshot>>();
        final summaryC = Completer<Result<AccountingSummaryReport>>();
        final periodC = Completer<Result<AccountingPeriodInfo>>();
        final auditC = Completer<Result<PayrollAuditPageData>>();
        final payrollC = Completer<Result<PayrollMonthSummary>>();
        final orderC = Completer<Result<List<ExpenseOrderItem>>>();
        final purchaseC = Completer<Result<PurchaseExpensePageData>>();
        final opReqC = Completer<Result<List<OperatingExpenseRequestItem>>>();
        final opExpC = Completer<Result<OperatingExpensePageData>>();
        final classC = Completer<Result<List<FinanceClassroom>>>();
        final invC = Completer<Result<InvoicePageData>>();
        final debtC = Completer<Result<DebtReportData>>();
        final schedC = Completer<Result<List<FeeScheduleEntry>>>();
        final refundC = Completer<Result<List<TuitionRefundEntry>>>();

        when(
          () => opsRepo.getCashbook(
            fromDateKey: any(named: 'fromDateKey'),
            toDateKey: any(named: 'toDateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => cashC.future);
        when(
          () => opsRepo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => summaryC.future);
        when(
          () => opsRepo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => periodC.future);
        when(
          () => opsRepo.getPayrollAuditLogs(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => auditC.future);
        when(
          () => opsRepo.getPayrollByMonth(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => payrollC.future);
        when(() => opsRepo.getExpenseOrders(cancellation: any(named: 'cancellation'))).thenAnswer((_) => orderC.future);
        when(
          () => opsRepo.getPurchaseExpenses(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => purchaseC.future);
        when(
          () => opsRepo.getOperatingExpenseRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => opReqC.future);
        when(
          () => opsRepo.getOperatingExpenses(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => opExpC.future);
        when(
          () => opsRepo.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => classC.future);
        when(
          () => opsRepo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            status: any(named: 'status'),
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => invC.future);
        when(
          () => opsRepo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => debtC.future);
        when(
          () => opsRepo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => schedC.future);
        when(
          () => opsRepo.getRefundRequests(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => refundC.future);

        final cashBloc = AccountantCashbookBloc(opsRepo, initialMonth: _month);
        final expBloc = AccountantExpensesBloc(opsRepo, initialMonth: _month);
        final tuitionBloc = AccountantTuitionBloc(opsRepo, initialMonth: _month);

        cashBloc.add(const AccountantCashbookMonthChanged(_prevMonth));
        expBloc.add(const AccountantExpensesStarted(month: _month));
        tuitionBloc.add(const AccountantTuitionStarted(month: _month));
        await Future<void>.delayed(Duration.zero);

        await cashBloc.close();
        await expBloc.close();
        await tuitionBloc.close();

        cashC.complete(const Result.success(_emptyCashbook));
        summaryC.complete(const Result.success(_emptySummary));
        periodC.complete(const Result.success(_emptyPeriod));
        auditC.complete(const Result.success(PayrollAuditPageData(items: [], page: 1, pageSize: 20, total: 0)));
        payrollC.complete(const Result.success(_emptyPayroll));
        orderC.complete(const Result.success([]));
        purchaseC.complete(const Result.success(PurchaseExpensePageData(items: [], total: 0, count: 0)));
        opReqC.complete(const Result.success([]));
        opExpC.complete(const Result.success(OperatingExpensePageData(items: [], total: 0, count: 0)));
        classC.complete(const Result.success([]));
        invC.complete(const Result.success(InvoicePageData(items: [], page: 1, totalPages: 1, total: 0)));
        debtC.complete(const Result.success(_emptyDebt));
        schedC.complete(const Result.success([]));
        refundC.complete(const Result.success([]));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }, (err, _) => uncaught.add(err));

      expect(uncaught, isEmpty);
      expect(observer.errors, isEmpty);
    });
  });

  group('UX-03 AccountingStatusHelpers localization safeguards', () {
    test('dịch danh mục cảnh báo, thao tác kiểm toán và vai trò sang tiếng Việt', () {
      expect(AccountingStatusHelpers.alertCategoryLabel('overdue_debt'), 'Công nợ học phí');
      expect(AccountingStatusHelpers.alertCategoryLabel('Công nợ học phí'), 'Công nợ học phí');
      expect(AccountingStatusHelpers.alertCategoryLabel('payroll'), 'Bảng lương tháng');
      expect(AccountingStatusHelpers.auditOperationLabel('change'), 'Thay đổi dữ liệu');
      expect(AccountingStatusHelpers.auditOperationLabel('blocked'), 'Bị chặn quyền');
      expect(AccountingStatusHelpers.actorRoleLabel('accountant'), 'Kế toán');
      expect(AccountingStatusHelpers.actorRoleLabel('principal'), 'Ban Giám hiệu');
    });
  });
}
