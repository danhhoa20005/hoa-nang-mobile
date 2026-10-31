import '../../domain/entities/classroom_announcement.dart';

/// Mô hình dữ liệu JSON cho Thông báo lớp học.
///
/// Chuyển đổi dữ liệu từ `/api/class-communication/announcements` sang
/// thực thể miền [ClassroomAnnouncement].
class ClassroomAnnouncementModel {
  const ClassroomAnnouncementModel({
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

  /// Giải mã từ cấu trúc JSON của máy chủ Node.js.
  factory ClassroomAnnouncementModel.fromJson(Map<String, dynamic> json) {
    final rawClassroom = json['classroomId'] ?? json['classroom'];
    var resolvedClassroomId = '';
    var resolvedClassName = (json['className'] ?? '').toString().trim();

    if (rawClassroom is Map<String, dynamic>) {
      resolvedClassroomId = (rawClassroom['_id'] ?? rawClassroom['id'] ?? '')
          .toString();
      if (resolvedClassName.isEmpty) {
        resolvedClassName =
            (rawClassroom['name'] ?? rawClassroom['className'] ?? '')
                .toString();
      }
    } else if (rawClassroom != null) {
      resolvedClassroomId = rawClassroom.toString();
    }

    final createdBy = json['createdBy'] ?? json['author'];
    var resolvedCreator = (json['createdByName'] ?? '').toString().trim();
    if (resolvedCreator.isEmpty && createdBy is Map<String, dynamic>) {
      resolvedCreator = (createdBy['fullName'] ?? createdBy['name'] ?? '')
          .toString();
    } else if (resolvedCreator.isEmpty && createdBy is String) {
      resolvedCreator = createdBy;
    }

    final rawPublishedAt = (json['publishedAt'] ?? json['createdAt'] ?? '')
        .toString()
        .trim();

    return ClassroomAnnouncementModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      classroomId: resolvedClassroomId,
      className: resolvedClassName,
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      createdByName: resolvedCreator,
      publishedAt: rawPublishedAt.isNotEmpty
          ? DateTime.tryParse(rawPublishedAt)
          : null,
    );
  }

  /// Ánh xạ sang thực thể bất biến ở tầng `domain`.
  ClassroomAnnouncement toEntity() {
    return ClassroomAnnouncement(
      id: id,
      classroomId: classroomId,
      className: className,
      title: title,
      content: content,
      createdByName: createdByName,
      publishedAt: publishedAt,
    );
  }
}
