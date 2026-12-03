import '../../../../core/network/api_response.dart';
import '../../domain/entities/accounting_detail_entities.dart';

/// Mapper DTO → Domain cho lịch sử điều chỉnh hóa đơn (`AC04`) và báo cáo định kỳ đã lưu (`AC12`).
///
/// SECURITY (HN-014): Các trường số tiền bắt buộc dùng `requireMoney`/`optionalMoney`.
abstract final class AccountingDetailMapper {
  static InvoiceAdjustmentRecord adjustmentFromJson(JsonMap json) {
    final before = json.obj('before');
    final after = json.obj('after');
    return InvoiceAdjustmentRecord(
      id: json.str('_id') ?? json.strOr('id'),
      invoiceId: json.id('invoiceId') ?? '',
      type: json.strOr('type', 'discount'),
      amount: json.requireMoney('amount'),
      reason: json.strOr('reason'),
      recordedByName: json.strOr('recordedByName'),
      paidAt: json.dateTime('paidAt'),
      method: json.strOr('method'),
      transactionRef: json.strOr('transactionRef'),
      documentNumber: json.strOr('documentNumber'),
      beforeTotal: before != null && before['totalAmount'] != null ? before.requireMoney('totalAmount') : null,
      afterTotal: after != null && after['totalAmount'] != null ? after.requireMoney('totalAmount') : null,
      beforePaid: before != null && before['paidAmount'] != null ? before.requireMoney('paidAmount') : null,
      afterPaid: after != null && after['paidAmount'] != null ? after.requireMoney('paidAmount') : null,
      beforeStatus: before?.strOr('status') ?? '',
      afterStatus: after?.strOr('status') ?? '',
      createdAt: json.dateTime('createdAt'),
    );
  }

  static SavedPeriodicReport savedReportFromJson(JsonMap json) {
    final rawData = json['data'];
    final dataMap = rawData is Map<String, Object?>
        ? Map<String, Object?>.unmodifiable(rawData)
        : const <String, Object?>{};
    return SavedPeriodicReport(
      id: json.str('_id') ?? json.strOr('id'),
      reportType: json.strOr('reportType', 'finance'),
      period: json.strOr('period', 'monthly'),
      periodValue: json.strOr('periodValue'),
      generatedByName: json.strOr('generatedByName'),
      generatedAt: json.dateTime('generatedAt') ?? json.dateTime('createdAt'),
      status: json.strOr('status', 'draft'),
      note: json.strOr('note'),
      data: dataMap,
    );
  }
}
