import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/tuition_entities.dart';
import '../../domain/repositories/tuition_repository.dart';
import '../mappers/tuition_mapper.dart';

class TuitionRepositoryImpl implements TuitionRepository {
  const TuitionRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<TuitionInvoice>>> getStudentInvoices(String studentId, {Cancellation? cancellation}) {
    final targetStudentId = studentId.trim();
    if (targetStudentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_STUDENT_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.tuitionByStudent(targetStudentId), cancellation: cancellation);
      final items = requireStrictDataList(body).map(TuitionMapper.invoiceFromJson).toList(growable: false);
      for (final inv in items) {
        if (inv.studentId != targetStudentId) {
          throw const AppException(ForbiddenFailure(code: 'STUDENT_SCOPE_MISMATCH'));
        }
      }
      return items;
    });
  }

  @override
  Future<Result<List<TuitionPayment>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation}) {
    final targetInvoiceId = invoiceId.trim();
    if (targetInvoiceId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_INVOICE_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.paymentsByInvoice(targetInvoiceId), cancellation: cancellation);
      final items = requireStrictDataList(body).map(TuitionMapper.paymentFromJson).toList(growable: false);
      for (final p in items) {
        if (p.invoiceId != targetInvoiceId) {
          throw const AppException(ForbiddenFailure(code: 'INVOICE_SCOPE_MISMATCH'));
        }
      }
      return items;
    });
  }

  @override
  Future<Result<List<TuitionAdjustment>>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation}) {
    final targetInvoiceId = invoiceId.trim();
    if (targetInvoiceId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_INVOICE_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.invoiceAdjustments(targetInvoiceId), cancellation: cancellation);
      final items = requireStrictDataList(body).map(TuitionMapper.adjustmentFromJson).toList(growable: false);
      for (final a in items) {
        if (a.invoiceId.isNotEmpty && a.invoiceId != targetInvoiceId) {
          throw const AppException(ForbiddenFailure(code: 'INVOICE_SCOPE_MISMATCH'));
        }
      }
      return items;
    });
  }

  @override
  Future<Result<TuitionReceipt>> getPaymentReceipt(String paymentId, {Cancellation? cancellation}) {
    final targetPaymentId = paymentId.trim();
    if (targetPaymentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_PAYMENT_ID')));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.receipt(targetPaymentId), cancellation: cancellation);
      return TuitionMapper.receiptFromJson(requireDataMap(body));
    });
  }
}
