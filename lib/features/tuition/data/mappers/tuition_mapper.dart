import '../../../../core/network/api_response.dart';
import '../../domain/entities/tuition_entities.dart';

/// Mapper các endpoint `/finance/*` (đã đối chiếu model và response backend local).
abstract final class TuitionMapper {
  static AdditionalFeeItem additionalItemFromJson(JsonMap json) =>
      AdditionalFeeItem(name: json.strOr('name').trim(), amount: json.intOr('amount'));

  static TuitionInvoice invoiceFromJson(JsonMap json) => TuitionInvoice(
    id: json.id('_id') ?? '',
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName').trim(),
    className: json.strOr('className').trim(),
    period: json.strOr('period').trim(),
    tuitionBase: json.intOr('tuitionBase'),
    mealFee: json.intOr('mealFee'),
    busFee: json.intOr('busFee'),
    extraFee: json.intOr('extraFee'),
    additionalItems: json.objList('additionalItems').map(additionalItemFromJson).toList(growable: false),
    discount: json.intOr('discount'),
    totalAmount: json.intOr('totalAmount'),
    paidAmount: json.intOr('paidAmount'),
    status: json.strOr('status', 'unpaid'),
    dueDate: json.dateTime('dueDate'),
    note: json.strOr('note').trim(),
    cancelReason: json.strOr('cancelReason').trim(),
    createdAt: json.dateTime('createdAt'),
  );

  static TuitionPayment paymentFromJson(JsonMap json) => TuitionPayment(
    id: json.id('_id') ?? '',
    invoiceId: json.id('invoiceId') ?? '',
    receiptNumber: json.strOr('receiptNumber').trim(),
    amount: json.intOr('amount'),
    method: json.strOr('method'),
    paidAt: json.dateTime('paidAt') ?? json.dateTime('createdAt'),
    txnRef: json.strOr('txnRef').trim(),
    note: json.strOr('note').trim(),
  );

  static TuitionAdjustment adjustmentFromJson(JsonMap json) => TuitionAdjustment(
    id: json.id('_id') ?? '',
    invoiceId: json.id('invoiceId') ?? '',
    type: json.strOr('type'),
    amount: json.intOr('amount'),
    reason: json.strOr('reason').trim(),
    recordedByName: json.strOr('recordedByName').trim(),
    documentNumber: json.strOr('documentNumber').trim(),
    createdAt: json.dateTime('createdAt') ?? json.dateTime('paidAt'),
  );

  static TuitionReceipt receiptFromJson(JsonMap json) => TuitionReceipt(
    receiptNumber: json.strOr('receiptNumber').trim(),
    paidAt: json.dateTime('paidAt'),
    amount: json.intOr('amount'),
    method: json.strOr('method'),
    txnRef: json.strOr('txnRef').trim(),
    note: json.strOr('note').trim(),
    studentName: json.strOr('studentName').trim(),
    className: json.strOr('className').trim(),
    period: json.strOr('period').trim(),
    invoiceId: json.id('invoiceId') ?? '',
    totalAmount: json.intOr('totalAmount'),
    paidAmount: json.intOr('paidAmount'),
    tuitionBase: json.intOr('tuitionBase'),
    mealFee: json.intOr('mealFee'),
    busFee: json.intOr('busFee'),
    extraFee: json.intOr('extraFee'),
    additionalItems: json.objList('additionalItems').map(additionalItemFromJson).toList(growable: false),
    discount: json.intOr('discount'),
  );
}
