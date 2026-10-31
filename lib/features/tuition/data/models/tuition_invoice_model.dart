import '../../domain/entities/tuition_invoice.dart';

/// Mô hình dữ liệu JSON cho hóa đơn học phí (`TuitionInvoiceModel`).
class TuitionInvoiceModel {
  const TuitionInvoiceModel({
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

  static num _parseNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  /// Giải mã đối tượng JSON từ `/api/finance/tuition/student/:studentId`.
  factory TuitionInvoiceModel.fromJson(Map<String, dynamic> json) {
    final studentObj = json['studentId'] is Map<String, dynamic>
        ? json['studentId'] as Map<String, dynamic>
        : (json['student'] is Map<String, dynamic>
              ? json['student'] as Map<String, dynamic>
              : null);

    return TuitionInvoiceModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId:
          (studentObj?['_id'] ??
                  studentObj?['id'] ??
                  (json['studentId'] is String ? json['studentId'] : '') ??
                  '')
              .toString(),
      studentName: (json['studentName'] ?? studentObj?['fullName'] ?? '')
          .toString(),
      className: (json['className'] ?? studentObj?['className'] ?? '')
          .toString(),
      period: (json['period'] ?? '').toString(),
      tuitionBase: _parseNum(json['tuitionBase']),
      mealFee: _parseNum(json['mealFee']),
      busFee: _parseNum(json['busFee']),
      extraFee: _parseNum(json['extraFee']),
      discount: _parseNum(json['discount']),
      totalAmount: _parseNum(json['totalAmount']),
      paidAmount: _parseNum(json['paidAmount']),
      status: (json['status'] ?? 'unpaid').toString(),
      dueDate: (json['dueDate'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
    );
  }

  /// Chuyển đổi sang thực thể miền [TuitionInvoice].
  TuitionInvoice toEntity() {
    return TuitionInvoice(
      id: id,
      studentId: studentId,
      studentName: studentName,
      className: className,
      period: period,
      tuitionBase: tuitionBase,
      mealFee: mealFee,
      busFee: busFee,
      extraFee: extraFee,
      discount: discount,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      status: status,
      dueDate: dueDate,
      note: note,
    );
  }
}
