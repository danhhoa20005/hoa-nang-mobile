import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_ops_base.dart';

/// Mixin triển khai nhóm nghiệp vụ Học phí, Công nợ, Biểu phí & Hoàn phí của Kế toán.
mixin AccountingTuitionOpsMixin on AccountingOpsBaseRepository {
  @override
  Future<Result<InvoicePageData>> getInvoices({
    required String periodKey,
    String? classroomId,
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) {
    return guardResult(
      () => tuitionSource.getInvoices(
        periodKey: periodKey,
        classroomId: classroomId,
        status: status,
        search: search,
        page: page,
        limit: limit,
        cancellation: cancellation,
      ),
    );
  }

  @override
  Future<Result<void>> recordPayment(RecordPaymentInput input) {
    return guardResult(() => tuitionSource.recordPayment(input));
  }

  @override
  Future<Result<void>> adjustInvoice(InvoiceAdjustmentInput input) {
    return guardResult(() => tuitionSource.adjustInvoice(input));
  }

  @override
  Future<Result<List<InvoicePaymentRecord>>> getInvoicePayments(String invoiceId, {Cancellation? cancellation}) {
    return guardResult(() => tuitionSource.getInvoicePayments(invoiceId, cancellation: cancellation));
  }

  @override
  Future<Result<InvoiceReceiptDetail>> getPaymentReceipt(String paymentId, {Cancellation? cancellation}) {
    return guardResult(() => tuitionSource.getPaymentReceipt(paymentId, cancellation: cancellation));
  }

  @override
  Future<Result<BulkTuitionPreview>> previewBulkTuition(BulkTuitionInput input) {
    return guardResult(() => tuitionSource.previewBulkTuition(input));
  }

  @override
  Future<Result<String>> createBulkTuition(BulkTuitionInput input) {
    return guardResult(() => tuitionSource.createBulkTuition(input));
  }

  @override
  Future<Result<DebtReportData>> getDebtReport({
    required String periodKey,
    String? classroomId,
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) {
    return guardResult(
      () => tuitionSource.getDebtReport(
        periodKey: periodKey,
        classroomId: classroomId,
        page: page,
        limit: limit,
        cancellation: cancellation,
      ),
    );
  }

  @override
  Future<Result<DebtRemindResult>> sendDebtReminders({
    required String periodKey,
    String? classroomId,
    bool overdueOnly = false,
  }) {
    return guardResult(
      () => tuitionSource.sendDebtReminders(periodKey: periodKey, classroomId: classroomId, overdueOnly: overdueOnly),
    );
  }

  @override
  Future<Result<List<FeeScheduleEntry>>> getFeeSchedules(String periodKey, {Cancellation? cancellation}) {
    return guardResult(() => tuitionSource.getFeeSchedules(periodKey, cancellation: cancellation));
  }

  @override
  Future<Result<FeeScheduleEntry>> saveFeeSchedule(FeeScheduleInput input) {
    return guardResult(() => tuitionSource.saveFeeSchedule(input));
  }

  @override
  Future<Result<void>> deleteFeeSchedule(String scheduleId) {
    return guardResult(() => tuitionSource.deleteFeeSchedule(scheduleId));
  }

  @override
  Future<Result<List<TuitionRefundEntry>>> getRefundRequests({String? invoiceId, Cancellation? cancellation}) {
    return guardResult(() => tuitionSource.getRefundRequests(invoiceId: invoiceId, cancellation: cancellation));
  }

  @override
  Future<Result<void>> createRefundRequest(CreateRefundInput input) {
    return guardResult(() => tuitionSource.createRefundRequest(input));
  }

  @override
  Future<Result<void>> payRefundRequest(PayRefundInput input) {
    return guardResult(() => tuitionSource.payRefundRequest(input));
  }
}
