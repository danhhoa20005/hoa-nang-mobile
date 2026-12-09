import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';
import 'accounting_expenses_payroll_ops_mixin.dart';
import 'accounting_ops_base.dart';
import 'accounting_tuition_ops_mixin.dart';

/// Triển khai [AccountingOpsRepository] kết hợp Sổ quỹ/Báo cáo kỳ kế toán với
/// [AccountingTuitionOpsMixin] và [AccountingExpensesPayrollOpsMixin] qua [guardResult].
class AccountingOpsRepositoryImpl extends AccountingOpsBaseRepository
    with AccountingTuitionOpsMixin, AccountingExpensesPayrollOpsMixin
    implements AccountingOpsRepository {
  AccountingOpsRepositoryImpl(super.client, {super.idempotencyKeyGenerator});

  @override
  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String monthKey, {Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getAccountingPeriod(monthKey, cancellation: cancellation));
  }

  @override
  Future<Result<FinanceReportSummary>> getFinanceReport(String periodKey, {Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getFinanceReport(periodKey, cancellation: cancellation));
  }

  @override
  Future<Result<ProcurementOverview>> getProcurementOverview(String periodKey, {Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getProcurementOverview(periodKey, cancellation: cancellation));
  }

  @override
  Future<Result<AccountingSummaryReport>> getAccountingSummary(String monthKey, {Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getAccountingSummary(monthKey, cancellation: cancellation));
  }

  @override
  Future<Result<List<FinanceClassroom>>> getFinanceClassrooms({Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getFinanceClassrooms(cancellation: cancellation));
  }

  @override
  Future<Result<CashbookSnapshot>> getCashbook({
    required String fromDateKey,
    required String toDateKey,
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(
      () => cashbookSource.getCashbook(
        fromDateKey: fromDateKey,
        toDateKey: toDateKey,
        page: page,
        cancellation: cancellation,
      ),
    );
  }

  @override
  Future<Result<String>> saveDailyReconciliation(DailyReconciliationInput input) {
    return guardResult(() => cashbookSource.saveDailyReconciliation(input));
  }

  @override
  Future<Result<PayrollAuditPageData>> getPayrollAuditLogs({int page = 1, Cancellation? cancellation}) {
    return guardResult(() => cashbookSource.getPayrollAuditLogs(page: page, cancellation: cancellation));
  }
}
