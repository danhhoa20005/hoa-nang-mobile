import 'package:equatable/equatable.dart';

/// Thực thể hóa đơn học phí theo kỳ (`MM-YYYY`) của học sinh.
class TuitionInvoice extends Equatable {
  const TuitionInvoice({
    required this.id,
    required this.studentId,
    this.studentName = '',
    this.className = '',
    required this.period,
    this.tuitionBase = 0,
    this.mealFee = 0,
    this.busFee = 0,
    this.extraFee = 0,
    this.discount = 0,
    required this.totalAmount,
    required this.paidAmount,
    this.status = 'unpaid',
    this.dueDate = '',
    this.note = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String period;
  final num tuitionBase;
  final num mealFee;
  final num busFee;
  final num extraFee;
  final num discount;
  final num totalAmount;
  final num paidAmount;
  final String status;
  final String dueDate;
  final String note;

  /// Số tiền còn nợ của hóa đơn: `max(0, totalAmount - paidAmount)`.
  num get remainingAmount =>
      (totalAmount - paidAmount) > 0 ? (totalAmount - paidAmount) : 0;

  /// Nhãn tiếng Việt hiển thị trạng thái thanh toán của hóa đơn.
  String get statusLabel {
    switch (status) {
      case 'paid':
        return 'Đã đóng đủ';
      case 'partial':
        return 'Đóng một phần';
      case 'cancelled':
        return 'Đã hủy';
      case 'unpaid':
        return 'Chưa thanh toán';
      default:
        return status;
    }
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    period,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    discount,
    totalAmount,
    paidAmount,
    status,
    dueDate,
    note,
  ];
}
