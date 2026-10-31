import '../../domain/entities/payment_record.dart';

/// Mô hình dữ liệu JSON cho một lần đóng tiền học phí (`PaymentRecordModel`).
class PaymentRecordModel {
  const PaymentRecordModel({
    required this.id,
    required this.invoiceId,
    required this.amount,
    this.paymentMethod = '',
    this.paidAt,
    this.collectedByName = '',
    this.note = '',
  });

  final String id;
  final String invoiceId;
  final num amount;
  final String paymentMethod;
  final DateTime? paidAt;
  final String collectedByName;
  final String note;

  /// Giải mã đối tượng JSON từ `/api/finance/payment/invoice/:invoiceId`.
  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    final collectedByObj = json['collectedBy'] is Map<String, dynamic>
        ? json['collectedBy'] as Map<String, dynamic>
        : null;
    final rawAmount = json['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount
        : (num.tryParse(rawAmount?.toString() ?? '') ?? 0);
    final rawDate = json['paidAt'] ?? json['paymentDate'] ?? json['createdAt'];

    return PaymentRecordModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      invoiceId: (json['invoiceId'] ?? json['tuitionId'] ?? '').toString(),
      amount: parsedAmount,
      paymentMethod: (json['paymentMethod'] ?? json['method'] ?? '').toString(),
      paidAt: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
      collectedByName:
          (json['collectedByName'] ??
                  collectedByObj?['fullName'] ??
                  collectedByObj?['username'] ??
                  '')
              .toString(),
      note: (json['note'] ?? '').toString(),
    );
  }

  /// Chuyển đổi sang thực thể miền [PaymentRecord].
  PaymentRecord toEntity() {
    return PaymentRecord(
      id: id,
      invoiceId: invoiceId,
      amount: amount,
      paymentMethod: paymentMethod,
      paidAt: paidAt,
      collectedByName: collectedByName,
      note: note,
    );
  }
}
