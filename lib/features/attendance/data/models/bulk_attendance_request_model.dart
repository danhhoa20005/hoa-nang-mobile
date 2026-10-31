import '../../domain/entities/attendance_draft_item.dart';

/// Mô hình dữ liệu gửi lên `POST /api/attendance/bulk`.
///
/// Chuyển đổi danh sách [AttendanceDraftItem] thành payload JSON đúng chuẩn
/// `{ classroomId, attendDate, records: [{ studentId, status, note }] }`.
class BulkAttendanceRequestModel {
  const BulkAttendanceRequestModel({
    required this.classroomId,
    required this.attendDate,
    required this.items,
  });

  /// Mã định danh lớp học.
  final String classroomId;

  /// Ngày điểm danh (`YYYY-MM-DD`).
  final String attendDate;

  /// Danh sách học sinh và trạng thái điểm danh cần lưu.
  final List<AttendanceDraftItem> items;

  /// Chuyển đổi sang bản đồ JSON để gửi qua thân yêu cầu HTTP.
  Map<String, dynamic> toJson() {
    return {
      'classroomId': classroomId,
      'attendDate': attendDate,
      'records': items.map((item) {
        final trimmedNote = item.note.trim();
        return <String, dynamic>{
          'studentId': item.studentId,
          'status': item.status,
          if (trimmedNote.isNotEmpty) 'note': trimmedNote,
        };
      }).toList(),
    };
  }
}
