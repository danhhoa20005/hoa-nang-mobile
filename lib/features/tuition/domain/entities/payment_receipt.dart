import 'package:equatable/equatable.dart';

/// Thực thể Biên lai thanh toán học phí điện tử (`GET /api/finance/receipt/:paymentId`).
class PaymentReceipt extends Equatable {
  const PaymentReceipt({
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

  /// Mã định danh giao dịch thanh toán.
  final String paymentId;

  /// Số hiệu biên lai thu tiền (ví dụ `BL-2026-000128`).
  final String receiptNumber;

  /// Số tiền đã thu ghi trên biên lai (VNĐ).
  final num amount;

  /// Mã hóa đơn học phí liên kết.
  final String invoiceId;

  /// Họ và tên học sinh nộp học phí.
  final String studentName;

  /// Kỳ học phí (`MM-YYYY`).
  final String period;

  /// Phương thức thanh toán (`cash`, `bank_transfer`...).
  final String paymentMethod;

  /// Thời điểm lập biên lai thu tiền.
  final DateTime? paidAt;

  /// Họ tên kế toán / thu ngân lập biên lai.
  final String collectedByName;

  /// Nội dung ghi chú trên biên lai.
  final String note;

  /// Nhãn tiếng Việt của phương thức thanh toán.
  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'cash':
        return 'Tiền mặt';
      case 'bank_transfer':
      case 'transfer':
        return 'Chuyển khoản ngân hàng';
      default:
        return paymentMethod.isNotEmpty ? paymentMethod : 'Thanh toán';
    }
  }

  @override
  List<Object?> get props => [
    paymentId,
    receiptNumber,
    amount,
    invoiceId,
    studentName,
    period,
    paymentMethod,
    paidAt,
    collectedByName,
    note,
  ];
}
