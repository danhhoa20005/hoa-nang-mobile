import '../../../../core/utils/school_date_utils.dart';
import '../../domain/entities/staff_leave_request.dart';

/// Mô hình dữ liệu Đơn xin nghỉ phép nhân sự (`LeaveRequest` — `zone2_hr`).
class StaffLeaveRequestModel {
  const StaffLeaveRequestModel({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.rejectionReason = '',
  });

  final String id;
  final String leaveType;
  final String startDate;
  final String endDate;
  final num totalDays;
  final String reason;
  final String status;
  final String rejectionReason;

  static String _parseDateKey(dynamic raw) {
    final str = (raw ?? '').toString();
    final dt = DateTime.tryParse(str);
    return dt != null ? SchoolDateUtils.formatWorkDateKey(dt) : str;
  }

  static StaffEmployeeSummary parseEmployee(Map<String, dynamic> json) {
    return StaffEmployeeSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      employeeCode: (json['employeeCode'] ?? '').toString(),
      fullName: (json['fullName'] ?? 'Nhân sự').toString(),
      position: (json['position'] ?? '').toString(),
    );
  }

  factory StaffLeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return StaffLeaveRequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      leaveType: (json['leaveType'] ?? 'annual').toString(),
      startDate: _parseDateKey(json['startDate']),
      endDate: _parseDateKey(json['endDate']),
      totalDays: (json['totalDays'] as num?) ?? 1,
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      rejectionReason: (json['rejectionReason'] ?? '').toString(),
    );
  }

  StaffLeaveRequestItem toEntity() => StaffLeaveRequestItem(
    id: id,
    leaveType: leaveType,
    startDate: startDate,
    endDate: endDate,
    totalDays: totalDays,
    reason: reason,
    status: status,
    rejectionReason: rejectionReason,
  );
}
