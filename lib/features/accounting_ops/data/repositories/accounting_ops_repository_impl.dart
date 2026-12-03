import '../../../../core/network/api_client.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';
import '../datasources/accounting_cashbook_datasource.dart';
import '../datasources/accounting_expenses_datasource.dart';
import '../datasources/accounting_tuition_datasource.dart';

/// Triển khai [AccountingOpsRepository] gom 3 nguồn dữ liệu Kế toán qua [guardResult].
class AccountingOpsRepositoryImpl implements AccountingOpsRepository {
  AccountingOpsRepositoryImpl(ApiClient client, {String Function()? idempotencyKeyGenerator})
    : _tuition = AccountingTuitionDatasource(client, idempotencyKeyGenerator: idempotencyKeyGenerator),
      _expenses = AccountingExpensesDatasource(client, idempotencyKeyGenerator: idempotencyKeyGenerator),
      _cashbook = AccountingCashbookDatasource(client);

  final AccountingTuitionDatasource _tuition;
  final AccountingExpensesDatasource _expenses;
  final AccountingCashbookDatasource _cashbook;

  @override
  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String monthKey, {Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getAccountingPeriod(monthKey, cancellation: cancellation));

  @override
  Future<Result<FinanceReportSummary>> getFinanceReport(String periodKey, {Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getFinanceReport(periodKey, cancellation: cancellation));

  @override
  Future<Result<ProcurementOverview>> getProcurementOverview(String periodKey, {Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getProcurementOverview(periodKey, cancellation: cancellation));

  @override
  Future<Result<AccountingSummaryReport>> getAccountingSummary(String monthKey, {Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getAccountingSummary(monthKey, cancellation: cancellation));

  @override
  Future<Result<List<FinanceClassroom>>> getFinanceClassrooms({Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getFinanceClassrooms(cancellation: cancellation));

  @override
  Future<Result<List<AccountantInvoice>>> getInvoices({
    required String periodKey,
    String? classroomId,
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) => guardResult(
    () => _tuition.getInvoices(
      periodKey: periodKey,
      classroomId: classroomId,
      status: status,
      search: search,
      page: page,
      limit: limit,
      cancellation: cancellation,
    ),
  );

  @override
  Future<Result<void>> recordPayment(RecordPaymentInput input) => guardResult(() => _tuition.recordPayment(input));

  @override
  Future<Result<void>> adjustInvoice(InvoiceAdjustmentInput input) => guardResult(() => _tuition.adjustInvoice(input));

  @override
  Future<Result<List<InvoicePaymentRecord>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation}) =>
      guardResult(() => _tuition.getInvoicePayments(invoiceId, cancellation: cancellation));

  @override
  Future<Result<InvoiceReceiptDetail>> getPaymentReceipt(String paymentId, {Cancellation? cancellation}) =>
      guardResult(() => _tuition.getPaymentReceipt(paymentId, cancellation: cancellation));

  @override
  Future<Result<BulkTuitionPreview>> previewBulkTuition(BulkTuitionInput input) =>
      guardResult(() => _tuition.previewBulkTuition(input));

  @override
  Future<Result<String>> createBulkTuition(BulkTuitionInput input) =>
      guardResult(() => _tuition.createBulkTuition(input));

  @override
  Future<Result<DebtReportData>> getDebtReport({
    required String periodKey,
    String? classroomId,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) => guardResult(
    () => _tuition.getDebtReport(
      periodKey: periodKey,
      classroomId: classroomId,
      page: page,
      limit: limit,
      cancellation: cancellation,
    ),
  );

  @override
  Future<Result<DebtRemindResult>> sendDebtReminders({
    required String periodKey,
    String? classroomId,
    bool overdueOnly = false,
  }) => guardResult(
    () => _tuition.sendDebtReminders(periodKey: periodKey, classroomId: classroomId, overdueOnly: overdueOnly),
  );

  @override
  Future<Result<List<FeeScheduleEntry>>> getFeeSchedules(String periodKey, {Cancellation? cancellation}) =>
      guardResult(() => _tuition.getFeeSchedules(periodKey, cancellation: cancellation));

  @override
  Future<Result<FeeScheduleEntry>> saveFeeSchedule(FeeScheduleInput input) =>
      guardResult(() => _tuition.saveFeeSchedule(input));

  @override
  Future<Result<void>> deleteFeeSchedule(String scheduleId) =>
      guardResult(() => _tuition.deleteFeeSchedule(scheduleId));

  @override
  Future<Result<List<TuitionRefundEntry>>> getRefundRequests({String? invoiceId, Cancellation? cancellation}) =>
      guardResult(() => _tuition.getRefundRequests(invoiceId: invoiceId, cancellation: cancellation));

  @override
  Future<Result<void>> createRefundRequest(CreateRefundInput input) =>
      guardResult(() => _tuition.createRefundRequest(input));

  @override
  Future<Result<void>> payRefundRequest(PayRefundInput input) => guardResult(() => _tuition.payRefundRequest(input));

  @override
  Future<Result<PayrollMonthSummary>> getPayrollByMonth({
    required int month,
    required int year,
    Cancellation? cancellation,
  }) => guardResult(() => _expenses.getPayrollByMonth(month: month, year: year, cancellation: cancellation));

  @override
  Future<Result<PayrollRecord>> updatePayrollAdjustments(PayrollAdjustmentInput input) =>
      guardResult(() => _expenses.updatePayrollAdjustments(input));

  @override
  Future<Result<PayrollRecord>> markPayrollReviewed(String payrollId) =>
      guardResult(() => _expenses.markPayrollReviewed(payrollId));

  @override
  Future<Result<PayrollRecord>> markPayrollPaid(PayrollPayInput input) =>
      guardResult(() => _expenses.markPayrollPaid(input));

  @override
  Future<Result<List<ExpenseOrderItem>>> getExpenseOrders({Cancellation? cancellation}) =>
      guardResult(() => _expenses.getExpenseOrders(cancellation: cancellation));

  @override
  Future<Result<PurchaseExpensePageData>> getPurchaseExpenses(
    String periodKey, {
    int page = 1,
    Cancellation? cancellation,
  }) => guardResult(() => _expenses.getPurchaseExpenses(periodKey, page: page, cancellation: cancellation));

  @override
  Future<Result<void>> recordPurchaseExpense(RecordPurchaseExpenseInput input) =>
      guardResult(() => _expenses.recordPurchaseExpense(input));

  @override
  Future<Result<List<OperatingExpenseRequestItem>>> getOperatingExpenseRequests({
    String status = 'all',
    int page = 1,
    Cancellation? cancellation,
  }) =>
      guardResult(() => _expenses.getOperatingExpenseRequests(status: status, page: page, cancellation: cancellation));

  @override
  Future<Result<void>> createOperatingExpenseRequest(CreateOperatingRequestInput input) =>
      guardResult(() => _expenses.createOperatingExpenseRequest(input));

  @override
  Future<Result<OperatingExpensePageData>> getOperatingExpenses(
    String monthKey, {
    int page = 1,
    Cancellation? cancellation,
  }) => guardResult(() => _expenses.getOperatingExpenses(monthKey, page: page, cancellation: cancellation));

  @override
  Future<Result<void>> recordOperatingExpense(RecordOperatingExpenseInput input) =>
      guardResult(() => _expenses.recordOperatingExpense(input));

  @override
  Future<Result<CashbookSnapshot>> getCashbook({
    required String fromDateKey,
    required String toDateKey,
    int page = 1,
    Cancellation? cancellation,
  }) => guardResult(
    () => _cashbook.getCashbook(fromDateKey: fromDateKey, toDateKey: toDateKey, page: page, cancellation: cancellation),
  );

  @override
  Future<Result<String>> saveDailyReconciliation(DailyReconciliationInput input) =>
      guardResult(() => _cashbook.saveDailyReconciliation(input));

  @override
  Future<Result<List<PayrollAuditLogEntry>>> getPayrollAuditLogs({int page = 1, Cancellation? cancellation}) =>
      guardResult(() => _cashbook.getPayrollAuditLogs(page: page, cancellation: cancellation));
}
