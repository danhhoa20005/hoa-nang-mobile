import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_pending_queue_event.dart';
part 'accountant_pending_queue_state.dart';

typedef _QueueBundle = (
  Result<List<TuitionRefundEntry>>,
  Result<List<ExpenseOrderItem>>,
  Result<List<OperatingExpenseRequestItem>>,
  Result<PayrollMonthSummary>,
  Result<CashbookSnapshot>,
  Result<AccountingPeriodInfo>,
  Result<DebtReportData>,
  Result<AccountingSummaryReport>,
);

/// BLoC gom hàng đợi giải ngân thực tế (`AC05`) và cảnh báo tài chính trung tính (`AC10`).
class AccountantPendingQueueBloc extends Bloc<AccountantPendingQueueEvent, AccountantPendingQueueState> {
  AccountantPendingQueueBloc(this._repo) : super(AccountantPendingQueueState()) {
    on<AccountantPendingQueueLoaded>(_onLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(AccountantPendingQueueLoaded event, Emitter<AccountantPendingQueueState> emit) async {
    emit(state.copyWith(month: event.month, status: LoadStatus.loading, failedSources: const [], clearFailure: true));
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final m = event.month;
    final bundle = await (
      _repo.getRefundRequests(cancellation: c),
      _repo.getExpenseOrders(cancellation: c),
      _repo.getOperatingExpenseRequests(status: 'approved', cancellation: c),
      _repo.getPayrollByMonth(month: m.month, year: m.year, cancellation: c),
      _repo.getCashbook(fromDateKey: m.fromDateKey, toDateKey: m.toDateKey, cancellation: c),
      _repo.getAccountingPeriod(m.monthKey, cancellation: c),
      _repo.getDebtReport(periodKey: m.periodKey, limit: 50, cancellation: c),
      _repo.getAccountingSummary(m.monthKey, cancellation: c),
    ).wait;
    if (emit.isDone) return;

    final next = _buildNextState(bundle);
    if (next != null) emit(next);
  }

  AccountantPendingQueueState? _buildNextState(_QueueBundle bundle) {
    final allFailures = _extractFailures(bundle);
    if (allFailures.any((f) => f is CancelledFailure)) return null;

    final failed = _collectFailedSources(bundle);
    if (failed.length == 8) {
      return state.copyWith(
        status: LoadStatus.failure,
        failedSources: List.unmodifiable(failed),
        failure: allFailures.whereType<Failure>().firstOrNull,
      );
    }
    return _composeSuccessState(bundle, failed: failed);
  }

  List<Failure?> _extractFailures(_QueueBundle b) => [
    b.$1.failureOrNull,
    b.$2.failureOrNull,
    b.$3.failureOrNull,
    b.$4.failureOrNull,
    b.$5.failureOrNull,
    b.$6.failureOrNull,
    b.$7.failureOrNull,
    b.$8.failureOrNull,
  ];

  AccountantPendingQueueState _composeSuccessState(_QueueBundle b, {required List<String> failed}) {
    final (refundRes, orderRes, opReqRes, payrollRes, cashRes, periodRes, debtRes, summaryRes) = b;
    final txs = [
      ..._mapDisbursementItems(
        refunds: refundRes.valueOrNull ?? const [],
        orders: orderRes.valueOrNull ?? const [],
        opReqs: opReqRes.valueOrNull ?? const [],
      ),
      ..._mapPayrollAndCashbookItems(payroll: payrollRes.valueOrNull, cashbook: cashRes.valueOrNull),
    ];
    final alerts = _buildAlerts(
      debt: debtRes.valueOrNull,
      cashbook: cashRes.valueOrNull,
      summary: summaryRes.valueOrNull,
      period: periodRes.valueOrNull,
      payroll: payrollRes.valueOrNull,
    );
    return state.copyWith(
      status: LoadStatus.success,
      transactions: List.unmodifiable(txs),
      alerts: List.unmodifiable(alerts),
      periodInfo: periodRes.valueOrNull,
      failedSources: List.unmodifiable(failed),
      clearFailure: true,
      lastUpdated: DateTime.now(),
    );
  }

  List<String> _collectFailedSources(_QueueBundle b) => [
    if (!b.$1.isSuccess) 'Hoàn học phí',
    if (!b.$2.isSuccess) 'Đơn mua sắm',
    if (!b.$3.isSuccess) 'Đề xuất chi vận hành',
    if (!b.$4.isSuccess) 'Bảng lương',
    if (!b.$5.isSuccess) 'Sổ quỹ',
    if (!b.$6.isSuccess) 'Kỳ kế toán',
    if (!b.$7.isSuccess) 'Công nợ học phí',
    if (!b.$8.isSuccess) 'Tổng hợp kế toán',
  ];

  List<AccountantTransactionItem> _mapDisbursementItems({
    required List<TuitionRefundEntry> refunds,
    required List<ExpenseOrderItem> orders,
    required List<OperatingExpenseRequestItem> opReqs,
  }) => [
    for (final r in refunds.where((e) => e.canPay))
      AccountantTransactionItem(
        id: 'refund:${r.id}',
        kind: AccountantTxKind.refund,
        title: 'Hoàn học phí đã duyệt',
        counterparty: r.studentName.isEmpty ? 'Hóa đơn #${r.invoiceId}' : '${r.studentName} · ${r.className}',
        amount: r.amount,
        statusCode: r.status,
        code: r.invoiceId,
        period: r.period,
        note: r.reason,
        date: r.reviewedAt ?? r.createdAt,
        refund: r,
      ),
    for (final o in orders.where((e) => e.remainingAmount > 0))
      AccountantTransactionItem(
        id: 'po:${o.id}',
        kind: AccountantTxKind.purchaseOrder,
        title: 'Đơn mua sắm đã giao chờ chi',
        counterparty: o.supplierName,
        amount: o.remainingAmount,
        statusCode: o.status,
        code: o.orderCode,
        date: o.orderDate,
        purchaseOrder: o,
      ),
    for (final req in opReqs.where((e) => e.canDisburse))
      AccountantTransactionItem(
        id: 'op:${req.id}',
        kind: AccountantTxKind.operatingRequest,
        title: 'Chi vận hành đã duyệt chờ giải ngân',
        counterparty: req.payee,
        amount: req.amount,
        statusCode: req.status,
        note: req.description,
        date: req.reviewedAt ?? req.createdAt,
        operatingRequest: req,
      ),
  ];

  List<AccountantTransactionItem> _mapPayrollAndCashbookItems({
    required PayrollMonthSummary? payroll,
    required CashbookSnapshot? cashbook,
  }) => [
    for (final p in (payroll?.payrolls ?? const <PayrollRecord>[]).where((e) => e.canMarkPaid))
      AccountantTransactionItem(
        id: 'payroll:${p.id}',
        kind: AccountantTxKind.payroll,
        title: 'Phiếu lương đã xác nhận chờ chi',
        counterparty: '${p.employeeName} (${p.employeeCode})',
        amount: p.netSalary,
        statusCode: p.status,
        code: p.employeeCode,
        period: '${p.month}/${p.year}',
        payroll: p,
      ),
    for (final c in (cashbook?.entries ?? const <CashbookLedgerEntry>[]).where((e) => e.issue.isNotEmpty))
      AccountantTransactionItem(
        id: 'cashbook:${c.source}:${c.id}',
        kind: AccountantTxKind.cashbookEntry,
        title: 'Bút toán sổ quỹ cần rà chứng từ',
        counterparty: c.party,
        amount: c.amount,
        statusCode: 'needs_review',
        code: c.id,
        period: c.period,
        method: c.method,
        documentNumber: c.documentNumber,
        transactionRef: c.reference,
        issueWarning: c.issue,
        date: c.paidAt,
        isInflow: c.isInflow,
        cashbookEntry: c,
      ),
  ];

  List<FinancialAlertItem> _buildAlerts({
    required DebtReportData? debt,
    required CashbookSnapshot? cashbook,
    required AccountingSummaryReport? summary,
    required AccountingPeriodInfo? period,
    required PayrollMonthSummary? payroll,
  }) {
    final alerts = <FinancialAlertItem>[];
    if (debt != null && debt.overdueDebt > 0) {
      final overdueCount = debt.items.where((i) => i.overdue).length;
      alerts.add(
        FinancialAlertItem(
          id: 'overdue-debt',
          severity: FinancialAlertSeverity.high,
          category: 'Công nợ học phí',
          title: 'Có khoản học phí quá hạn thanh toán',
          detail:
              'Tổng nợ quá hạn ${Formatters.money(debt.overdueDebt)}'
              '${overdueCount > 0 ? ' ($overdueCount hóa đơn trong trang hiện tại)' : ''}. Cần rà soát và gửi nhắc đóng.',
          target: FinancialAlertTarget.tuition,
          metricText: Formatters.money(debt.overdueDebt),
        ),
      );
    }
    final issueRows = (cashbook?.entries ?? const <CashbookLedgerEntry>[]).where((e) => e.issue.isNotEmpty).toList();
    if (issueRows.isNotEmpty) {
      alerts.add(
        FinancialAlertItem(
          id: 'cashbook-issues',
          severity: FinancialAlertSeverity.high,
          category: 'Chứng từ sổ quỹ',
          title: '${issueRows.length} bút toán thiếu chứng từ hoặc mã giao dịch',
          detail: 'Một số giao dịch chưa đủ chứng từ/mã đối soát (${issueRows.first.issue}). Cần bổ sung đối chiếu.',
          target: FinancialAlertTarget.cashbook,
          metricText: '${issueRows.length} bút toán',
        ),
      );
    }
    _appendReconAndPeriodAlerts(alerts, cashbook: cashbook, summary: summary, period: period);
    _appendPayrollAlerts(alerts, payroll: payroll);
    return alerts;
  }

  void _appendReconAndPeriodAlerts(
    List<FinancialAlertItem> alerts, {
    required CashbookSnapshot? cashbook,
    required AccountingSummaryReport? summary,
    required AccountingPeriodInfo? period,
  }) {
    final diffDays = summary?.reconciliationDifference ?? 0;
    final notRecDays = summary?.reconciliationNotRecorded ?? 0;
    final staleDays = (cashbook?.daily ?? const <CashbookDaySummary>[])
        .where((d) => d.reconciliationStatus == 'stale' || d.reconciliationStatus == 'needs_review')
        .length;
    if (diffDays > 0 || staleDays > 0 || notRecDays > 0) {
      alerts.add(
        FinancialAlertItem(
          id: 'cashbook-reconciliation',
          severity: diffDays > 0 || staleDays > 0 ? FinancialAlertSeverity.high : FinancialAlertSeverity.medium,
          category: 'Đối soát quỹ cuối ngày',
          title: diffDays > 0 || staleDays > 0
              ? 'Có ngày chênh lệch hoặc cần đối soát lại'
              : 'Còn ngày chưa ghi nhận đối soát quỹ',
          detail:
              'Ghi nhận $diffDays ngày chênh lệch, $staleDays ngày thay đổi sau đối soát và $notRecDays ngày chưa kiểm quỹ.',
          target: FinancialAlertTarget.cashbook,
          metricText: '${diffDays + staleDays + notRecDays} ngày',
        ),
      );
    }
    if (period?.sourceChanged ?? false) {
      alerts.add(
        const FinancialAlertItem(
          id: 'period-source-changed',
          severity: FinancialAlertSeverity.medium,
          category: 'Kỳ kế toán',
          title: 'Dữ liệu nguồn thay đổi sau thời điểm chốt kỳ',
          detail:
              'Hệ thống phát hiện biến động dữ liệu nguồn của kỳ này. Cần rà soát và phối hợp Ban Giám hiệu kiểm tra.',
          target: FinancialAlertTarget.cashbook,
          metricText: 'Cần rà soát',
        ),
      );
    }
  }

  void _appendPayrollAlerts(List<FinancialAlertItem> alerts, {required PayrollMonthSummary? payroll}) {
    if (payroll == null) return;
    final shortfalls = payroll.payrolls.where((p) => p.deductionShortfall > 0).toList();
    final unconfirmedBhxh = payroll.payrolls.where((p) => p.status == 'draft' && !p.insuranceConfirmed).length;
    if (payroll.salaryReviewCount > 0 || shortfalls.isNotEmpty || unconfirmedBhxh > 0) {
      alerts.add(
        FinancialAlertItem(
          id: 'payroll-review-flags',
          severity: shortfalls.isNotEmpty ? FinancialAlertSeverity.medium : FinancialAlertSeverity.info,
          category: 'Bảng lương tháng',
          title: 'Có phiếu lương cần rà soát trước khi chi trả',
          detail:
              '${payroll.salaryReviewCount} mục cần xem lại mức lương, ${shortfalls.length} phiếu thiếu hụt khấu trừ, '
              '$unconfirmedBhxh phiếu nháp chưa xác nhận BHXH.',
          target: FinancialAlertTarget.expenses,
          metricText: '${payroll.salaryReviewCount + shortfalls.length + unconfirmedBhxh} mục',
        ),
      );
    }
  }
}
