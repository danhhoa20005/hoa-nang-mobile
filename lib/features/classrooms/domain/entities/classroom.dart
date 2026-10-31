import 'package:equatable/equatable.dart';

/// Thực thể Lớp học trả về từ `GET /api/classrooms` và `GET /api/classrooms/:id`.
class Classroom extends Equatable {
  const Classroom({
    required this.id,
    required this.name,
    required this.schoolYear,
    required this.ageGroup,
    required this.maxSize,
    required this.currentStudents,
    this.fullName = '',
    this.subject = '',
    this.status = 'active',
    this.homeroomTeacherId,
  });

  /// Mã `_id` của lớp học.
  final String id;

  /// Tên lớp ngắn gọn (ví dụ: `Mầm 1`, `Chồi 2`).
  final String name;

  /// Tên đầy đủ của lớp (nếu có).
  final String fullName;

  /// Năm học dạng `YYYY-YYYY` (ví dụ: `2025-2026`).
  final String schoolYear;

  /// Nhóm tuổi (`3-4`, `4-5`, `5-6`).
  final String ageGroup;

  /// Sĩ số tối đa cho phép của lớp (`maxSize`).
  final int maxSize;

  /// Sĩ số học sinh đang theo học hiện tại (`statistics.currentStudents`).
  final int currentStudents;

  /// Chủ đề/môn học trọng tâm.
  final String subject;

  /// Trạng thái lớp (`active` hoặc `archived`).
  final String status;

  /// Mã giáo viên chủ nhiệm (`homeroomTeacherId`).
  final String? homeroomTeacherId;

  /// Chuỗi hiển thị sĩ số `hiện tại / tối đa`.
  String get headcountLabel => '$currentStudents/$maxSize học sinh';

  @override
  List<Object?> get props => [
    id,
    name,
    fullName,
    schoolYear,
    ageGroup,
    maxSize,
    currentStudents,
    subject,
    status,
    homeroomTeacherId,
  ];
}
