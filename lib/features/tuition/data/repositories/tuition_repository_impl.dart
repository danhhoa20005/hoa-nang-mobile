import '../../domain/entities/invoice_adjustment.dart';
import '../../domain/entities/payment_receipt.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/entities/tuition_invoice.dart';
import '../../domain/repositories/tuition_repository.dart';
import '../datasources/tuition_remote_data_source.dart';

/// Triển khai [TuitionRepository] thông qua [TuitionRemoteDataSource].
class TuitionRepositoryImpl implements TuitionRepository {
  const TuitionRepositoryImpl({required this.remoteDataSource});

  final TuitionRemoteDataSource remoteDataSource;

  @override
  Future<List<TuitionInvoice>> getStudentTuition(String studentId) async {
    final models = await remoteDataSource.getStudentTuition(studentId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<PaymentRecord>> getInvoicePayments(String invoiceId) async {
    final models = await remoteDataSource.getInvoicePayments(invoiceId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<InvoiceAdjustment>> getInvoiceAdjustments(
    String invoiceId,
  ) async {
    final models = await remoteDataSource.getInvoiceAdjustments(invoiceId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<PaymentReceipt> getPaymentReceipt(String paymentId) async {
    final model = await remoteDataSource.getPaymentReceipt(paymentId);
    return model.toEntity();
  }
}
