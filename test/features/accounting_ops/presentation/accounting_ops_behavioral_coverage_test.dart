import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/accounting_ops/data/repositories/accounting_ops_repository_impl.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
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
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_home_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/pages/accountant_tuition_page.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_shared_widgets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_write_recovery_banner.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/operating_expense_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/payroll_action_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/reconciliation_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_fee_schedule_sheet.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_payment_sheets.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_refund_sheets.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockAccountingOpsRepo extends Mock implements AccountingOpsRepository {}

class _MockTuitionBloc extends MockBloc<AccountantTuitionEvent, AccountantTuitionState>
    implements AccountantTuitionBloc {}

class _MockExpensesBloc extends MockBloc<AccountantExpensesEvent, AccountantExpensesState>
    implements AccountantExpensesBloc {}

class _MockCashbookBloc extends MockBloc<AccountantCashbookEvent, AccountantCashbookState>
    implements AccountantCashbookBloc {}

class _MockOverviewBloc extends MockBloc<AccountantOverviewEvent, AccountantOverviewState>
    implements AccountantOverviewBloc {}

const _dec2026 = AccountingMonth(year: 2026, month: 12);
const _nov2026 = AccountingMonth(year: 2026, month: 11);

const _openPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open', revision: 1);
const _closedPeriod = AccountingPeriodInfo(month: '2026-12', status: 'closed', revision: 2);

const _sampleClassroom = FinanceClassroom(id: 'cls-1', name: 'Lớp Mầm 1');

final _sampleOverdueInvoice = AccountantInvoice(
  id: 'inv-1',
  studentId: 'stu-1',
  studentName: 'Bé Trần Minh Khôi',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 200000,
  extraFee: 0,
  discount: 100000,
  totalAmount: 4400000,
  paidAmount: 2000000,
  status: 'partial',
  dueDate: DateTime.utc(2025, 1, 1),
  note: 'Thu đợt 1',
);

final _samplePaidInvoice = AccountantInvoice(
  id: 'inv-2',
  studentId: 'stu-2',
  studentName: 'Bé Lê Bảo Ngọc',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  tuitionBase: 3200000,
  mealFee: 1100000,
  busFee: 0,
  extraFee: 0,
  discount: 0,
  totalAmount: 4300000,
  paidAmount: 4300000,
  status: 'paid',
  dueDate: DateTime.utc(2026, 12, 25),
);

const _sampleDraftPayroll = PayrollRecord(
  id: 'pr-draft-1',
  employeeId: 'emp-1',
  employeeCode: 'GV-01',
  employeeName: 'Cô Hồng Nhung',
  departmentName: 'Khối Mầm',
  month: 12,
  year: 2026,
  baseSalary: 9500000,
  standardWorkDays: 26,
  actualWorkDays: 26,
  paidLeaveDays: 0,
  unpaidLeaveDays: 0,
  overtimeMinutes: 30,
  overtimePay: 100000,
  positionAllowance: 500000,
  lunchAllowance: 650000,
  otherAllowance: 0,
  insuranceDeduction: 997500,
  advancePayment: 0,
  otherDeduction: 0,
  insuranceConfirmed: false,
  deductionShortfall: 0,
  grossSalary: 10750000,
  netSalary: 9752500,
  status: 'draft',
);

const _sampleConfirmedPayroll = PayrollRecord(
  id: 'pr-conf-1',
  employeeId: 'emp-2',
  employeeCode: 'GV-02',
  employeeName: 'Cô Thu Thảo',
  departmentName: 'Khối Chồi',
  month: 12,
  year: 2026,
  baseSalary: 10000000,
  standardWorkDays: 26,
  actualWorkDays: 25,
  paidLeaveDays: 1,
  unpaidLeaveDays: 0,
  overtimeMinutes: 0,
  overtimePay: 0,
  positionAllowance: 500000,
  lunchAllowance: 650000,
  otherAllowance: 200000,
  insuranceDeduction: 1050000,
  advancePayment: 500000,
  otherDeduction: 0,
  insuranceConfirmed: true,
  insuranceBasisNote: 'HĐLĐ 2026 · BHXH 10.5%',
  deductionShortfall: 0,
  grossSalary: 11350000,
  netSalary: 9800000,
  status: 'confirmed',
);

const _sampleApprovedRefund = TuitionRefundEntry(
  id: 'rf-1',
  invoiceId: 'inv-1',
  studentName: 'Bé Trần Minh Khôi',
  className: 'Lớp Mầm 1',
  period: '12-2026',
  invoicePaidAmount: 2000000,
  amount: 600000,
  reason: 'Bé nghỉ ốm có giấy viện',
  status: 'approved',
  requestedByName: 'KT Lan',
  reviewedByName: 'HT Thảo',
);

const _sampleCashTotals = CashMethodTotals(
  cashIn: 2000000,
  cashOut: 500000,
  bankIn: 12000000,
  bankOut: 4000000,
  walletIn: 0,
  walletOut: 0,
  count: 4,
);

const _sampleLedgerEntryA = CashbookLedgerEntry(
  id: 'tx-1',
  source: 'tuition_payment',
  direction: 'in',
  amount: 2000000,
  method: 'cash',
  party: 'Bé Trần Minh Khôi',
  documentNumber: 'PT-001',
  period: '12-2026',
);

const _sampleLedgerEntryB = CashbookLedgerEntry(
  id: 'tx-2',
  source: 'operating_expense',
  direction: 'out',
  amount: 500000,
  method: 'cash',
  party: 'EVN',
  documentNumber: 'PC-002',
  period: '12-2026',
);

const _sampleAuditEntryA = PayrollAuditLogEntry(
  id: 'aud-1',
  source: 'hr_audit',
  category: 'payroll',
  operation: 'status_change',
  actorName: 'KT Lan',
  actorRole: 'accountant',
  action: 'mark_reviewed',
  result: 'success',
);

const _sampleAuditEntryB = PayrollAuditLogEntry(
  id: 'aud-2',
  source: 'hr_audit',
  category: 'payroll',
  operation: 'status_change',
  actorName: 'HT Thảo',
  actorRole: 'principal',
  action: 'confirm_payroll',
  result: 'success',
);

const _sampleAccountingSummary = AccountingSummaryReport(
  month: '2026-12',
  period: '12-2026',
  billed: 8700000,
  paidToDate: 6300000,
  remaining: 2400000,
  overdue: 2400000,
  payrollCount: 2,
  payrollTotalNet: 19552500,
  tuitionIncome: 6300000,
  tuitionRefundOutflow: 0,
  purchaseOutflow: 1500000,
  operatingOutflow: 500000,
  payrollOutflow: 9800000,
  recordedNet: -5500000,
  reconciliationMatched: 1,
);

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('vi'),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, brightness),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: inner!,
    ),
    home: child,
  );
}

Future<void> _setViewport(WidgetTester tester, {double width = 320, double height = 960}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const AccountantTuitionStarted());
    registerFallbackValue(const AccountantExpensesStarted());
    registerFallbackValue(const AccountantCashbookStarted());
    registerFallbackValue(const AccountantOverviewStarted());
    registerFallbackValue(
      const RecordPaymentInput(invoiceId: 'inv-1', amount: 1000, method: 'cash', idempotencyKey: 'idem-fallback-01'),
    );
    registerFallbackValue(
      const PayRefundInput(
        refundId: 'rf-1',
        paidDate: '2026-12-09',
        method: 'cash',
        documentNumber: 'PC-RF-01',
        idempotencyKey: 'idem-rf-fallback',
      ),
    );
    registerFallbackValue(
      const CreateOperatingRequestInput(
        category: 'utilities',
        payee: 'EVN',
        description: 'Tiền điện',
        amount: 500000,
        idempotencyKey: 'idem-opreq-fallback',
      ),
    );
    registerFallbackValue(
      const RecordPurchaseExpenseInput(
        orderId: 'po-1',
        amount: 500000,
        paidAt: '2026-12-09',
        method: 'cash',
        documentNumber: 'PC-FALLBACK',
        idempotencyKey: 'idem-po-fallback',
      ),
    );
  });

  group('T039/HN9-015 AccountingOpsRepositoryImpl failure, scope, conflict, timeout & idempotency branches', () {
    late _MockApiClient api;
    late AccountingOpsRepositoryImpl repo;

    setUp(() {
      api = _MockApiClient();
      var seq = 0;
      repo = AccountingOpsRepositoryImpl(api, idempotencyKeyGenerator: () => 'generated-idem-key-${++seq}-0000');
    });

    test(
      'chặn rỗng invoiceId/paymentId (ValidationFailure) và chặn lệch invoiceId (INVOICE_SCOPE_MISMATCH 403)',
      () async {
        final emptyInv = await repo.getInvoicePayments('   ');
        expect(
          emptyInv.failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'EMPTY_INVOICE_ID', 'EMPTY_INVOICE_ID'),
        );

        final emptyPay = await repo.getPaymentReceipt('');
        expect(
          emptyPay.failureOrNull,
          isA<ValidationFailure>().having((f) => f.code, 'EMPTY_PAYMENT_ID', 'EMPTY_PAYMENT_ID'),
        );

        when(() => api.get('/finance/payment/invoice/inv-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {
                '_id': 'pay-99',
                'invoiceId': 'inv-OTHER-TENANT-CHILD',
                'receiptNumber': 'PT-99',
                'amount': 2000000,
                'method': 'cash',
              },
            ],
          },
        );

        final scopeMismatch = await repo.getInvoicePayments('inv-1');
        expect(
          scopeMismatch.failureOrNull,
          isA<ForbiddenFailure>().having((f) => f.code, 'INVOICE_SCOPE_MISMATCH', 'INVOICE_SCOPE_MISMATCH'),
        );

        // Missing receiptNumber on getPaymentReceipt -> MalformedResponseFailure
        when(() => api.get('/finance/receipt/pay-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': {'receiptNumber': '   ', 'invoiceId': 'inv-1', 'amount': 1000000},
          },
        );
        expect((await repo.getPaymentReceipt('pay-1')).failureOrNull, isA<MalformedResponseFailure>());
      },
    );

    test(
      'ghim Idempotency-Key & bảo toàn TimeoutFailure(isMutation: true) / 409 ConflictFailure trên các giao dịch tiền',
      () async {
        final paymentHeaders = <Map<String, String>?>[];
        when(
          () => api.post(
            '/finance/payment',
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((inv) async {
          paymentHeaders.add(inv.namedArguments[#headers] as Map<String, String>?);
          throw const AppException(TimeoutFailure(isMutation: true, requestId: 'req-pay-timeout'));
        });

        const pinnedKey = 'idem-payment-pinned-20261209';
        final res1 = await repo.recordPayment(
          const RecordPaymentInput(
            invoiceId: 'inv-1',
            amount: 1000000,
            method: 'bank_transfer',
            txnRef: 'FT26343',
            idempotencyKey: pinnedKey,
          ),
        );
        final res2 = await repo.recordPayment(
          const RecordPaymentInput(
            invoiceId: 'inv-1',
            amount: 1000000,
            method: 'bank_transfer',
            txnRef: 'FT26343',
            idempotencyKey: pinnedKey,
          ),
        );
        expect(res1.failureOrNull, isA<TimeoutFailure>().having((f) => f.isMutation, 'isMutation', isTrue));
        expect(res2.failureOrNull, isA<TimeoutFailure>());
        expect(paymentHeaders[0]?['Idempotency-Key'], pinnedKey);
        expect(paymentHeaders[1]?['Idempotency-Key'], pinnedKey);

        // When idempotencyKey is null/blank, repository injects generator key
        await repo.recordPayment(const RecordPaymentInput(invoiceId: 'inv-1', amount: 500000, method: 'cash'));
        expect(paymentHeaders[2]?['Idempotency-Key'], 'generated-idem-key-1-0000');

        // Daily reconciliation sends expectedRevision + changeReason and preserves 409 ConflictFailure
        Map<String, Object?>? capturedReconBody;
        when(() => api.put('/finance/cashbook/reconciliation', body: any(named: 'body'))).thenAnswer((inv) async {
          capturedReconBody = inv.namedArguments[#body] as Map<String, Object?>?;
          throw const AppException(
            ConflictFailure(code: 'REVISION_CONFLICT', message: 'Sổ đối soát đã được cập nhật ở phiên khác'),
          );
        });

        final reconRes = await repo.saveDailyReconciliation(
          const DailyReconciliationInput(
            workDate: '2026-12-09',
            actual: _sampleCashTotals,
            evidenceReference: 'BB-DS-20261209',
            expectedRevision: 2,
            changeReason: 'Bổ sung biên lai chuyển khoản cuối ngày',
          ),
        );
        expect(
          reconRes.failureOrNull,
          isA<ConflictFailure>().having((f) => f.code, 'REVISION_CONFLICT', 'REVISION_CONFLICT'),
        );
        expect(capturedReconBody?['expectedRevision'], 2);
        expect(capturedReconBody?['changeReason'], 'Bổ sung biên lai chuyển khoản cuối ngày');
      },
    );

    test('gọi đúng endpoint phân quyền kế toán (/finance/classrooms, /hr/audit?category=payroll) & bắt MalformedResponseFailure', () async {
      when(() => api.get('/finance/classrooms', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'data': 'invalid-not-a-list'});
      when(
        () => api.get(
          '/hr/audit',
          query: {'category': 'payroll', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const AppException(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
      when(
        () => api.get(
          '/finance/cashbook',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'corrupt-cashbook');

      expect((await repo.getFinanceClassrooms()).failureOrNull, isA<MalformedResponseFailure>());
      expect(
        (await repo.getCashbook(fromDateKey: '2026-12-01', toDateKey: '2026-12-31')).failureOrNull,
        isA<MalformedResponseFailure>(),
      );
      verifyNever(() => api.get('/classrooms', cancellation: any(named: 'cancellation')));
    });
  });

  group('T039/HN9-015 AccountantExpensesBloc, TuitionBloc, CashbookBloc & OverviewBloc behavioral coverage', () {
    late _MockAccountingOpsRepo repo;

    setUp(() {
      repo = _MockAccountingOpsRepo();
    });

    void stubExpensesLoad({
      Result<AccountingPeriodInfo> period = const Result.success(_openPeriod),
      Result<PayrollMonthSummary>? payroll,
    }) {
      when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => period);
      when(
        () => repo.getPayrollByMonth(
          month: any(named: 'month'),
          year: any(named: 'year'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            payroll ??
            const Result.success(
              PayrollMonthSummary(
                payrolls: [_sampleDraftPayroll, _sampleConfirmedPayroll],
                totalEmployees: 2,
                totalNet: 19552500,
              ),
            ),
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
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getOperatingExpenses(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(OperatingExpensePageData(items: [], count: 0, total: 0)));
    }

    blocTest<AccountantExpensesBloc, AccountantExpensesState>(
      'AccountantExpensesBloc: fail-closed khóa kỳ khi getAccountingPeriod lỗi, che lương mặc định, phân biệt 422 với Timeout và khóa ghi xung đột khi còn pendingWrite (KX-01)',
      build: () {
        stubExpensesLoad(period: const Result.failure(ForbiddenFailure(code: 'PERIOD_FORBIDDEN')));
        when(() => repo.recordPurchaseExpense(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        when(() => repo.markPayrollReviewed('pr-draft-1'))
            .thenAnswer((_) async => const Result.failure(ValidationFailure(message: 'Thiếu xác nhận BHXH')));
        return AccountantExpensesBloc(repo, initialMonth: _dec2026);
      },
      act: (b) async {
        b.add(const AccountantExpensesStarted());
        await Future<void>.delayed(Duration.zero);
        b.add(const AccountantSalaryRevealToggled());
        b.add(const AccountantSalaryHidden());
        // 1. Lỗi xác định 422 KHÔNG để lại pendingWrite hay writeRecoveryFailure (AT-04)
        b.add(const AccountantPayrollMarkedReviewed('pr-draft-1'));
        await Future<void>.delayed(Duration.zero);
        // 2. Timeout chi mua sắm ghim pendingWrite + writeRecoveryFailure
        b.add(
          const AccountantPurchaseExpenseRecorded(
            RecordPurchaseExpenseInput(
              orderId: 'po-1',
              amount: 1500000,
              paidAt: '2026-12-09',
              method: 'cash',
              documentNumber: 'PC-101',
              idempotencyKey: 'idem-po-101',
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        // 3. Thao tác ghi khác trong lúc chưa đối soát bị chặn cứng và KHÔNG xóa writeRecoveryFailure/pendingWrite (AT-01)
        b.add(const AccountantPayrollMarkedReviewed('pr-draft-1'));
      },
      expect: () => [
        isA<AccountantExpensesState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<AccountantExpensesState>()
            .having((s) => s.status, 'success with partial', LoadStatus.success)
            .having((s) => s.isPeriodClosed, 'fail-closed when period null', isTrue)
            .having((s) => s.salaryRevealed, 'masked by default', isFalse)
            .having((s) => s.partialFailure, 'partial 403', isA<ForbiddenFailure>()),
        isA<AccountantExpensesState>().having((s) => s.salaryRevealed, 'revealed', isTrue),
        isA<AccountantExpensesState>().having((s) => s.salaryRevealed, 'hidden', isFalse),
        isA<AccountantExpensesState>().having((s) => s.submitStatus, 'submitting review', SubmitStatus.submitting),
        isA<AccountantExpensesState>()
            .having((s) => s.submitStatus, 'validation failure', SubmitStatus.failure)
            .having((s) => s.submitFailure, '422 validation', isA<ValidationFailure>())
            .having((s) => s.writeRecoveryFailure, 'no recovery banner on 422', isNull)
            .having((s) => s.pendingWrite, 'no pendingWrite on 422', isNull),
        isA<AccountantExpensesState>()
            .having((s) => s.submitStatus, 'submitting purchase', SubmitStatus.submitting)
            .having((s) => s.pendingWrite, 'pinned purchase pendingWrite', isA<PendingPurchaseExpenseWrite>()),
        isA<AccountantExpensesState>()
            .having((s) => s.submitStatus, 'purchase failed', SubmitStatus.failure)
            .having((s) => s.writeRecoveryFailure, 'recovery banner set on timeout', isA<TimeoutFailure>())
            .having((s) => s.pendingWrite?.idempotencyKey, 'key preserved', 'idem-po-101'),
        isA<AccountantExpensesState>()
            .having((s) => s.submitStatus, 'conflicting write rejected', SubmitStatus.failure)
            .having(
              (s) => s.submitFailure,
              'locked conflict code',
              isA<ConflictFailure>().having((f) => f.code, 'code', 'EXPENSE_WRITE_RECOVERY_LOCKED'),
            )
            .having((s) => s.writeRecoveryFailure, 'recovery banner NOT cleared', isA<TimeoutFailure>())
            .having((s) => s.pendingWrite?.idempotencyKey, 'pendingWrite NOT cleared', 'idem-po-101'),
      ],
      verify: (_) {
        verify(() => repo.markPayrollReviewed('pr-draft-1')).called(1);
        verify(() => repo.recordPurchaseExpense(any())).called(1);
      },
    );

    blocTest<AccountantTuitionBloc, AccountantTuitionState>(
      'AccountantTuitionBloc: lọc overdue phía client, phân trang không trùng ID, hủy preview cũ khi đổi tháng & gắn writeRecoveryFailure khi thanh toán timeout',
      build: () {
        when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_openPeriod));
        when(() => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleClassroom]));
        when(
          () => repo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            status: any(named: 'status'),
            search: any(named: 'search'),
            page: 1,
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            InvoicePageData(items: [_sampleOverdueInvoice, _samplePaidInvoice], page: 1, totalPages: 2, total: 3),
          ),
        );
        when(
          () => repo.getInvoices(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            status: any(named: 'status'),
            search: any(named: 'search'),
            page: 2,
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            InvoicePageData(
              // Includes duplicate inv-1 plus inv-2 -> deduplicated when statusFilter is null
              items: [_sampleOverdueInvoice, _samplePaidInvoice],
              page: 2,
              totalPages: 2,
              total: 2,
            ),
          ),
        );
        when(
          () => repo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            DebtReportData(
              items: [DebtInvoiceItem(invoice: _sampleOverdueInvoice, remainingAmount: 2400000, overdue: true)],
              totalInvoices: 1,
              totalDebt: 2400000,
              overdueDebt: 2400000,
            ),
          ),
        );
        when(() => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getRefundRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_sampleApprovedRefund]));
        when(() => repo.recordPayment(any()))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        return AccountantTuitionBloc(repo, initialMonth: _dec2026);
      },
      act: (b) async {
        b.add(const AccountantTuitionStarted());
        await Future<void>.delayed(Duration.zero);
        // Load page 2 -> deduplicates overlapping IDs
        b.add(const AccountantTuitionRefreshed(loadMoreInvoices: true));
        await Future<void>.delayed(Duration.zero);
        // Filter overdue -> keeps only _sampleOverdueInvoice
        b.add(const AccountantTuitionStatusFilterChanged('overdue'));
        await Future<void>.delayed(Duration.zero);
        // Payment timeout -> sets writeRecoveryFailure without optimistic balance mutation
        b.add(
          const AccountantTuitionPaymentRecorded(
            RecordPaymentInput(
              invoiceId: 'inv-1',
              amount: 2400000,
              method: 'cash',
              idempotencyKey: 'idem-pay-timeout-01',
            ),
          ),
        );
      },
      expect: () => [
        isA<AccountantTuitionState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<AccountantTuitionState>()
            .having((s) => s.status, 'loaded', LoadStatus.success)
            .having((s) => s.isPeriodClosed, 'period open', isFalse)
            .having((s) => s.invoices.length, '2 invoices', 2)
            .having((s) => s.refundableInvoices.length, '2 refundable', 2),
        isA<AccountantTuitionState>().having((s) => s.loadingMoreInvoices, 'loading more', isTrue),
        isA<AccountantTuitionState>()
            .having((s) => s.loadingMoreInvoices, 'done loading more', isFalse)
            .having((s) => s.invoicePage, 'page 2', 2)
            .having((s) => s.invoices.length, 'deduplicated 2 invoices', 2),
        isA<AccountantTuitionState>()
            .having((s) => s.statusFilter, 'overdue filter', 'overdue')
            .having((s) => s.status, 'refreshing filter', LoadStatus.refreshing),
        isA<AccountantTuitionState>().having((s) => s.invoices.map((e) => e.id).toList(), 'only overdue inv-1', [
          'inv-1',
        ]),
        isA<AccountantTuitionState>().having((s) => s.submitStatus, 'submitting payment', SubmitStatus.submitting),
        isA<AccountantTuitionState>()
            .having((s) => s.submitStatus, 'payment timeout', SubmitStatus.failure)
            .having((s) => s.writeRecoveryFailure, 'recovery banner set', isA<TimeoutFailure>())
            .having((s) => s.invoices.single.paidAmount, 'no optimistic balance change', 2000000),
      ],
    );

    blocTest<AccountantCashbookBloc, AccountantCashbookState>(
      'AccountantCashbookBloc: phân trang sổ quỹ & nhật ký lương chống trùng (id, source) và đặt writeRecoveryFailure khi đối soát gặp 409 Conflict',
      build: () {
        when(
          () => repo.getCashbook(
            fromDateKey: any(named: 'fromDateKey'),
            toDateKey: any(named: 'toDateKey'),
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [_sampleLedgerEntryA],
              daily: [CashbookDaySummary(workDate: '2026-12-09', totals: _sampleCashTotals)],
              overall: _sampleCashTotals,
              totalEntries: 2,
              page: 1,
              totalPages: 2,
            ),
          ),
        );
        when(
          () => repo.getCashbook(
            fromDateKey: any(named: 'fromDateKey'),
            toDateKey: any(named: 'toDateKey'),
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            CashbookSnapshot(
              entries: [_sampleLedgerEntryA, _sampleLedgerEntryB],
              daily: [CashbookDaySummary(workDate: '2026-12-09', totals: _sampleCashTotals)],
              overall: _sampleCashTotals,
              totalEntries: 2,
              page: 2,
              totalPages: 2,
            ),
          ),
        );
        when(() => repo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_sampleAccountingSummary));
        when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_openPeriod));
        when(() => repo.getPayrollAuditLogs(page: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async =>
              const Result.success(PayrollAuditPageData(items: [_sampleAuditEntryA], page: 1, pageSize: 1, total: 2)),
        );
        when(() => repo.getPayrollAuditLogs(page: 2, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            PayrollAuditPageData(items: [_sampleAuditEntryA, _sampleAuditEntryB], page: 2, pageSize: 1, total: 2),
          ),
        );
        when(
          () => repo.saveDailyReconciliation(
            const DailyReconciliationInput(
              workDate: '2026-12-09',
              actual: _sampleCashTotals,
              evidenceReference: 'BB-01',
            ),
          ),
        ).thenAnswer((_) async => const Result.failure(ConflictFailure(code: 'REVISION_CONFLICT')));
        return AccountantCashbookBloc(repo, initialMonth: _dec2026);
      },
      act: (b) async {
        b.add(const AccountantCashbookStarted());
        await Future<void>.delayed(Duration.zero);
        b.add(const AccountantCashbookMoreEntriesLoaded());
        await Future<void>.delayed(Duration.zero);
        b.add(const AccountantAuditMoreLoaded());
        await Future<void>.delayed(Duration.zero);
        b.add(
          const AccountantReconciliationSaved(
            DailyReconciliationInput(workDate: '2026-12-09', actual: _sampleCashTotals, evidenceReference: 'BB-01'),
          ),
        );
      },
      expect: () => [
        isA<AccountantCashbookState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<AccountantCashbookState>()
            .having((s) => s.status, 'loaded', LoadStatus.success)
            .having((s) => s.cashbook?.entries.length, '1 entry', 1)
            .having((s) => s.hasMoreEntries, 'hasMoreEntries', isTrue)
            .having((s) => s.hasMoreAudit, 'hasMoreAudit', isTrue),
        isA<AccountantCashbookState>().having((s) => s.loadingMoreEntries, 'loading entries p2', isTrue),
        isA<AccountantCashbookState>()
            .having((s) => s.cashbook?.entries.length, 'deduplicated 2 entries', 2)
            .having((s) => s.cashbookPage, 'page 2', 2),
        isA<AccountantCashbookState>().having((s) => s.loadingMoreAudit, 'loading audit p2', isTrue),
        isA<AccountantCashbookState>()
            .having((s) => s.auditLogs.length, 'deduplicated 2 audit logs', 2)
            .having((s) => s.auditPage, 'audit page 2', 2),
        isA<AccountantCashbookState>().having((s) => s.submitStatus, 'submitting recon', SubmitStatus.submitting),
        isA<AccountantCashbookState>()
            .having((s) => s.submitStatus, 'recon conflict', SubmitStatus.failure)
            .having((s) => s.writeRecoveryFailure, 'conflict recovery banner', isA<ConflictFailure>()),
      ],
    );

    blocTest<AccountantOverviewBloc, AccountantOverviewState>(
      'AccountantOverviewBloc: giữ null cho chỉ số bị lỗi (tuyệt đối không ép về 0 đ) và theo dõi lỗi độc lập từng nguồn',
      build: () {
        when(() => repo.getFinanceReport(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure()));
        when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(_closedPeriod));
        when(() => repo.getProcurementOverview(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ForbiddenFailure()));
        when(
          () => repo.getDebtReport(
            periodKey: any(named: 'periodKey'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));
        when(
          () => repo.getPayrollByMonth(
            month: any(named: 'month'),
            year: any(named: 'year'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(() => repo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ServerFailure(statusCode: 502)));
        return AccountantOverviewBloc(repo, initialMonth: _dec2026);
      },
      act: (b) => b.add(const AccountantOverviewStarted()),
      expect: () => [
        isA<AccountantOverviewState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<AccountantOverviewState>()
            .having((s) => s.status, 'partial success (period loaded)', LoadStatus.success)
            .having((s) => s.isPeriodClosed, 'closed period', isTrue)
            .having((s) => s.hasPartialFailures, 'hasPartialFailures', isTrue)
            .having((s) => s.failedSourceLabels.length, '5 failed sources', 5)
            .having((s) => s.resolvedTotalBilled, 'null, NOT 0', isNull)
            .having((s) => s.resolvedTotalPaid, 'null, NOT 0', isNull)
            .having((s) => s.resolvedTotalRemaining, 'null, NOT 0', isNull)
            .having((s) => s.resolvedTotalOutflow, 'null, NOT 0', isNull),
      ],
    );
  });

  group('T039/HN9-015 Accounting pages & sheets behavioral tests (320dp + 200%, period lock & idempotency)', () {
    testWidgets(
      'AccountantHomeView, TuitionView, ExpensesPayrollView & CashbookView render ở 320dp + 200% (VI/EN Light/Dark) kèm WriteRecovery & PeriodClosed',
      (tester) async {
        await _setViewport(tester, width: 320, height: 960);

        final overviewBloc = _MockOverviewBloc();
        when(() => overviewBloc.state).thenReturn(
          AccountantOverviewState(
            month: _dec2026,
            status: LoadStatus.success,
            periodInfo: _closedPeriod,
            financeReport: const FinanceReportSummary(
              period: '12-2026',
              totalInvoices: 2,
              totalAmount: 8700000,
              totalPaid: 6300000,
              totalRemaining: 2400000,
              paidCount: 1,
              partialCount: 1,
              unpaidCount: 0,
            ),
            procurement: const ProcurementOverview(
              period: '12-2026',
              pendingEstimate: 1000000,
              orderedCommitment: 1500000,
              requestCount: 1,
              orderCount: 1,
            ),
            payrollSummary: const PayrollMonthSummary(
              payrolls: [_sampleDraftPayroll, _sampleConfirmedPayroll],
              totalEmployees: 2,
              totalNet: 19552500,
            ),
            accountingSummary: _sampleAccountingSummary,
          ),
        );

        for (final (locale, brightness) in const [
          (Locale('vi'), Brightness.light),
          (Locale('vi'), Brightness.dark),
          (Locale('en'), Brightness.light),
          (Locale('en'), Brightness.dark),
        ]) {
          await _setViewport(tester, width: 520, height: 960);
          await tester.pumpWidget(
            _wrapTestApp(
              BlocProvider<AccountantOverviewBloc>.value(
                value: overviewBloc,
                child: AccountantHomeView(key: UniqueKey()),
              ),
              locale: locale,
              brightness: brightness,
              textScale: 1.0,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(PeriodClosedBanner), findsOneWidget);
        }

        final tuitionBloc = _MockTuitionBloc();
        final tuitionEvents = <AccountantTuitionEvent>[];
        when(() => tuitionBloc.add(any())).thenAnswer((inv) {
          tuitionEvents.add(inv.positionalArguments.first as AccountantTuitionEvent);
        });
        when(() => tuitionBloc.state).thenReturn(
          AccountantTuitionState(
            month: _dec2026,
            status: LoadStatus.success,
            periodInfo: _closedPeriod,
            writeRecoveryFailure: const TimeoutFailure(isMutation: true),
          ),
        );

        final expensesBloc = _MockExpensesBloc();
        when(() => expensesBloc.state).thenReturn(
          AccountantExpensesState(
            month: _dec2026,
            status: LoadStatus.success,
            periodInfo: _closedPeriod,
            writeRecoveryFailure: const ConflictFailure(message: 'Xung đột phiên bản phiếu chi'),
          ),
        );

        final cashbookBloc = _MockCashbookBloc();
        when(() => cashbookBloc.state).thenReturn(
          AccountantCashbookState(month: _dec2026, status: LoadStatus.failure, failure: const NetworkFailure()),
        );

        for (final (locale, brightness) in const [(Locale('vi'), Brightness.light), (Locale('en'), Brightness.dark)]) {
          await _setViewport(tester, width: 320, height: 960);
          await tester.pumpWidget(
            _wrapTestApp(
              BlocProvider<AccountantTuitionBloc>.value(
                value: tuitionBloc,
                child: AccountantTuitionView(key: UniqueKey()),
              ),
              locale: locale,
              brightness: brightness,
              textScale: 2.0,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AccountingWriteRecoveryBanner), findsOneWidget);
          expect(find.byType(AppUnknownWriteState), findsOneWidget);

          await tester.pumpWidget(
            _wrapTestApp(
              BlocProvider<AccountantExpensesBloc>.value(
                value: expensesBloc,
                child: AccountantExpensesPayrollView(key: UniqueKey()),
              ),
              locale: locale,
              brightness: brightness,
              textScale: 2.0,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AppConflictState), findsOneWidget);

          await tester.pumpWidget(
            _wrapTestApp(
              BlocProvider<AccountantCashbookBloc>.value(
                value: cashbookBloc,
                child: AccountantCashbookView(key: UniqueKey()),
              ),
              locale: locale,
              brightness: brightness,
              textScale: 2.0,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AppErrorState), findsOneWidget);
        }

        // Verify write-recovery reconcile button triggers reload on AccountantTuitionView
        await tester.pumpWidget(
          _wrapTestApp(
            BlocProvider<AccountantTuitionBloc>.value(
              value: tuitionBloc,
              child: AccountantTuitionView(key: UniqueKey()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final reloadBtn = find.descendant(
          of: find.byType(AccountingWriteRecoveryBanner),
          matching: find.byType(TextButton),
        );
        await tester.ensureVisible(reloadBtn);
        await tester.tap(reloadBtn);
        await tester.pump();
        expect(tuitionEvents.whereType<AccountantTuitionRefreshed>(), isNotEmpty);
      },
    );

    testWidgets(
      'showInvoiceActionsSheet khóa nút thu/điều chỉnh khi kỳ đóng; showRecordPaymentSheet kiểm tra biên tiền & ghim Idempotency-Key',
      (tester) async {
        await _setViewport(tester, width: 420, height: 960);
        final tuitionBloc = _MockTuitionBloc();
        final stateCtrl = StreamController<AccountantTuitionState>.broadcast();
        addTearDown(stateCtrl.close);
        when(() => tuitionBloc.stream).thenAnswer((_) => stateCtrl.stream);
        when(() => tuitionBloc.state).thenReturn(AccountantTuitionState(month: _dec2026, status: LoadStatus.success));

        final recordedKeys = <String?>[];
        when(() => tuitionBloc.add(any())).thenAnswer((inv) {
          final ev = inv.positionalArguments.first;
          if (ev is AccountantTuitionPaymentRecorded) {
            recordedKeys.add(ev.input.idempotencyKey);
          }
        });

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          showInvoiceActionsSheet(ctx, invoice: _sampleOverdueInvoice, isPeriodClosed: true),
                      child: const Text('Mở hành động kỳ đóng'),
                    ),
                    ElevatedButton(
                      onPressed: () => showRecordPaymentSheet(ctx, invoice: _sampleOverdueInvoice, bloc: tuitionBloc),
                      child: const Text('Mở ghi thu'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. Period closed disables collect & adjust buttons, leaves view receipts enabled
        await tester.tap(find.text('Mở hành động kỳ đóng'));
        await tester.pumpAndSettle();
        final buttons = tester.widgetList<AppButton>(find.byType(AppButton)).toList();
        expect(buttons[0].onPressed, isNull);
        expect(buttons[1].onPressed, isNull);
        expect(buttons[2].onPressed, isNotNull);
        Navigator.of(tester.element(find.byType(AppButton).first)).pop();
        await tester.pumpAndSettle();

        // 2. RecordPaymentSheet: bank_transfer requires txnRef -> slider disabled until filled; cash pins Idempotency-Key across retry
        await tester.tap(find.text('Mở ghi thu'));
        await tester.pumpAndSettle();

        var slider = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
        expect(slider.enabled, isFalse); // bank_transfer without txnRef

        // Amount exceeding remainingAmount (2,400,000) keeps slider locked even on cash
        await tester.tap(find.text('Tiền mặt'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, '9999999');
        await tester.pumpAndSettle();
        slider = tester.widget<LucianSlideConfirm>(find.byType(LucianSlideConfirm));
        expect(slider.enabled, isFalse);

        // Valid amount -> slide to submit
        await tester.enterText(find.byType(TextField).first, '2400000');
        await tester.pumpAndSettle();
        final thumb = find.byIcon(Icons.double_arrow_rounded);
        await tester.ensureVisible(thumb);
        await tester.drag(thumb, const Offset(650, 0));
        await tester.pumpAndSettle();

        // Simulate TimeoutFailure(isMutation: true) and retry same payload -> identical Idempotency-Key
        final failState = AccountantTuitionState(
          month: _dec2026,
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: const TimeoutFailure(isMutation: true),
        );
        when(() => tuitionBloc.state).thenReturn(failState);
        stateCtrl.add(failState);
        await tester.pumpAndSettle();

        await tester.ensureVisible(thumb);
        await tester.drag(thumb, const Offset(650, 0));
        await tester.pumpAndSettle();

        expect(recordedKeys, hasLength(2));
        expect(recordedKeys[0], isNotNull);
        expect(recordedKeys[1], recordedKeys[0]);
      },
    );

    testWidgets(
      'showFeeScheduleSheet, showAdjustInvoiceSheet & showCreateRefundSheet kiểm tra biên dữ liệu âm, vượt dư nợ và lý do ngắn',
      (tester) async {
        await _setViewport(tester, width: 420, height: 1000);
        FeeScheduleInput? savedSchedule;
        InvoiceAdjustmentInput? savedAdjustment;
        CreateRefundInput? savedRefund;

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        savedSchedule = await showFeeScheduleSheet(
                          ctx,
                          month: _nov2026,
                          classrooms: const [_sampleClassroom],
                        );
                      },
                      child: const Text('Mở biểu phí'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        savedAdjustment = await showAdjustInvoiceSheet(ctx, invoice: _sampleOverdueInvoice);
                      },
                      child: const Text('Mở điều chỉnh'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        savedRefund = await showCreateRefundSheet(ctx, refundableInvoices: [_sampleOverdueInvoice]);
                      },
                      child: const Text('Mở hoàn phí'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. FeeScheduleSheet: invalid date rejected, valid date returns FeeScheduleInput
        await tester.tap(find.text('Mở biểu phí'));
        await tester.pumpAndSettle();
        final schedFields = find.byType(TextField);
        await tester.enterText(schedFields.at(5), 'bad-date');
        final saveSchedBtn = find.byType(AppButton).last;
        await tester.ensureVisible(saveSchedBtn);
        await tester.tap(saveSchedBtn);
        await tester.pumpAndSettle();
        expect(savedSchedule, isNull);
        expect(find.byType(AppInlineErrorText), findsOneWidget);

        await tester.enterText(schedFields.at(5), '2026-11-25');
        await tester.tap(find.text('Lớp Mầm 1'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(saveSchedBtn);
        await tester.tap(saveSchedBtn);
        await tester.pumpAndSettle();
        expect(savedSchedule?.period, '11-2026');
        expect(savedSchedule?.classroomId, 'cls-1');

        // 2. AdjustInvoiceSheet: discount > remainingAmount (2,400,000) rejected, short reason (< 5) rejected, valid succeeds
        await tester.tap(find.text('Mở điều chỉnh'));
        await tester.pumpAndSettle();
        final adjFields = find.byType(TextField);
        await tester.enterText(adjFields.at(0), '3000000'); // > 2,400,000 remaining
        await tester.enterText(adjFields.at(1), 'Miễn giảm học bổng');
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(savedAdjustment, isNull);
        expect(find.byType(AppInlineErrorText), findsOneWidget);

        await tester.enterText(adjFields.at(0), '200000');
        await tester.enterText(adjFields.at(1), 'ngắn'); // 4 chars < 5
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(savedAdjustment, isNull);

        await tester.enterText(adjFields.at(1), 'Miễn giảm anh chị em ruột');
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(savedAdjustment?.amount, 200000);

        // 3. CreateRefundSheet: refund > paidAmount (2,000,000) rejected, valid succeeds
        await tester.tap(find.text('Mở hoàn phí'));
        await tester.pumpAndSettle();
        final refFields = find.byType(TextField);
        await tester.enterText(refFields.at(0), '2500000'); // > 2,000,000 paid
        await tester.enterText(refFields.at(1), 'Nghỉ ốm dài ngày');
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(savedRefund, isNull);
        expect(find.byType(AppInlineErrorText), findsOneWidget);

        await tester.enterText(refFields.at(0), '500000');
        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();
        expect(savedRefund?.amount, 500000);
      },
    );

    testWidgets(
      'showCreateOperatingRequestSheet, showPayrollAdjustSheet & showDailyReconciliationSheet bảo vệ idempotency, căn cứ BHXH và revision > 0',
      (tester) async {
        await _setViewport(tester, width: 420, height: 1050);
        final expBloc = _MockExpensesBloc();
        final expCtrl = StreamController<AccountantExpensesState>.broadcast();
        addTearDown(expCtrl.close);
        when(() => expBloc.stream).thenAnswer((_) => expCtrl.stream);
        when(() => expBloc.state).thenReturn(AccountantExpensesState(month: _dec2026, status: LoadStatus.success));

        final opReqKeys = <String?>[];
        when(() => expBloc.add(any())).thenAnswer((inv) {
          final ev = inv.positionalArguments.first;
          if (ev is AccountantOperatingRequestCreated) {
            opReqKeys.add(ev.input.idempotencyKey);
          }
        });

        PayrollAdjustmentInput? payrollAdj;
        DailyReconciliationInput? reconInput;

        const existingReconDay = CashbookDaySummary(
          workDate: '2026-12-09',
          totals: _sampleCashTotals,
          reconciliation: DailyReconciliationInfo(
            id: 'rec-1',
            actual: _sampleCashTotals,
            bookSnapshot: _sampleCashTotals,
            evidenceReference: 'BB-CU-01',
            revision: 1,
            recordedByName: 'KT Lan',
            status: 'matched',
          ),
        );

        await tester.pumpWidget(
          _wrapTestApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showCreateOperatingRequestSheet(ctx, bloc: expBloc),
                      child: const Text('Mở đề xuất chi'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        payrollAdj = await showPayrollAdjustSheet(ctx, record: _sampleDraftPayroll);
                      },
                      child: const Text('Mở sửa lương'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        reconInput = await showDailyReconciliationSheet(ctx, day: existingReconDay);
                      },
                      child: const Text('Mở đối soát lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. CreateOperatingRequestSheet: pins Idempotency-Key across TimeoutFailure + retry
        await tester.tap(find.text('Mở đề xuất chi'));
        await tester.pumpAndSettle();
        final opFields = find.byType(TextField);
        await tester.enterText(opFields.at(0), 'Công ty Điện lực');
        await tester.enterText(opFields.at(1), 'Thanh toán điện tháng 12');
        await tester.enterText(opFields.at(2), '4500000');
        await tester.tap(find.byType(AppButton).last);
        await tester.pump();

        final failExp = AccountantExpensesState(
          month: _dec2026,
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: const TimeoutFailure(isMutation: true),
        );
        when(() => expBloc.state).thenReturn(failExp);
        expCtrl.add(failExp);
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pump();
        expect(opReqKeys, hasLength(2));
        expect(opReqKeys[0], isNotNull);
        expect(opReqKeys[1], opReqKeys[0]);

        // Pop sheet on success
        final okExp = AccountantExpensesState(
          month: _dec2026,
          status: LoadStatus.success,
          submitStatus: SubmitStatus.success,
        );
        when(() => expBloc.state).thenReturn(okExp);
        expCtrl.add(okExp);
        await tester.pumpAndSettle();

        // 2. PayrollAdjustSheet: confirming insurance without insuranceBasisNote is blocked
        await tester.tap(find.text('Mở sửa lương'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        final savePayrollBtn = find.byType(AppButton).last;
        await tester.ensureVisible(savePayrollBtn);
        await tester.tap(savePayrollBtn);
        await tester.pumpAndSettle();
        expect(payrollAdj, isNull);
        expect(find.byType(AppInlineErrorText), findsOneWidget);

        await tester.enterText(find.byType(TextField).at(4), 'HĐLĐ 2026 · BHXH 10.5%');
        await tester.ensureVisible(savePayrollBtn);
        await tester.tap(savePayrollBtn);
        await tester.pumpAndSettle();
        expect(payrollAdj?.insuranceConfirmed, isTrue);
        expect(payrollAdj?.insuranceBasisNote, 'HĐLĐ 2026 · BHXH 10.5%');

        // 3. DailyReconciliationSheet with revision == 1 requires changeReason >= 5 chars
        await tester.tap(find.text('Mở đối soát lại'));
        await tester.pumpAndSettle();
        final saveReconBtn = find.byType(AppButton).last;
        await tester.ensureVisible(saveReconBtn);
        await tester.tap(saveReconBtn);
        await tester.pumpAndSettle();
        expect(reconInput, isNull);
        expect(find.byType(AppInlineErrorText), findsOneWidget);

        await tester.enterText(find.byType(TextField).last, 'Cập nhật lại biên bản kiểm quỹ cuối ca');
        await tester.ensureVisible(saveReconBtn);
        await tester.tap(saveReconBtn);
        await tester.pumpAndSettle();
        expect(reconInput?.expectedRevision, 1);
        expect(reconInput?.changeReason, 'Cập nhật lại biên bản kiểm quỹ cuối ca');
      },
    );
  });
}
