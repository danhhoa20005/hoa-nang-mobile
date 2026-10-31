import 'package:equatable/equatable.dart';

/// Thực thể bản ghi điều chỉnh khoản thu học phí (`InvoiceAdjustment`).
class InvoiceAdjustment extends Equatable {
  const InvoiceAdjustment({
    required this.id,
    required this.invoiceId,
    required this.deltaAmount,
    this.reason = '',
    this.createdByName = '',
    this.createdAt,
  });

  /// Mã định danh bản ghi điều chỉnh.
  final String id;

  /// Mã định danh hóa đơn học phí được điều chỉnh.
  final String invoiceId;

  /// Số tiền chênh lệch điều chỉnh (dương là tăng, âm là giảm).
  final num deltaAmount;

  /// Lý do điều chỉnh khoản thu.
  final String reason;

  /// Người thực hiện điều chỉnh.
  final String createdByName;

  /// Thời điểm thực hiện điều chỉnh.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    deltaAmount,
    reason,
    createdByName,
    createdAt,
  ];
}
