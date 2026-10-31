import '../../domain/entities/invoice_adjustment.dart';

/// Mô hình dữ liệu JSON cho bản ghi điều chỉnh hóa đơn học phí (`InvoiceAdjustmentModel`).
class InvoiceAdjustmentModel {
  const InvoiceAdjustmentModel({
    required this.id,
    required this.invoiceId,
    required this.deltaAmount,
    this.reason = '',
    this.createdByName = '',
    this.createdAt,
  });

  final String id;
  final String invoiceId;
  final num deltaAmount;
  final String reason;
  final String createdByName;
  final DateTime? createdAt;

  /// Giải mã đối tượng JSON từ `/api/finance/tuition/:id/adjustments`.
  factory InvoiceAdjustmentModel.fromJson(Map<String, dynamic> json) {
    final createdByObj = json['createdBy'] is Map<String, dynamic>
        ? json['createdBy'] as Map<String, dynamic>
        : null;
    final rawDelta = json['deltaAmount'] ?? json['amount'] ?? 0;
    final parsedDelta = rawDelta is num
        ? rawDelta
        : (num.tryParse(rawDelta.toString()) ?? 0);

    return InvoiceAdjustmentModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      invoiceId: (json['invoiceId'] ?? json['tuitionId'] ?? '').toString(),
      deltaAmount: parsedDelta,
      reason: (json['reason'] ?? json['note'] ?? '').toString(),
      createdByName:
          (json['createdByName'] ??
                  createdByObj?['fullName'] ??
                  createdByObj?['username'] ??
                  '')
              .toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  /// Chuyển đổi sang thực thể miền [InvoiceAdjustment].
  InvoiceAdjustment toEntity() {
    return InvoiceAdjustment(
      id: id,
      invoiceId: invoiceId,
      deltaAmount: deltaAmount,
      reason: reason,
      createdByName: createdByName,
      createdAt: createdAt,
    );
  }
}
