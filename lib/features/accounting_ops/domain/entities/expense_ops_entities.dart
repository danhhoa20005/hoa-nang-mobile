import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Đơn đặt mua đã giao nhưng chưa chi hết (`GET /finance/expense-orders`).
class ExpenseOrderItem extends Equatable {
  const ExpenseOrderItem({
    required this.id,
    required this.orderCode,
    required this.supplierName,
    required this.totalAmount,
    required this.paidAmount,
    this.orderDate,
    this.status = 'unknown',
  });

  final String id;
  final String orderCode;
  final String supplierName;
  final int totalAmount;
  final int paidAmount;
  final DateTime? orderDate;
  final String status;

  int get remainingAmount => math.max(0, totalAmount - paidAmount);

  @override
  List<Object?> get props => [id, orderCode, supplierName, totalAmount, paidAmount, orderDate, status];
}

/// Khoản chi mua sắm đã ghi sổ (`GET /finance/expenses`).
class PurchaseExpenseRecord extends Equatable {
  const PurchaseExpenseRecord({
    required this.id,
    required this.orderId,
    required this.orderCode,
    required this.supplierName,
    required this.amount,
    required this.method,
    required this.documentNumber,
    this.paidAt,
    this.transactionRef = '',
    this.note = '',
    this.recordedByName = '',
  });

  final String id;
  final String orderId;
  final String orderCode;
  final String supplierName;
  final int amount;
  final DateTime? paidAt;
  final String method;
  final String transactionRef;
  final String documentNumber;
  final String note;
  final String recordedByName;

  @override
  List<Object?> get props => [
    id,
    orderId,
    orderCode,
    supplierName,
    amount,
    paidAt,
    method,
    transactionRef,
    documentNumber,
    note,
    recordedByName,
  ];
}

/// Tập kết quả sổ chi mua sắm kèm tổng hợp kỳ.
class PurchaseExpensePageData extends Equatable {
  const PurchaseExpensePageData({required this.items, required this.count, required this.total});

  final List<PurchaseExpenseRecord> items;
  final int count;
  final int total;

  @override
  List<Object?> get props => [items, count, total];
}

/// Đề xuất chi vận hành (`GET /finance/operating-expense-requests`).
class OperatingExpenseRequestItem extends Equatable {
  const OperatingExpenseRequestItem({
    required this.id,
    required this.category,
    required this.payee,
    required this.description,
    required this.amount,
    required this.status,
    required this.requestedByName,
    this.reviewedByName = '',
    this.reviewedAt,
    this.reviewNote = '',
    this.paidByName = '',
    this.paidAt,
    this.createdAt,
  });

  final String id;
  final String category;
  final String payee;
  final String description;
  final int amount;
  final String status;
  final String requestedByName;
  final String reviewedByName;
  final DateTime? reviewedAt;
  final String reviewNote;
  final String paidByName;
  final DateTime? paidAt;
  final DateTime? createdAt;

  /// Chỉ cho phép ghi chi khi đề xuất đã được Ban giám hiệu phê duyệt (`approved`).
  bool get canDisburse => status == 'approved';

  @override
  List<Object?> get props => [
    id,
    category,
    payee,
    description,
    amount,
    status,
    requestedByName,
    reviewedByName,
    reviewedAt,
    reviewNote,
    paidByName,
    paidAt,
    createdAt,
  ];
}

/// Khoản chi vận hành đã giải ngân vào sổ (`GET /finance/operating-expenses`).
class OperatingExpenseRecord extends Equatable {
  const OperatingExpenseRecord({
    required this.id,
    required this.category,
    required this.payee,
    required this.description,
    required this.amount,
    required this.method,
    required this.documentNumber,
    this.approvalReference = '',
    this.paidAt,
    this.transactionRef = '',
    this.note = '',
    this.recordedByName = '',
  });

  final String id;
  final String category;
  final String payee;
  final String description;
  final int amount;
  final DateTime? paidAt;
  final String method;
  final String transactionRef;
  final String documentNumber;
  final String approvalReference;
  final String note;
  final String recordedByName;

  @override
  List<Object?> get props => [
    id,
    category,
    payee,
    description,
    amount,
    paidAt,
    method,
    transactionRef,
    documentNumber,
    approvalReference,
    note,
    recordedByName,
  ];
}

/// Tập kết quả sổ chi vận hành kèm tổng hợp tháng.
class OperatingExpensePageData extends Equatable {
  const OperatingExpensePageData({required this.items, required this.count, required this.total});

  final List<OperatingExpenseRecord> items;
  final int count;
  final int total;

  @override
  List<Object?> get props => [items, count, total];
}
