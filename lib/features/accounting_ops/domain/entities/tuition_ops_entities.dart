import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/formatting/formatters.dart';
import 'tuition_schedule_refund_entities.dart';

export 'tuition_schedule_refund_entities.dart';

/// Hóa đơn học phí trong danh sách nghiệp vụ của Kế toán (`GET /finance/invoices`).
class AccountantInvoice extends Equatable {
  const AccountantInvoice({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classroomId,
    required this.className,
    required this.period,
    required this.tuitionBase,
    required this.mealFee,
    required this.busFee,
    required this.extraFee,
    this.additionalItems = const [],
    required this.discount,
    required this.totalAmount,
    required this.paidAmount,
    int? remainingAmount,
    required this.status,
    this.dueDate,
    this.note = '',
  }) : _serverRemainingAmount = remainingAmount;

  final String id;
  final String studentId;
  final String studentName;
  final String classroomId;
  final String className;
  final String period;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<FeeItemLine> additionalItems;
  final int discount;
  final int totalAmount;
  final int paidAmount;
  final int? _serverRemainingAmount;
  final String status;
  final DateTime? dueDate;
  final String note;

  bool get isCancelled => status == 'cancelled';
  int get remainingAmount {
    if (isCancelled) return 0;
    final server = _serverRemainingAmount;
    if (server != null) return math.max(0, server);
    return math.max(0, totalAmount - paidAmount);
  }

  bool get canCollect => !isCancelled && status != 'paid' && remainingAmount > 0;
  bool get canAdjust => !isCancelled;

  /// Quá hạn khi hóa đơn còn dư nợ và ngày hiện tại (theo giờ trường) sau ngày đến hạn.
  bool isOverdue([DateTime? clock]) {
    if (!canCollect || dueDate == null) return false;
    final todayKey = SchoolTime.todayKey(clock);
    final dueKey = SchoolTime.dateKey(dueDate!);
    return todayKey.compareTo(dueKey) > 0;
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    period,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
    totalAmount,
    paidAmount,
    _serverRemainingAmount,
    status,
    dueDate,
    note,
  ];
}

/// Giao dịch thu tiền gắn với một hóa đơn (`GET /finance/payment/invoice/:id`).
class InvoicePaymentRecord extends Equatable {
  const InvoicePaymentRecord({
    required this.id,
    required this.invoiceId,
    required this.receiptNumber,
    required this.amount,
    required this.method,
    this.paidAt,
    this.txnRef = '',
    this.note = '',
  });

  final String id;
  final String invoiceId;
  final String receiptNumber;
  final int amount;
  final String method;
  final DateTime? paidAt;
  final String txnRef;
  final String note;

  @override
  List<Object?> get props => [id, invoiceId, receiptNumber, amount, method, paidAt, txnRef, note];
}

/// Chi tiết biên lai thu học phí (`GET /finance/receipt/:paymentId`).
class InvoiceReceiptDetail extends Equatable {
  const InvoiceReceiptDetail({
    required this.receiptNumber,
    required this.amount,
    required this.method,
    required this.studentName,
    required this.className,
    required this.period,
    required this.invoiceId,
    required this.totalAmount,
    required this.paidAmount,
    required this.tuitionBase,
    required this.mealFee,
    required this.busFee,
    required this.extraFee,
    required this.discount,
    this.additionalItems = const [],
    this.paidAt,
    this.txnRef = '',
    this.note = '',
  });

  final String receiptNumber;
  final DateTime? paidAt;
  final int amount;
  final String method;
  final String txnRef;
  final String note;
  final String studentName;
  final String className;
  final String period;
  final String invoiceId;
  final int totalAmount;
  final int paidAmount;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<FeeItemLine> additionalItems;
  final int discount;

  @override
  List<Object?> get props => [
    receiptNumber,
    paidAt,
    amount,
    method,
    txnRef,
    note,
    studentName,
    className,
    period,
    invoiceId,
    totalAmount,
    paidAmount,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
  ];
}

/// Một khoản công nợ học phí (`GET /finance/debts`).
class DebtInvoiceItem extends Equatable {
  const DebtInvoiceItem({required this.invoice, required this.remainingAmount, required this.overdue});

  final AccountantInvoice invoice;
  final int remainingAmount;
  final bool overdue;

  @override
  List<Object?> get props => [invoice, remainingAmount, overdue];
}

/// Một trang kết quả danh sách hóa đơn học phí kèm siêu dữ liệu phân trang (`GET /finance/invoices`).
class InvoicePageData extends Equatable {
  const InvoicePageData({required this.items, this.page = 1, this.limit = 50, int? total, this.totalPages = 1})
    : total = total ?? items.length;

  final List<AccountantInvoice> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [items, page, limit, total, totalPages];
}

/// Báo cáo công nợ tổng hợp kèm phân trang (`GET /finance/debts`).
class DebtReportData extends Equatable {
  const DebtReportData({
    required this.items,
    required this.totalInvoices,
    required this.totalDebt,
    required this.overdueDebt,
    this.page = 1,
    this.limit = 50,
    this.totalPages = 1,
  });

  final List<DebtInvoiceItem> items;
  final int totalInvoices;
  final int totalDebt;
  final int overdueDebt;
  final int page;
  final int limit;
  final int totalPages;

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [items, totalInvoices, totalDebt, overdueDebt, page, limit, totalPages];
}

/// Kết quả gửi thông báo nhắc đóng học phí (`POST /finance/debts/remind`).
class DebtRemindResult extends Equatable {
  const DebtRemindResult({
    required this.invoices,
    required this.notifications,
    required this.skippedToday,
    required this.unlinkedInvoices,
    required this.message,
  });

  final int invoices;
  final int notifications;
  final int skippedToday;
  final int unlinkedInvoices;
  final String message;

  @override
  List<Object?> get props => [invoices, notifications, skippedToday, unlinkedInvoices, message];
}
