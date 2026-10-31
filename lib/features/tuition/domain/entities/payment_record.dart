import 'package:equatable/equatable.dart';

/// Thực thể một lần thanh toán học phí (`PaymentRecord`) thuộc về một hóa đơn.
class PaymentRecord extends Equatable {
  const PaymentRecord({
    required this.id,
    required this.invoiceId,
    required this.amount,
    this.paymentMethod = '',
    this.paidAt,
    this.collectedByName = '',
    this.note = '',
  });

  /// Mã định danh giao dịch thanh toán.
  final String id;

  /// Mã định danh hóa đơn học phí liên kết.
  final String invoiceId;

  /// Số tiền đã thanh toán trong lần thu này (VNĐ).
  final num amount;

  /// Phương thức thanh toán (`cash`, `bank_transfer`...).
  final String paymentMethod;

  /// Thời điểm ghi nhận thanh toán.
  final DateTime? paidAt;

  /// Họ tên kế toán/nhân viên thu ngân.
  final String collectedByName;

  /// Ghi chú kèm theo giao dịch.
  final String note;

  /// Nhãn tiếng Việt của phương thức thanh toán.
  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'cash':
        return 'Tiền mặt';
      case 'bank_transfer':
      case 'transfer':
        return 'Chuyển khoản';
      default:
        return paymentMethod.isNotEmpty ? paymentMethod : 'Thanh toán';
    }
  }

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    amount,
    paymentMethod,
    paidAt,
    collectedByName,
    note,
  ];
}
