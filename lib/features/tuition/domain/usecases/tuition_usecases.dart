import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/tuition_entities.dart';
import '../repositories/tuition_repository.dart';

class GetStudentInvoices {
  const GetStudentInvoices(this._repository);

  final TuitionRepository _repository;

  Future<Result<List<TuitionInvoice>>> call(String studentId, {Cancellation? cancellation}) =>
      _repository.getStudentInvoices(studentId, cancellation: cancellation);
}

class GetInvoicePayments {
  const GetInvoicePayments(this._repository);

  final TuitionRepository _repository;

  Future<Result<List<TuitionPayment>>> call(String invoiceId, {Cancellation? cancellation}) =>
      _repository.getInvoicePayments(invoiceId, cancellation: cancellation);
}

class GetInvoiceAdjustments {
  const GetInvoiceAdjustments(this._repository);

  final TuitionRepository _repository;

  Future<Result<List<TuitionAdjustment>>> call(String invoiceId, {Cancellation? cancellation}) =>
      _repository.getInvoiceAdjustments(invoiceId, cancellation: cancellation);
}

class GetPaymentReceipt {
  const GetPaymentReceipt(this._repository);

  final TuitionRepository _repository;

  Future<Result<TuitionReceipt>> call(String paymentId, {Cancellation? cancellation}) =>
      _repository.getPaymentReceipt(paymentId, cancellation: cancellation);
}
