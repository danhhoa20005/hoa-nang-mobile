import '../../domain/entities/student_transfer_record.dart';

/// Mô hình dữ liệu ánh xạ lịch sử chuyển lớp (`GET /api/students/:id/transfer-history`).
class TransferHistoryModel {
  const TransferHistoryModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.fromClassName,
    required this.toClassName,
    required this.schoolYear,
    required this.effectiveDate,
    this.reason = '',
    this.transferredByName = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String fromClassName;
  final String toClassName;
  final String schoolYear;
  final String effectiveDate;
  final String reason;
  final String transferredByName;

  factory TransferHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransferHistoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      studentName: (json['studentName'] ?? '').toString(),
      fromClassName: (json['fromClassName'] ?? '').toString(),
      toClassName: (json['toClassName'] ?? '').toString(),
      schoolYear: (json['schoolYear'] ?? '').toString(),
      effectiveDate: (json['effectiveDate'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      transferredByName: (json['transferredByName'] ?? '').toString(),
    );
  }

  StudentTransferRecord toEntity() {
    return StudentTransferRecord(
      id: id,
      studentId: studentId,
      studentName: studentName,
      fromClassName: fromClassName,
      toClassName: toClassName,
      schoolYear: schoolYear,
      effectiveDate: effectiveDate,
      reason: reason,
      transferredByName: transferredByName,
    );
  }
}
