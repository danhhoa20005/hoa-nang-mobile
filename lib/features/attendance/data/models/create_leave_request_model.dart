/// Mô hình dữ liệu gửi yêu cầu tạo đơn xin nghỉ học (`POST /api/attendance/leave-requests`).
///
/// Tuân thủ hợp đồng dữ liệu của `attendanceController.js` trên nhánh `feature/teacher-student-import`.
class CreateLeaveRequestModel {
  const CreateLeaveRequestModel({
    required this.studentId,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  /// Mã định danh học sinh xin nghỉ.
  final String studentId;

  /// Ngày bắt đầu nghỉ (`YYYY-MM-DD`).
  final String startDate;

  /// Ngày kết thúc nghỉ (`YYYY-MM-DD`).
  final String endDate;

  /// Lý do xin nghỉ học (5–1000 ký tự).
  final String reason;

  /// Chuyển đổi thành JSON body gửi lên máy chủ.
  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'startDate': startDate,
      'endDate': endDate,
      'reason': reason.trim(),
    };
  }
}
