import '../entities/invoice_adjustment.dart';
import '../entities/payment_receipt.dart';
import '../entities/payment_record.dart';
import '../entities/tuition_invoice.dart';

/// Hợp đồng kho dữ liệu Học phí chỉ đọc (`tuition`).
///
/// Đối chiếu từ `/api/finance/*` trên nhánh `feature/teacher-student-import`.
abstract interface class TuitionRepository {
  /// Tải danh sách hóa đơn học phí của một học sinh (`GET /api/finance/tuition/student/:studentId`).
  Future<List<TuitionInvoice>> getStudentTuition(String studentId);

  /// Tải lịch sử các lần đóng tiền của một hóa đơn (`GET /api/finance/payment/invoice/:invoiceId`).
  Future<List<PaymentRecord>> getInvoicePayments(String invoiceId);

  /// Tải lịch sử điều chỉnh khoản thu của một hóa đơn (`GET /api/finance/tuition/:id/adjustments`).
  Future<List<InvoiceAdjustment>> getInvoiceAdjustments(String invoiceId);

  /// Tải chi tiết biên lai thanh toán học phí (`GET /api/finance/receipt/:paymentId`).
  Future<PaymentReceipt> getPaymentReceipt(String paymentId);
}
