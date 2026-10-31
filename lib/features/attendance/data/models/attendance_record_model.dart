import '../../domain/entities/attendance_record.dart';

/// Mô hình dữ liệu JSON cho bản ghi điểm danh từ máy chủ Node.js.
///
/// Hỗ trợ giải mã linh hoạt khi trường `studentId`, `classroomId` hoặc `recordedBy`
/// trả về dưới dạng chuỗi `_id` hoặc đối tượng đã `populate` từ MongoDB.
class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classroomId,
    required this.className,
    required this.attendDate,
    required this.attendanceDateKey,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.note = '',
    this.recordedByName = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classroomId;
  final String className;
  final String attendDate;
  final String attendanceDateKey;
  final String status;
  final String? checkInTime;
  final String? checkOutTime;
  final String note;
  final String recordedByName;

  /// Giải mã đối tượng JSON từ máy chủ thành [AttendanceRecordModel].
  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    final rawStudent = json['studentId'] ?? json['student'];
    final studentMap = rawStudent is Map<String, dynamic>
        ? rawStudent
        : const <String, dynamic>{};

    final rawClassroom = json['classroomId'] ?? json['classroom'];
    final classroomMap = rawClassroom is Map<String, dynamic>
        ? rawClassroom
        : const <String, dynamic>{};

    final rawRecorder = json['recordedBy'];
    final recorderMap = rawRecorder is Map<String, dynamic>
        ? rawRecorder
        : const <String, dynamic>{};

    final attendDateStr = (json['attendDate'] ?? '').toString();
    final rawDateKey = (json['attendanceDateKey'] ?? '').toString();
    final resolvedDateKey = rawDateKey.isNotEmpty
        ? rawDateKey
        : (attendDateStr.length >= 10
              ? attendDateStr.substring(0, 10)
              : attendDateStr);

    return AttendanceRecordModel(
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
      attendDate: attendDateStr,
      attendanceDateKey: resolvedDateKey,
      status: (json['status'] ?? 'present').toString(),
      checkInTime: json['checkInTime']?.toString(),
      checkOutTime: json['checkOutTime']?.toString(),
      note: (json['note'] ?? '').toString(),
      recordedByName: (json['recordedByName'] ?? recorderMap['fullName'] ?? '')
          .toString(),
    );
  }

  /// Chuyển đổi sang thực thể nghiệp vụ [AttendanceRecord] ở tầng `domain`.
  AttendanceRecord toEntity() {
    return AttendanceRecord(
      id: id,
      studentId: studentId,
      studentName: studentName,
      classroomId: classroomId,
      className: className,
      attendDate: attendDate,
      attendanceDateKey: attendanceDateKey,
      status: status,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime,
      note: note,
      recordedByName: recordedByName,
    );
  }
}
