import '../entities/invoice_adjustment.dart';
import '../repositories/tuition_repository.dart';

/// Tác vụ nghiệp vụ: Tải lịch sử điều chỉnh khoản thu của hóa đơn (`GET /api/finance/tuition/:id/adjustments`).
class GetInvoiceAdjustmentsUseCase {
  const GetInvoiceAdjustmentsUseCase(this._repository);

  final TuitionRepository _repository;

  /// Thực thi tải danh sách điều chỉnh khoản thu theo [invoiceId].
  Future<List<InvoiceAdjustment>> call(String invoiceId) {
    return _repository.getInvoiceAdjustments(invoiceId.trim());
  }
}
