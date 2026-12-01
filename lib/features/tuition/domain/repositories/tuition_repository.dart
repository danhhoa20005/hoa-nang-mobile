import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/tuition_entities.dart';

/// Repository học phí cho phụ huynh — CHỈ ĐỌC (backend từ chối 403 mọi POST payment từ parent).
abstract interface class TuitionRepository {
  Future<Result<List<TuitionInvoice>>> getStudentInvoices(String studentId, {Cancellation? cancellation});

  Future<Result<List<TuitionPayment>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation});

  Future<Result<List<TuitionAdjustment>>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation});

  Future<Result<TuitionReceipt>> getPaymentReceipt(String paymentId, {Cancellation? cancellation});
}
