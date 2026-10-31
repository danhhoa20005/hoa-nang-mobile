import 'package:equatable/equatable.dart';

/// Thực thể một bản ghi lịch sử chuyển lớp (`GET /api/students/:id/transfer-history`).
class StudentTransferRecord extends Equatable {
  const StudentTransferRecord({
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

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    fromClassName,
    toClassName,
    schoolYear,
    effectiveDate,
    reason,
    transferredByName,
  ];
}
