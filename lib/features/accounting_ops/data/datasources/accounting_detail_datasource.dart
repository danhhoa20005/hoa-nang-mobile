import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../mappers/accounting_detail_mapper.dart';
import '../mappers/tuition_ops_mapper.dart';

/// Nguồn dữ liệu từ xa bổ trợ cho hồ sơ học phí trẻ (`AC03`), lịch sử điều chỉnh hóa đơn (`AC04`)
/// và kho báo cáo định kỳ đã lưu (`AC12`).
class AccountingDetailDatasource {
  AccountingDetailDatasource(this._client);

  final ApiClient _client;

  Future<List<AccountantInvoice>> getStudentTuition(String studentId, {Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.tuitionByStudent(studentId), cancellation: cancellation);
    return requireDataList(body).map(TuitionOpsMapper.invoiceFromJson).toList(growable: false);
  }

  Future<List<InvoiceAdjustmentRecord>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.invoiceAdjustments(invoiceId), cancellation: cancellation);
    return requireDataList(body).map(AccountingDetailMapper.adjustmentFromJson).toList(growable: false);
  }

  Future<List<SavedPeriodicReport>> getSavedReports({
    String? reportType,
    String? period,
    int limit = 20,
    Cancellation? cancellation,
  }) async {
    final body = await _client.get(
      ApiEndpoints.reports,
      query: {'reportType': reportType, 'period': period, 'limit': limit},
      cancellation: cancellation,
    );
    return requireDataList(body).map(AccountingDetailMapper.savedReportFromJson).toList(growable: false);
  }

  Future<SavedPeriodicReport> getSavedReportDetail(String reportId, {Cancellation? cancellation}) async {
    final body = await _client.get(ApiEndpoints.report(reportId), cancellation: cancellation);
    return AccountingDetailMapper.savedReportFromJson(requireDataMap(body));
  }
}
