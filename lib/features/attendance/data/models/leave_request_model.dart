import '../../domain/entities/student_leave_request.dart';

/// Mô hình dữ liệu JSON cho đơn xin nghỉ học từ `GET/POST /api/attendance/leave-requests`.
///
/// Giải mã an toàn cả trường hợp `studentId`, `classroomId` và `reviewedBy`
/// được máy chủ trả về dưới dạng chuỗi `_id` hoặc đối tượng đã `populate`.
class LeaveRequestModel {
  const LeaveRequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classroomId,
    required this.className,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.reviewNote = '',
    this.reviewerName = '',
    this.createdAt = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classroomId;
  final String className;
  final String startDate;
  final String endDate;
  final String reason;
  final String status;
  final String reviewNote;
  final String reviewerName;
  final String createdAt;

  /// Giải mã đối tượng JSON từ máy chủ thành [LeaveRequestModel].
  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    final rawStudent = json['studentId'] ?? json['student'];
    final studentMap = rawStudent is Map<String, dynamic>
        ? rawStudent
        : const <String, dynamic>{};

    final rawClassroom = json['classroomId'] ?? json['classroom'];
    final classroomMap = rawClassroom is Map<String, dynamic>
        ? rawClassroom
        : const <String, dynamic>{};

    final rawReviewer = json['reviewedBy'];
    final reviewerMap = rawReviewer is Map<String, dynamic>
        ? rawReviewer
        : const <String, dynamic>{};

    return LeaveRequestModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentId: rawStudent is String
          ? rawStudent
          : (studentMap['_id'] ?? studentMap['id'] ?? '').toString(),
      studentName: (json['studentName'] ?? studentMap['fullName'] ?? '')
          .toString(),
      classroomId: rawClassroom is String
          ? rawClassroom
          : (classroomMap['_id'] ?? classroomMap['id'] ?? '').toString(),
      className: (json['className'] ?? classroomMap['className'] ?? '')
          .toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      reviewNote: (json['reviewNote'] ?? '').toString(),
      reviewerName: (json['reviewerName'] ?? reviewerMap['fullName'] ?? '')
          .toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }

  /// Chuyển đổi sang thực thể nghiệp vụ [StudentLeaveRequest] ở tầng `domain`.
  StudentLeaveRequest toEntity() {
    return StudentLeaveRequest(
      id: id,
      studentId: studentId,
      studentName: studentName,
      classroomId: classroomId,
      className: className,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      status: status,
      reviewNote: reviewNote,
      reviewerName: reviewerName,
      createdAt: createdAt,
    );
  }
}
