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
    if (targetStudentId.isEmpty) return Future.value(const Result.success([]));
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.tuitionByStudent(targetStudentId), cancellation: cancellation);
      return requireDataList(
        body,
      ).map(TuitionMapper.invoiceFromJson).where((inv) => inv.studentId == targetStudentId).toList(growable: false);
    });
  }

  @override
  Future<Result<List<TuitionPayment>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.paymentsByInvoice(invoiceId), cancellation: cancellation);
      return requireDataList(body).map(TuitionMapper.paymentFromJson).toList(growable: false);
    });
  }

  @override
  Future<Result<List<TuitionAdjustment>>> getInvoiceAdjustments(String invoiceId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.invoiceAdjustments(invoiceId), cancellation: cancellation);
      return requireDataList(body).map(TuitionMapper.adjustmentFromJson).toList(growable: false);
    });
  }

  @override
  Future<Result<TuitionReceipt>> getPaymentReceipt(String paymentId, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.receipt(paymentId), cancellation: cancellation);
      return TuitionMapper.receiptFromJson(requireDataMap(body));
    });
  }
}
