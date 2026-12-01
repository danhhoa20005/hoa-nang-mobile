import 'package:equatable/equatable.dart';

/// Thông báo lớp từ `/class-communication/announcements`.
class Announcement extends Equatable {
  const Announcement({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.title,
    required this.content,
    this.createdByName = '',
    this.publishedAt,
  });

  final String id;
  final String classroomId;
  final String className;
  final String title;
  final String content;
  final String createdByName;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [id, classroomId, className, title, content, createdByName, publishedAt];
}
