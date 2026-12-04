import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../mappers/accounting_overview_mapper.dart';
import '../mappers/cashbook_audit_mapper.dart';

/// Nguồn dữ liệu từ xa cho Tổng quan tài chính, Kỳ kế toán, Sổ quỹ, Đối soát & Nhật ký lương.
class AccountingCashbookDatasource {
  AccountingCashbookDatasource(this._client);

  final ApiClient _client;

  Future<AccountingPeriodInfo> getAccountingPeriod(String monthKey, {Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.accountingPeriod(monthKey), cancellation: cancellation);
    return AccountingOverviewMapper.periodFromJson(requireDataMap(body));
  }

  Future<FinanceReportSummary> getFinanceReport(String periodKey, {Cancellation? cancellation}) async {
    final body = await _client.get(
      ApiEndpoints.financeReport,
      query: {'period': periodKey},
      cancellation: cancellation,
    );
    return AccountingOverviewMapper.financeReportFromJson(requireDataMap(body));
  }

  /// SECURITY: Luôn dùng `GET /finance/procurement-overview` (KHÔNG gọi `/procurement/*`).
  Future<ProcurementOverview> getProcurementOverview(String periodKey, {Cancellation? cancellation}) async {
    final body = await _client.get(
      ApiEndpoints.financeProcurementOverview,
      query: {'period': periodKey},
      cancellation: cancellation,
    );
    return AccountingOverviewMapper.procurementOverviewFromJson(requireDataMap(body));
  }

  Future<AccountingSummaryReport> getAccountingSummary(String monthKey, {Cancellation? cancellation}) async {
    final body = await _client.get(
      ApiEndpoints.accountingSummary,
      query: {'month': monthKey},
      cancellation: cancellation,
    );
    return AccountingOverviewMapper.accountingSummaryFromJson(requireDataMap(body));
  }

  /// SECURITY: Luôn dùng `GET /finance/classrooms` (KHÔNG gọi `/classrooms` vì trả 403 với kế toán).
  Future<List<FinanceClassroom>> getFinanceClassrooms({Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.financeClassrooms, cancellation: cancellation);
    return requireDataList(body).map(AccountingOverviewMapper.classroomFromJson).toList(growable: false);
  }

  Future<CashbookSnapshot> getCashbook({
    required String fromDateKey,
    required String toDateKey,
    int page = 1,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.financeCashbook,
      query: {'from': fromDateKey, 'to': toDateKey, 'page': page},
      cancellation: cancellation,
    );
    return CashbookAuditMapper.cashbookSnapshotFromJson(requireMap(body));
  }

  Future<String> saveDailyReconciliation(DailyReconciliationInput input) async {
    final body = await _client.put(
      ApiEndpoints.financeCashbookReconciliation,
      body: {
        'workDate': input.workDate,
        'actual': {
          'cashIn': input.actual.cashIn,
          'cashOut': input.actual.cashOut,
          'bankIn': input.actual.bankIn,
          'bankOut': input.actual.bankOut,
          'walletIn': input.actual.walletIn,
          'walletOut': input.actual.walletOut,
        },
        'evidenceReference': input.evidenceReference.trim(),
        'note': input.note.trim(),
        'expectedRevision': input.expectedRevision,
        if (input.expectedRevision > 0) 'changeReason': input.changeReason.trim(),
      },
    );
    return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pAcctReconSavedFallback());
  }

  /// SECURITY: Kế toán CHỈ được gọi `GET /hr/audit` với `category: 'payroll'` (nhóm khác trả 403).
  Future<PayrollAuditPageData> getPayrollAuditLogs({int page = 1, Cancellation? cancellation}) async {
    final body = await _client.get(
      ApiEndpoints.hrAudit,
      query: {'category': 'payroll', 'page': page},
      cancellation: cancellation,
    );
    return CashbookAuditMapper.auditPageFromJson(requireDataMap(body));
  }
}
