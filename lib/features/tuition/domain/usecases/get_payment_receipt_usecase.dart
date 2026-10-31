import '../entities/payment_receipt.dart';
import '../repositories/tuition_repository.dart';

/// UseCase tải chi tiết biên lai thanh toán học phí (`GET /api/finance/receipt/:paymentId`).
class GetPaymentReceiptUseCase {
  const GetPaymentReceiptUseCase(this._repository);

  final TuitionRepository _repository;

  /// Thực thi truy vấn biên lai theo mã giao dịch [paymentId].
  Future<PaymentReceipt> call(String paymentId) {
    return _repository.getPaymentReceipt(paymentId);
  }
}
