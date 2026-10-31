import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/invoice_adjustment_model.dart';
import '../models/payment_receipt_model.dart';
import '../models/payment_record_model.dart';
import '../models/tuition_invoice_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Học phí chỉ đọc (`tuition`).
abstract interface class TuitionRemoteDataSource {
  /// Gọi `GET /api/finance/tuition/student/:studentId`.
  Future<List<TuitionInvoiceModel>> getStudentTuition(String studentId);

  /// Gọi `GET /api/finance/payment/invoice/:invoiceId`.
  Future<List<PaymentRecordModel>> getInvoicePayments(String invoiceId);

  /// Gọi `GET /api/finance/tuition/:id/adjustments`.
  Future<List<InvoiceAdjustmentModel>> getInvoiceAdjustments(String invoiceId);

  /// Gọi `GET /api/finance/receipt/:paymentId`.
  Future<PaymentReceiptModel> getPaymentReceipt(String paymentId);
}

/// Triển khai [TuitionRemoteDataSource] thông qua [ApiClient].
class TuitionRemoteDataSourceImpl implements TuitionRemoteDataSource {
  const TuitionRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<TuitionInvoiceModel>> getStudentTuition(String studentId) async {
    final response = await _apiClient.get(
      ApiEndpoints.tuitionByStudent(studentId),
    );
    return _extractList(response, altKeys: const ['invoices', 'tuitions'])
        .whereType<Map<String, dynamic>>()
        .map(TuitionInvoiceModel.fromJson)
        .toList();
  }

  @override
  Future<List<PaymentRecordModel>> getInvoicePayments(String invoiceId) async {
    final response = await _apiClient.get(
      ApiEndpoints.paymentsByInvoice(invoiceId),
    );
    return _extractList(response, altKeys: const ['payments'])
        .whereType<Map<String, dynamic>>()
        .map(PaymentRecordModel.fromJson)
        .toList();
  }

  @override
  Future<List<InvoiceAdjustmentModel>> getInvoiceAdjustments(
    String invoiceId,
  ) async {
    final response = await _apiClient.get(
      ApiEndpoints.adjustmentsByInvoice(invoiceId),
    );
    return _extractList(response, altKeys: const ['adjustments'])
        .whereType<Map<String, dynamic>>()
        .map(InvoiceAdjustmentModel.fromJson)
        .toList();
  }

  @override
  Future<PaymentReceiptModel> getPaymentReceipt(String paymentId) async {
    final response = await _apiClient.get(
      ApiEndpoints.receiptByPayment(paymentId),
      useCache: true,
    );
    if (response is Map<String, dynamic>) {
      final inner = response['data'] ?? response['receipt'];
      if (inner is Map<String, dynamic>) {
        return PaymentReceiptModel.fromJson(inner);
      }
      return PaymentReceiptModel.fromJson(response);
    }
    throw const AppException(
      code: AppErrorCode.server,
      userMessage: 'Phản hồi dữ liệu biên lai thanh toán không hợp lệ.',
    );
  }

  List<dynamic> _extractList(dynamic data, {List<String> altKeys = const []}) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic>) {
      if (data['data'] is List<dynamic>) return data['data'] as List<dynamic>;
      if (data['items'] is List<dynamic>) return data['items'] as List<dynamic>;
      for (final key in altKeys) {
        if (data[key] is List<dynamic>) return data[key] as List<dynamic>;
      }
    }
    return const [];
  }
}
