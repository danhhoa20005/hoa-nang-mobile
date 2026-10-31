import '../../domain/entities/payment_receipt.dart';

/// Mô hình dữ liệu JSON cho Biên lai thanh toán học phí (`GET /api/finance/receipt/:paymentId`).
class PaymentReceiptModel {
  const PaymentReceiptModel({
    required this.paymentId,
    required this.receiptNumber,
    required this.amount,
    this.invoiceId = '',
    this.studentName = '',
    this.period = '',
    this.paymentMethod = '',
    this.paidAt,
    this.collectedByName = '',
    this.note = '',
  });

  final String paymentId;
  final String receiptNumber;
  final num amount;
  final String invoiceId;
  final String studentName;
  final String period;
  final String paymentMethod;
  final DateTime? paidAt;
  final String collectedByName;
  final String note;

  factory PaymentReceiptModel.fromJson(Map<String, dynamic> json) {
    final paymentObj = json['payment'] is Map<String, dynamic>
        ? json['payment'] as Map<String, dynamic>
        : json;
    final studentObj = json['student'] is Map<String, dynamic>
        ? json['student'] as Map<String, dynamic>
        : (paymentObj['studentId'] is Map<String, dynamic>
              ? paymentObj['studentId'] as Map<String, dynamic>
              : null);
    final invoiceObj = json['invoice'] is Map<String, dynamic>
        ? json['invoice'] as Map<String, dynamic>
        : (paymentObj['invoiceId'] is Map<String, dynamic>
              ? paymentObj['invoiceId'] as Map<String, dynamic>
              : null);
    final collectorObj = paymentObj['collectedBy'] is Map<String, dynamic>
        ? paymentObj['collectedBy'] as Map<String, dynamic>
        : null;

    final id = (paymentObj['_id'] ?? paymentObj['id'] ?? '').toString();
    final rawReceiptNo =
        (json['receiptNumber'] ??
                json['receiptCode'] ??
                paymentObj['receiptNumber'] ??
                '')
            .toString();

    return PaymentReceiptModel(
      paymentId: id,
      receiptNumber: rawReceiptNo.isNotEmpty
          ? rawReceiptNo
          : 'BL-${id.length > 6 ? id.substring(id.length - 6).toUpperCase() : id}',
      amount: (paymentObj['amount'] as num?) ?? 0,
      invoiceId:
          (invoiceObj?['_id'] ??
                  invoiceObj?['id'] ??
                  paymentObj['invoiceId'] ??
                  '')
              .toString(),
      studentName:
          (studentObj?['fullName'] ??
                  studentObj?['name'] ??
                  json['studentName'] ??
                  '')
              .toString(),
      period: (invoiceObj?['period'] ?? json['period'] ?? '').toString(),
      paymentMethod: (paymentObj['paymentMethod'] ?? paymentObj['method'] ?? '')
          .toString(),
      paidAt: DateTime.tryParse(
        (paymentObj['paidAt'] ?? paymentObj['createdAt'] ?? '').toString(),
      ),
      collectedByName:
          (collectorObj?['fullName'] ??
                  collectorObj?['username'] ??
                  paymentObj['collectedByName'] ??
                  '')
              .toString(),
      note: (paymentObj['note'] ?? json['note'] ?? '').toString(),
    );
  }

  PaymentReceipt toEntity() {
    return PaymentReceipt(
      paymentId: paymentId,
      receiptNumber: receiptNumber,
      amount: amount,
      invoiceId: invoiceId,
      studentName: studentName,
      period: period,
      paymentMethod: paymentMethod,
      paidAt: paidAt,
      collectedByName: collectedByName,
      note: note,
    );
  }
}
