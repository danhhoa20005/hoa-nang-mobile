import '../../../../core/network/api_client.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_detail_repository.dart';
import '../datasources/accounting_detail_datasource.dart';

/// Triển khai [AccountingDetailRepository] bọc qua [guardResult] cho drill-down Kế toán (`AC03`, `AC04`, `AC12`).
class AccountingDetailRepositoryImpl implements AccountingDetailRepository {
  AccountingDetailRepositoryImpl(ApiClient client) : _datasource = AccountingDetailDatasource(client);

  final AccountingDetailDatasource _datasource;

  @override
  Future<Result<List<AccountantInvoice>>> getStudentTuition(String studentId, {Cancellation? cancellation}) =>
      guardResult(() => _datasource.getStudentTuition(studentId, cancellation: cancellation));

  @override
  Future<Result<List<InvoiceAdjustmentRecord>>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation}) =>
      guardResult(() => _datasource.getInvoiceAdjustments(invoiceId, cancellation: cancellation));

  @override
  Future<Result<List<SavedPeriodicReport>>> getSavedReports({
    String? reportType,
    String? period,
    int limit = 20,
    Cancellation? cancellation,
  }) => guardResult(
    () => _datasource.getSavedReports(reportType: reportType, period: period, limit: limit, cancellation: cancellation),
  );

  @override
  Future<Result<SavedPeriodicReport>> getSavedReportDetail(String reportId, {Cancellation? cancellation}) =>
      guardResult(() => _datasource.getSavedReportDetail(reportId, cancellation: cancellation));
}
