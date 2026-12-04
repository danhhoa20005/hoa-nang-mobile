import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/accounting_overview_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/cashbook_audit_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/expense_payroll_mapper.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/cashbook_audit_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/expense_payroll_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_cashbook_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_expenses_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_cashbook_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_expenses_payroll_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_shared_widgets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAccountingRepo extends Mock implements AccountingOpsRepository {}

class _MockCashbookBloc extends MockBloc<AccountantCashbookEvent, AccountantCashbookState>
    implements AccountantCashbookBloc {}

class _MockTuitionBloc extends MockBloc<AccountantTuitionEvent, AccountantTuitionState>
    implements AccountantTuitionBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

const _nov = AccountingMonth(year: 2026, month: 11);
const _dec = AccountingMonth(year: 2026, month: 12);
const _novOpenPeriod = AccountingPeriodInfo(month: '2026-11', status: 'open');
const _decClosedPeriod = AccountingPeriodInfo(month: '2026-12', status: 'closed');

const _novInvoice = AccountantInvoice(
  id: 'inv-nov',
  studentId: 'stu-1',
  studentName: 'Bé An',
  classroomId: 'cls-1',
  className: 'Mầm 1',
  period: '11-2026',
  tuitionBase: 3000000,
  mealFee: 1000000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4000000,
  paidAmount: 0,
  status: 'unpaid',
);

const _decInvoice = AccountantInvoice(
  id: 'inv-dec',
  studentId: 'stu-2',
  studentName: 'Bé Bình',
  classroomId: 'cls-1',
  className: 'Mầm 1',
  period: '12-2026',
  tuitionBase: 3000000,
  mealFee: 1000000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4000000,
  paidAmount: 4000000,
  status: 'paid',
);

const _novCashbook = CashbookSnapshot(
  entries: [
    CashbookLedgerEntry(
      id: 'e-nov',
      source: 'tuition',
      direction: 'in',
      amount: 1000000,
      method: 'cash',
      party: 'Bé An',
    ),
  ],
  daily: [],
  overall: CashMethodTotals.empty,
  totalEntries: 2,
  page: 1,
  totalPages: 2,
);

const _decCashbook = CashbookSnapshot(
  entries: [
    CashbookLedgerEntry(
      id: 'e-dec',
      source: 'tuition',
      direction: 'in',
      amount: 2000000,
      method: 'cash',
      party: 'Bé Bình',
    ),
  ],
  daily: [],
  overall: CashMethodTotals.empty,
  totalEntries: 1,
  page: 1,
  totalPages: 1,
);

const _novSummary = AccountingSummaryReport(
  month: '2026-11',
  period: '11-2026',
  billed: 4000000,
  paidToDate: 1000000,
  remaining: 3000000,
  overdue: 0,
  payrollCount: 1,
  payrollTotalNet: 9000000,
  tuitionIncome: 1000000,
  tuitionRefundOutflow: 0,
  purchaseOutflow: 0,
  operatingOutflow: 0,
  payrollOutflow: 0,
  recordedNet: 1000000,
);

const _novPayrollSummary = PayrollMonthSummary(payrolls: [], totalEmployees: 2, totalNet: 18000000);
const _decPayrollSummary = PayrollMonthSummary(payrolls: [], totalEmployees: 3, totalNet: 27000000);

void main() {
  late _MockAccountingRepo repo;

  setUpAll(() {
    registerFallbackValue(const AccountantCashbookRefreshed());
    registerFallbackValue(const AccountantTuitionRefreshed());
    registerFallbackValue(const AccountantExpensesRefreshed());
  });

  setUp(() {
    repo = _MockAccountingRepo();
  });

  group('F-24 P0-3 Negative totalAmount crash guard', () {
    test(
      'AccountantInvoice.remainingAmount does not throw ArgumentError when totalAmount < 0 and prefers server value',
      () {
        const inv = AccountantInvoice(
          id: 'inv-neg',
          studentId: 'stu-1',
          studentName: 'Bé An',
          classroomId: 'cls-1',
          className: 'Mầm 1',
          period: '12-2026',
          tuitionBase: 0,
          mealFee: 0,
          busFee: 0,
          extraFee: 0,
          discount: 50000,
          totalAmount: -50000,
          paidAmount: 0,
          status: 'unpaid',
        );
        expect(inv.remainingAmount, 0);
        expect(inv.canCollect, isFalse);

        final parsed = TuitionOpsMapper.invoiceFromJson({
          '_id': 'inv-server',
          'studentId': 's1',
          'studentName': 'Bé An',
          'classroomId': 'c1',
          'className': 'Mầm 1',
          'period': '12-2026',
          'totalAmount': -50000,
          'paidAmount': 0,
          'remainingAmount': 125000,
          'status': 'unpaid',
        });
        expect(parsed.remainingAmount, 125000);
      },
    );

    test('ClassFinanceStat.remainingAmount does not throw ArgumentError when totalAmount < 0', () {
      const stat = ClassFinanceStat(
        classroomId: 'cls-1',
        className: 'Mầm 1',
        totalStudents: 1,
        totalAmount: -10000,
        paidAmount: 0,
        paidCount: 0,
      );
      expect(stat.remainingAmount, 0);
    });

    test('ExpenseOrderItem.remainingAmount does not throw ArgumentError when totalAmount < 0', () {
      const order = ExpenseOrderItem(
        id: 'po-neg',
        orderCode: 'PO-NEG',
        supplierName: 'NCC',
        totalAmount: -10000,
        paidAmount: 0,
      );
      expect(order.remainingAmount, 0);
    });
  });

  group('F-24 P0-3 / DATA-03 Fail-closed mapper status defaults', () {
    test('AccountingOverviewMapper.periodFromJson defaults missing status to unknown', () {
      final period = AccountingOverviewMapper.periodFromJson({'month': '2026-12'});
      expect(period.status, 'unknown');
      expect(period.isOpen, isFalse);
      expect(period.isClosed, isFalse);
      expect(period.isUnknown, isTrue);
    });

    test('CashbookAuditMapper.auditEntryFromJson defaults missing result to unknown (not allowed)', () {
      final entry = CashbookAuditMapper.auditEntryFromJson({
        '_id': 'a1',
        'source': 'payroll',
        'operation': 'change',
        'actorName': 'KT',
        'actorRole': 'accountant',
        'action': 'update',
      });
      expect(entry.result, isNot('allowed'));
      expect(entry.result, 'unknown');
    });

    test('ExpensePayrollMapper.expenseOrderFromJson defaults missing status to unknown (not delivered)', () {
      final order = ExpensePayrollMapper.expenseOrderFromJson({
        '_id': 'po1',
        'orderCode': 'PO-1',
        'supplierName': 'NCC',
        'totalAmount': 100000,
      });
      expect(order.status, isNot('delivered'));
      expect(order.status, 'unknown');
    });

    testWidgets('AccountingMonthSwitcher displays statusUnknown chip when period status is unknown', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AccountingMonthSwitcher(
              month: _dec,
              periodInfo: const AccountingPeriodInfo(month: '2026-12', status: 'unknown'),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không xác định'), findsOneWidget);
      expect(find.text('Kỳ kế toán đang mở'), findsNothing);
    });
  });

  group('F-24 P0-3 Cross-month financial leakage & partialFailure on partial failure', () {
    test('AccountantCashbookBloc clears Nov periodInfo, cashbook, summary and emits partialFailure on Dec', () async {
      when(
        () => repo.getCashbook(
          fromDateKey: '2026-11-01',
          toDateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(_novCashbook));
      when(
        () => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novSummary));
      when(
        () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
      when(
        () => repo.getPayrollAuditLogs(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PayrollAuditPageData(items: [], page: 1, pageSize: 10, total: 0)));

      when(
        () => repo.getCashbook(
          fromDateKey: '2026-12-01',
          toDateKey: '2026-12-31',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi sổ quỹ T12')));
      when(
        () => repo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tổng hợp T12')));
      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi kỳ T12')));

      final bloc = AccountantCashbookBloc(repo, initialMonth: _nov);
      bloc.add(const AccountantCashbookStarted(month: _nov));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.periodInfo?.month, '2026-11');
      expect(bloc.state.cashbook, isNotNull);
      expect(bloc.state.partialFailure, isNull);

      bloc.add(const AccountantCashbookMonthChanged(_dec));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.month, _dec);
      expect(bloc.state.periodInfo, isNull);
      expect(bloc.state.cashbook, isNull);
      expect(bloc.state.summary, isNull);
      expect(bloc.state.partialFailure, isA<NetworkFailure>());
      await bloc.close();
    });

    test('AccountantTuitionBloc clears Nov periodInfo, invoices, debtReport and emits partialFailure on Dec', () async {
      when(
        () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
      when(
        () => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([FinanceClassroom(id: 'cls-1', name: 'Mầm 1')]));
      when(
        () => repo.getInvoices(
          periodKey: '11-2026',
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(InvoicePageData(items: [_novInvoice], page: 1, total: 1, totalPages: 1)),
      );
      when(
        () => repo.getDebtReport(
          periodKey: '11-2026',
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            const Result.success(DebtReportData(items: [], totalInvoices: 1, totalDebt: 4000000, overdueDebt: 0)),
      );
      when(
        () => repo.getFeeSchedules('11-2026', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));

      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi kỳ T12')));
      when(
        () => repo.getInvoices(
          periodKey: '12-2026',
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi hóa đơn T12')));
      when(
        () => repo.getDebtReport(
          periodKey: '12-2026',
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi công nợ T12')));
      when(
        () => repo.getFeeSchedules('12-2026', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi biểu phí T12')));

      final bloc = AccountantTuitionBloc(repo, initialMonth: _nov);
      bloc.add(const AccountantTuitionStarted(month: _nov));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.periodInfo?.month, '2026-11');
      expect(bloc.state.invoices, [_novInvoice]);
      expect(bloc.state.debtReport, isNotNull);
      expect(bloc.state.partialFailure, isNull);

      bloc.add(const AccountantTuitionMonthChanged(_dec));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.month, _dec);
      expect(bloc.state.periodInfo, isNull);
      expect(bloc.state.invoices, isEmpty);
      expect(bloc.state.debtReport, isNull);
      expect(bloc.state.partialFailure, isA<ServerFailure>());
      await bloc.close();
    });

    test('AccountantExpensesBloc clears Nov month-scoped data and emits partialFailure on Dec', () async {
      when(
        () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
      when(
        () => repo.getPayrollByMonth(month: 11, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novPayrollSummary));
      when(
        () => repo.getExpenseOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getPurchaseExpenses('11-2026', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PurchaseExpensePageData(items: [], count: 1, total: 500000)));
      when(
        () => repo.getOperatingExpenseRequests(
          status: 'all',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getOperatingExpenses('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(OperatingExpensePageData(items: [], count: 1, total: 300000)));

      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi kỳ T12')));
      when(
        () => repo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi lương T12')));
      when(
        () => repo.getPurchaseExpenses('12-2026', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi chi mua T12')));
      when(
        () => repo.getOperatingExpenses('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi chi VH T12')));

      final bloc = AccountantExpensesBloc(repo, initialMonth: _nov);
      bloc.add(const AccountantExpensesStarted(month: _nov));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.periodInfo?.month, '2026-11');
      expect(bloc.state.payrollSummary, isNotNull);
      expect(bloc.state.partialFailure, isNull);

      bloc.add(const AccountantExpensesMonthChanged(_dec));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.month, _dec);
      expect(bloc.state.periodInfo, isNull);
      expect(bloc.state.payrollSummary, isNull);
      expect(bloc.state.purchaseExpenses, isNull);
      expect(bloc.state.operatingExpenses, isNull);
      expect(bloc.state.partialFailure, isA<ServerFailure>());
      await bloc.close();
    });

    testWidgets('Cashbook, Tuition, and Expenses views render retry banner when partialFailure != null', (
      tester,
    ) async {
      final cashBloc = _MockCashbookBloc();
      when(() => cashBloc.state).thenReturn(
        AccountantCashbookState(
          month: _dec,
          status: LoadStatus.success,
          partialFailure: const NetworkFailure(message: 'Lỗi sổ quỹ'),
        ),
      );
      await tester.pumpWidget(
        _wrap(BlocProvider<AccountantCashbookBloc>.value(value: cashBloc, child: const AccountantCashbookView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppNoticeBanner), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      verify(() => cashBloc.add(const AccountantCashbookRefreshed())).called(1);

      final tuitionBloc = _MockTuitionBloc();
      when(() => tuitionBloc.state).thenReturn(
        AccountantTuitionState(
          month: _dec,
          status: LoadStatus.success,
          partialFailure: const NetworkFailure(message: 'Lỗi học phí'),
        ),
      );
      await tester.pumpWidget(
        _wrap(BlocProvider<AccountantTuitionBloc>.value(value: tuitionBloc, child: const AccountantTuitionView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppNoticeBanner), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      verify(() => tuitionBloc.add(const AccountantTuitionRefreshed())).called(1);

      final expBloc = _MockExpensesBloc();
      when(() => expBloc.state).thenReturn(
        AccountantExpensesState(
          month: _dec,
          status: LoadStatus.success,
          partialFailure: const NetworkFailure(message: 'Lỗi bảng lương'),
        ),
      );
      await tester.pumpWidget(
        _wrap(BlocProvider<AccountantExpensesBloc>.value(value: expBloc, child: const AccountantExpensesPayrollView())),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppNoticeBanner), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      verify(() => expBloc.add(const AccountantExpensesRefreshed())).called(1);
    });
  });

  group('F-24 P1-5 Concurrent pagination cancellation & c.isCancelled checks', () {
    test(
      'AccountantCashbookBloc concurrent entries + audit pagination uses separate tokens and resets spinner on cancel',
      () async {
        final entriesPage2C = Completer<Result<CashbookSnapshot>>();
        final auditPage2C = Completer<Result<PayrollAuditPageData>>();
        Cancellation? entriesToken;
        Cancellation? auditToken;

        const log1 = PayrollAuditLogEntry(
          id: 'a-1',
          source: 'payroll',
          category: 'payroll',
          operation: 'change',
          actorName: 'KT',
          actorRole: 'accountant',
          action: 'reviewed',
        );
        const log2 = PayrollAuditLogEntry(
          id: 'a-2',
          source: 'payroll',
          category: 'payroll',
          operation: 'change',
          actorName: 'KT',
          actorRole: 'accountant',
          action: 'paid',
        );

        when(
          () => repo.getCashbook(
            fromDateKey: '2026-11-01',
            toDateKey: '2026-11-30',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_novCashbook));
        when(
          () => repo.getCashbook(
            fromDateKey: '2026-11-01',
            toDateKey: '2026-11-30',
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          entriesToken = inv.namedArguments[#cancellation] as Cancellation?;
          return entriesPage2C.future;
        });
        when(
          () => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novSummary));
        when(
          () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
        when(() => repo.getPayrollAuditLogs(page: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(PayrollAuditPageData(items: [log1], page: 1, pageSize: 1, total: 2)),
        );
        when(() => repo.getPayrollAuditLogs(page: 2, cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          auditToken = inv.namedArguments[#cancellation] as Cancellation?;
          return auditPage2C.future;
        });

        final bloc = AccountantCashbookBloc(repo, initialMonth: _nov);
        bloc.add(const AccountantCashbookStarted(month: _nov));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        bloc
          ..add(const AccountantCashbookMoreEntriesLoaded())
          ..add(const AccountantAuditMoreLoaded());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(entriesToken?.isCancelled, isFalse);
        expect(auditToken?.isCancelled, isFalse);

        entriesPage2C.complete(
          const Result.success(
            CashbookSnapshot(
              entries: [
                CashbookLedgerEntry(
                  id: 'e-2',
                  source: 'tuition',
                  direction: 'in',
                  amount: 500000,
                  method: 'cash',
                  party: 'Bé B',
                ),
              ],
              daily: [],
              overall: CashMethodTotals.empty,
              totalEntries: 2,
              page: 2,
              totalPages: 2,
            ),
          ),
        );
        auditPage2C.complete(const Result.failure(CancelledFailure()));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.loadingMoreEntries, isFalse);
        expect(bloc.state.loadingMoreAudit, isFalse);
        expect(bloc.state.cashbook?.entries.map((e) => e.id), ['e-nov', 'e-2']);
        expect(bloc.state.auditLogs.map((e) => e.id), ['a-1']);
        expect(log2.id, 'a-2');
        await bloc.close();
      },
    );

    test(
      'AccountantOverviewBloc checks c.isCancelled after wait so late cancelled Success does not overwrite Dec',
      () async {
        final novFinanceC = Completer<Result<FinanceReportSummary>>();
        when(
          () => repo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => novFinanceC.future);
        when(
          () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
        when(() => repo.getProcurementOverview('11-2026', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            ProcurementOverview(
              period: '11-2026',
              pendingEstimate: 0,
              orderedCommitment: 0,
              requestCount: 0,
              orderCount: 0,
            ),
          ),
        );
        when(
          () => repo.getDebtReport(
            periodKey: '11-2026',
            limit: 20,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
        );
        when(
          () => repo.getPayrollByMonth(month: 11, year: 2026, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novPayrollSummary));
        when(
          () => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novSummary));

        const decFin = FinanceReportSummary(
          period: '12-2026',
          totalInvoices: 5,
          totalAmount: 20000000,
          totalPaid: 20000000,
          totalRemaining: 0,
          paidCount: 5,
          partialCount: 0,
          unpaidCount: 0,
        );
        when(
          () => repo.getFinanceReport('12-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(decFin));
        when(
          () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_decClosedPeriod));
        when(() => repo.getProcurementOverview('12-2026', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            ProcurementOverview(
              period: '12-2026',
              pendingEstimate: 0,
              orderedCommitment: 0,
              requestCount: 0,
              orderCount: 0,
            ),
          ),
        );
        when(
          () => repo.getDebtReport(
            periodKey: '12-2026',
            limit: 20,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
        );
        when(
          () => repo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_decPayrollSummary));
        when(
          () => repo.getAccountingSummary('2026-12', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_novSummary));

        final bloc = AccountantOverviewBloc(repo, initialMonth: _nov);
        bloc.add(const AccountantOverviewStarted(month: _nov));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const AccountantOverviewMonthChanged(_dec));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.financeReport?.period, '12-2026');
        expect(bloc.state.periodInfo?.status, 'closed');

        novFinanceC.complete(
          const Result.success(
            FinanceReportSummary(
              period: '11-2026',
              totalInvoices: 1,
              totalAmount: 1000000,
              totalPaid: 0,
              totalRemaining: 1000000,
              paidCount: 0,
              partialCount: 0,
              unpaidCount: 1,
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.month, _dec);
        expect(bloc.state.financeReport?.period, '12-2026');
        expect(bloc.state.periodInfo?.status, 'closed');
        await bloc.close();
      },
    );

    test('Tuition, Expenses, and Cashbook BLoCs check c.isCancelled after wait on cross-bucket month change', () async {
      final novInvC = Completer<Result<InvoicePageData>>();
      final novPayrollC = Completer<Result<PayrollMonthSummary>>();
      final novCashC = Completer<Result<CashbookSnapshot>>();

      when(
        () => repo.getAccountingPeriod('2026-11', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novOpenPeriod));
      when(
        () => repo.getAccountingPeriod('2026-12', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_decClosedPeriod));
      when(
        () => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getInvoices(
          periodKey: '11-2026',
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => novInvC.future);
      when(
        () => repo.getInvoices(
          periodKey: '12-2026',
          classroomId: any(named: 'classroomId'),
          status: any(named: 'status'),
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(InvoicePageData(items: [_decInvoice], page: 1, total: 1, totalPages: 1)),
      );
      when(
        () => repo.getDebtReport(
          periodKey: any(named: 'periodKey'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
      );
      when(
        () => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getRefundRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));

      when(
        () => repo.getPayrollByMonth(month: 11, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => novPayrollC.future);
      when(
        () => repo.getPayrollByMonth(month: 12, year: 2026, cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_decPayrollSummary));
      when(
        () => repo.getExpenseOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getPurchaseExpenses(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PurchaseExpensePageData(items: [], count: 0, total: 0)));
      when(
        () => repo.getOperatingExpenseRequests(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getOperatingExpenses(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(OperatingExpensePageData(items: [], count: 0, total: 0)));

      when(
        () => repo.getCashbook(
          fromDateKey: '2026-11-01',
          toDateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => novCashC.future);
      when(
        () => repo.getCashbook(
          fromDateKey: '2026-12-01',
          toDateKey: '2026-12-31',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(_decCashbook));
      when(
        () => repo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_novSummary));
      when(
        () => repo.getPayrollAuditLogs(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(PayrollAuditPageData(items: [], page: 1, pageSize: 10, total: 0)));

      final tuitionBloc = AccountantTuitionBloc(repo, initialMonth: _nov);
      final expensesBloc = AccountantExpensesBloc(repo, initialMonth: _nov);
      final cashbookBloc = AccountantCashbookBloc(repo, initialMonth: _nov);

      tuitionBloc.add(const AccountantTuitionStarted(month: _nov));
      expensesBloc.add(const AccountantExpensesStarted(month: _nov));
      cashbookBloc.add(const AccountantCashbookStarted(month: _nov));
      await Future<void>.delayed(Duration.zero);

      tuitionBloc.add(const AccountantTuitionMonthChanged(_dec));
      expensesBloc.add(const AccountantExpensesMonthChanged(_dec));
      cashbookBloc.add(const AccountantCashbookMonthChanged(_dec));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      novInvC.complete(const Result.success(InvoicePageData(items: [_novInvoice], page: 1, total: 1, totalPages: 1)));
      novPayrollC.complete(const Result.success(_novPayrollSummary));
      novCashC.complete(const Result.success(_novCashbook));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(tuitionBloc.state.invoices, [_decInvoice]);
      expect(tuitionBloc.state.periodInfo?.status, 'closed');
      expect(expensesBloc.state.payrollSummary?.totalEmployees, 3);
      expect(expensesBloc.state.periodInfo?.status, 'closed');
      expect(cashbookBloc.state.cashbook?.entries.single.id, 'e-dec');
      expect(cashbookBloc.state.periodInfo?.status, 'closed');

      await tuitionBloc.close();
      await expensesBloc.close();
      await cashbookBloc.close();
    });
  });
}
