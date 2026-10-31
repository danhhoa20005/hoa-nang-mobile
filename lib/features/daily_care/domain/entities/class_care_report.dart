import 'package:equatable/equatable.dart';

/// Lưu ý riêng của giáo viên dành cho từng học sinh trong báo cáo chăm sóc lớp.
///
/// Khi phụ huynh truy vấn, máy chủ đã tự động lọc chỉ trả về ghi chú của con đã liên kết.
class StudentPrivateNote extends Equatable {
  const StudentPrivateNote({
    required this.studentId,
    this.studentName = '',
    required this.note,
  });

  /// Định danh học sinh nhận ghi chú riêng.
  final String studentId;

  /// Họ và tên học sinh (nếu có thông tin đi kèm).
  final String studentName;

  /// Nội dung lưu ý riêng cho học sinh trong ngày.
  final String note;

  @override
  List<Object?> get props => [studentId, studentName, note];
}

/// Thực thể Sổ chăm sóc chung của cả lớp (`/api/class-communication/care-reports`).
///
/// Bao gồm nhận xét hoạt động, bữa ăn, giấc ngủ, sức khỏe chung của lớp và
/// danh sách lưu ý riêng cho từng trẻ ([studentNotes]).
class ClassCareReport extends Equatable {
  const ClassCareReport({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.reportDate,
    required this.dateKey,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.studentNotes = const [],
    this.recordedByName = '',
  });

  /// Định danh bản ghi báo cáo chăm sóc lớp.
  final String id;

  /// Định danh lớp học được báo cáo.
  final String classroomId;

  /// Tên lớp học hiển thị cho phụ huynh và giáo viên.
  final String className;

  /// Ngày báo cáo từ máy chủ.
  final String reportDate;

  /// Khóa ngày làm việc chuẩn `YYYY-MM-DD`.
  final String dateKey;

  /// Hoạt động chung của lớp trong ngày.
  final String activities;

  /// Tình hình ăn uống chung của lớp.
  final String meals;

  /// Tình hình giấc ngủ trưa chung của lớp.
  final String sleep;

  /// Tình hình sức khỏe chung của lớp.
  final String health;

  /// Danh sách ghi chú riêng theo từng học sinh trong lớp.
  final List<StudentPrivateNote> studentNotes;

  /// Họ tên giáo viên lập báo cáo chăm sóc lớp.
  final String recordedByName;

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    reportDate,
    dateKey,
    activities,
    meals,
    sleep,
    health,
    studentNotes,
    recordedByName,
  ];
}
