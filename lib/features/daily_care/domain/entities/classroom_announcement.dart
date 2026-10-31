import 'package:equatable/equatable.dart';

/// Thực thể Thông báo lớp học (`/api/class-communication/announcements`).
///
/// Dùng để giáo viên truyền đạt các dặn dò, kế hoạch học tập hoặc sự kiện của lớp
/// tới phụ huynh có con theo học tại lớp.
class ClassroomAnnouncement extends Equatable {
  const ClassroomAnnouncement({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.title,
    required this.content,
    this.createdByName = '',
    this.publishedAt,
  });

  /// Định danh bản ghi thông báo lớp.
  final String id;

  /// Định danh lớp học nhận thông báo.
  final String classroomId;

  /// Tên lớp học hiển thị.
  final String className;

  /// Tiêu đề thông báo (tối đa 160 ký tự theo hợp đồng backend).
  final String title;

  /// Nội dung chi tiết thông báo (tối đa 2000 ký tự theo hợp đồng backend).
  final String content;

  /// Họ tên giáo viên hoặc cán bộ đăng thông báo.
  final String createdByName;

  /// Thời điểm đăng thông báo.
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    title,
    content,
    createdByName,
    publishedAt,
  ];
}
