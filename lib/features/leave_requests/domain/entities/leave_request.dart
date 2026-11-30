import 'package:equatable/equatable.dart';

/// Một đơn xin nghỉ học của học sinh (`/attendance/leave-requests`).
class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.classroomId,
    this.className = '',
    this.requesterName = '',
    this.reviewNote = '',
    this.reviewerName = '',
    this.reviewedAt,
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String? classroomId;
  final String className;
  final String requesterName;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String startDate;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String endDate;
  final String reason;

  /// pending | approved | rejected | cancelled.
  final String status;
  final String reviewNote;
  final String reviewerName;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  bool get hasReview => reviewNote.trim().isNotEmpty || reviewerName.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    classroomId,
    className,
    requesterName,
    startDate,
    endDate,
    reason,
    status,
    reviewNote,
    reviewerName,
    reviewedAt,
    createdAt,
  ];
}

/// Dữ liệu tạo đơn xin nghỉ mới của phụ huynh.
class LeaveRequestDraft extends Equatable {
  const LeaveRequestDraft({
    required this.studentId,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  static const reasonMin = 5;
  static const reasonMax = 500;

  final String studentId;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  static DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  /// Chọn mặc định hôm nay nếu là T2–T6, hoặc Thứ Hai kế tiếp nếu rơi vào cuối tuần.
  static DateTime defaultSchoolDay(DateTime today) {
    final day = dateOnly(today);
    if (day.weekday == DateTime.saturday) return day.add(const Duration(days: 2));
    if (day.weekday == DateTime.sunday) return day.add(const Duration(days: 1));
    return day;
  }

  static bool isValidDateOrder(DateTime start, DateTime end) => !dateOnly(end).isBefore(dateOnly(start));

  /// Backend yêu cầu khoảng nghỉ có ít nhất 1 ngày học Thứ Hai – Thứ Sáu.
  static bool hasSchoolWeekday(DateTime start, DateTime end) {
    final s = dateOnly(start);
    final e = dateOnly(end);
    if (e.isBefore(s)) return false;
    var cursor = s;
    for (var i = 0; i < 7 && !cursor.isAfter(e); i++) {
      if (cursor.weekday >= DateTime.monday && cursor.weekday <= DateTime.friday) return true;
      cursor = cursor.add(const Duration(days: 1));
    }
    return false;
  }

  static bool isValidReason(String value) {
    final length = value.trim().length;
    return length >= reasonMin && length <= reasonMax;
  }

  bool isValidFor(DateTime today) {
    final todayOnly = dateOnly(today);
    final startOnly = dateOnly(startDate);
    return studentId.isNotEmpty &&
        !startOnly.isBefore(todayOnly) &&
        isValidDateOrder(startDate, endDate) &&
        hasSchoolWeekday(startDate, endDate) &&
        isValidReason(reason);
  }

  @override
  List<Object?> get props => [studentId, startDate, endDate, reason];
}
