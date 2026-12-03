import 'package:equatable/equatable.dart';

import 'cashbook_audit_entities.dart';
import 'expense_payroll_entities.dart';
import 'tuition_ops_entities.dart';

/// Bản ghi điều chỉnh hóa đơn học phí từ máy chủ (`GET /finance/tuition/:id/adjustments`).
class InvoiceAdjustmentRecord extends Equatable {
  const InvoiceAdjustmentRecord({
    required this.id,
    required this.invoiceId,
    required this.type,
    required this.amount,
    required this.reason,
    this.recordedByName = '',
    this.paidAt,
    this.method = '',
    this.transactionRef = '',
    this.documentNumber = '',
    this.beforeTotal,
    this.afterTotal,
    this.beforePaid,
    this.afterPaid,
    this.beforeStatus = '',
    this.afterStatus = '',
    this.createdAt,
  });

  final String id;
  final String invoiceId;
  final String type;
  final int amount;
  final String reason;
  final String recordedByName;
  final DateTime? paidAt;
  final String method;
  final String transactionRef;
  final String documentNumber;
  final int? beforeTotal;
  final int? afterTotal;
  final int? beforePaid;
  final int? afterPaid;
  final String beforeStatus;
  final String afterStatus;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    type,
    amount,
    reason,
    recordedByName,
    paidAt,
    method,
    transactionRef,
    documentNumber,
    beforeTotal,
    afterTotal,
    beforePaid,
    afterPaid,
    beforeStatus,
    afterStatus,
    createdAt,
  ];
}

/// Báo cáo định kỳ đã lưu trong kho báo cáo trường (`GET /reports` & `GET /reports/:id`).
class SavedPeriodicReport extends Equatable {
  const SavedPeriodicReport({
    required this.id,
    required this.reportType,
    required this.period,
    required this.periodValue,
    required this.generatedByName,
    required this.status,
    this.generatedAt,
    this.note = '',
    this.data = const {},
  });

  final String id;
  final String reportType;
  final String period;
  final String periodValue;
  final String generatedByName;
  final DateTime? generatedAt;
  final String status;
  final String note;
  final Map<String, Object?> data;

  @override
  List<Object?> get props => [id, reportType, period, periodValue, generatedByName, generatedAt, status, note, data];
}

/// Loại giao dịch / mục cần xử lý trên `AC05` & `AC06`.
enum AccountantTxKind { refund, purchaseOrder, operatingRequest, payroll, cashbookEntry }

/// Mô hình thống nhất cho một giao dịch chờ giải ngân hoặc bút toán sổ quỹ (`AC05`/`AC06`).
class AccountantTransactionItem extends Equatable {
  const AccountantTransactionItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.counterparty,
    required this.amount,
    required this.statusCode,
    this.code = '',
    this.period = '',
    this.method = '',
    this.documentNumber = '',
    this.transactionRef = '',
    this.issueWarning = '',
    this.note = '',
    this.date,
    this.isInflow = false,
    this.refund,
    this.purchaseOrder,
    this.operatingRequest,
    this.payroll,
    this.cashbookEntry,
  });

  final String id;
  final AccountantTxKind kind;
  final String title;
  final String counterparty;
  final int amount;
  final String statusCode;
  final String code;
  final String period;
  final String method;
  final String documentNumber;
  final String transactionRef;
  final String issueWarning;
  final String note;
  final DateTime? date;
  final bool isInflow;
  final TuitionRefundEntry? refund;
  final ExpenseOrderItem? purchaseOrder;
  final OperatingExpenseRequestItem? operatingRequest;
  final PayrollRecord? payroll;
  final CashbookLedgerEntry? cashbookEntry;

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    counterparty,
    amount,
    statusCode,
    code,
    period,
    method,
    documentNumber,
    transactionRef,
    issueWarning,
    note,
    date,
    isInflow,
    refund,
    purchaseOrder,
    operatingRequest,
    payroll,
    cashbookEntry,
  ];
}

/// Mức độ ưu tiên cảnh báo tài chính trên `AC10` (ngôn từ trung tính, không suy diễn gian lận).
enum FinancialAlertSeverity { high, medium, info }

/// Đích điều hướng của một cảnh báo tài chính.
enum FinancialAlertTarget { tuition, expenses, cashbook }

/// Một cảnh báo tài chính tổng hợp từ dữ liệu thực (`AC10`).
class FinancialAlertItem extends Equatable {
  const FinancialAlertItem({
    required this.id,
    required this.severity,
    required this.category,
    required this.title,
    required this.detail,
    required this.target,
    this.metricText = '',
  });

  final String id;
  final FinancialAlertSeverity severity;
  final String category;
  final String title;
  final String detail;
  final FinancialAlertTarget target;
  final String metricText;

  @override
  List<Object?> get props => [id, severity, category, title, detail, target, metricText];
}
