import '../entities/payment_record.dart';
import '../repositories/tuition_repository.dart';

/// Tác vụ nghiệp vụ: Tải lịch sử thanh toán của một hóa đơn (`GET /api/finance/payment/invoice/:invoiceId`).
class GetInvoicePaymentsUseCase {
  const GetInvoicePaymentsUseCase(this._repository);

  final TuitionRepository _repository;

  /// Thực thi tải danh sách các lần đóng tiền theo [invoiceId].
  Future<List<PaymentRecord>> call(String invoiceId) {
    return _repository.getInvoicePayments(invoiceId.trim());
  }
}
