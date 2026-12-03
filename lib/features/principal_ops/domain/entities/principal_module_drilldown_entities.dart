import 'package:equatable/equatable.dart';

export 'principal_report_directive_entities.dart';

/// Báo cáo công nợ học phí toàn trường chỉ đọc (`GET /finance/debts`).
class FinanceDebtsReport extends Equatable {
  const FinanceDebtsReport({
    required this.totalInvoices,
    required this.totalDebt,
    required this.overdueDebt,
    this.items = const [],
  });

  final int totalInvoices;
  final int totalDebt;
  final int overdueDebt;
  final List<FinanceDebtItem> items;

  @override
  List<Object?> get props => [totalInvoices, totalDebt, overdueDebt, items];
}

/// Một khoản công nợ học phí cần theo dõi (chỉ đọc, không lộ lương cá nhân).
class FinanceDebtItem extends Equatable {
  const FinanceDebtItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.period,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.status,
    required this.overdue,
    this.dueDate,
  });

  final String id;
  final String studentName;
  final String className;
  final String period;
  final int totalAmount;
  final int paidAmount;
  final int remainingAmount;
  final String status;
  final bool overdue;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    period,
    totalAmount,
    paidAmount,
    remainingAmount,
    status,
    overdue,
    dueDate,
  ];
}

/// Tiến độ nấu/giao/nhận suất ăn của một lớp (`GET /nutrition/servings/operations`).
class MealServingOperationItem extends Equatable {
  const MealServingOperationItem({
    required this.id,
    required this.classroomId,
    required this.dateKey,
    required this.plannedAtCook,
    required this.cookedCount,
    this.deliveredCount,
    this.receivedCount,
    this.deliveredAt,
    this.receivedAt,
  });

  final String id;
  final String classroomId;
  final String dateKey;
  final int plannedAtCook;
  final int cookedCount;
  final int? deliveredCount;
  final int? receivedCount;
  final DateTime? deliveredAt;
  final DateTime? receivedAt;

  @override
  List<Object?> get props => [
    id,
    classroomId,
    dateKey,
    plannedAtCook,
    cookedCount,
    deliveredCount,
    receivedCount,
    deliveredAt,
    receivedAt,
  ];
}

/// Đối chiếu suất ăn & an toàn bếp trong ngày (`GET /nutrition/servings/reconciliation`).
class KitchenReconciliationReport extends Equatable {
  const KitchenReconciliationReport({
    required this.dateKey,
    required this.plannedTotal,
    required this.cookedTotal,
    required this.deliveredTotal,
    required this.receivedTotal,
    required this.hasVariance,
    required this.isClosed,
    this.rows = const [],
    this.safety = const [],
    this.blockers = const [],
  });

  final String dateKey;
  final int plannedTotal;
  final int cookedTotal;
  final int deliveredTotal;
  final int receivedTotal;
  final bool hasVariance;
  final bool isClosed;
  final List<KitchenReconciliationRow> rows;
  final List<KitchenSafetyStatusItem> safety;
  final List<String> blockers;

  @override
  List<Object?> get props => [
    dateKey,
    plannedTotal,
    cookedTotal,
    deliveredTotal,
    receivedTotal,
    hasVariance,
    isClosed,
    rows,
    safety,
    blockers,
  ];
}

/// Dòng đối chiếu suất ăn một lớp trong ngày (chỉ đọc).
class KitchenReconciliationRow extends Equatable {
  const KitchenReconciliationRow({
    required this.classroomId,
    required this.className,
    required this.planned,
    required this.unmarked,
    this.cooked,
    this.delivered,
    this.received,
  });

  final String classroomId;
  final String className;
  final int planned;
  final int unmarked;
  final int? cooked;
  final int? delivered;
  final int? received;

  bool get hasDiscrepancy =>
      (cooked != null && cooked != planned) ||
      (delivered != null && cooked != null && delivered != cooked) ||
      (received != null && delivered != null && received != delivered);

  @override
  List<Object?> get props => [classroomId, className, planned, unmarked, cooked, delivered, received];
}

/// Trạng thái kiểm thực / lưu mẫu theo từng bữa ăn trong ngày.
class KitchenSafetyStatusItem extends Equatable {
  const KitchenSafetyStatusItem({
    required this.mealType,
    required this.dishes,
    required this.ready,
    required this.allergyConflicts,
  });

  final String mealType;
  final int dishes;
  final bool ready;
  final int allergyConflicts;

  @override
  List<Object?> get props => [mealType, dishes, ready, allergyConflicts];
}

/// Cảnh báo kho thực phẩm (`GET /nutrition/inventory/alerts`).
class InventoryAlertsReport extends Equatable {
  const InventoryAlertsReport({
    this.expiredItems = const [],
    this.expiringItems = const [],
    this.lowStockAlerts = const [],
  });

  final List<InventoryExpiryAlertItem> expiredItems;
  final List<InventoryExpiryAlertItem> expiringItems;
  final List<InventoryLowStockItem> lowStockAlerts;

  int get totalAlerts => expiredItems.length + expiringItems.length + lowStockAlerts.length;

  @override
  List<Object?> get props => [expiredItems, expiringItems, lowStockAlerts];
}

/// Lô thực phẩm hết hạn hoặc cận hạn.
class InventoryExpiryAlertItem extends Equatable {
  const InventoryExpiryAlertItem({
    required this.id,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.lotNumber = '',
    this.expiryDate,
  });

  final String id;
  final String ingredientName;
  final double quantity;
  final String unit;
  final String lotNumber;
  final DateTime? expiryDate;

  @override
  List<Object?> get props => [id, ingredientName, quantity, unit, lotNumber, expiryDate];
}

/// Nguyên liệu sắp cạn tồn kho dưới ngưỡng tối thiểu.
class InventoryLowStockItem extends Equatable {
  const InventoryLowStockItem({
    required this.ingredientId,
    required this.name,
    required this.unit,
    required this.currentStock,
    required this.minStockAlert,
    this.code = '',
  });

  final String ingredientId;
  final String name;
  final String unit;
  final double currentStock;
  final double minStockAlert;
  final String code;

  @override
  List<Object?> get props => [ingredientId, name, unit, currentStock, minStockAlert, code];
}
