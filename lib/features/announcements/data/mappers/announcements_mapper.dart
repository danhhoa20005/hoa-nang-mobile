import '../../../../core/network/api_response.dart';
import '../../domain/entities/announcement.dart';

/// Mapper DTO `/class-communication/announcements`.
abstract final class AnnouncementsMapper {
  static Announcement item(JsonMap json) => Announcement(
    id: json.id('_id') ?? '',
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className'),
    title: json.strOr('title'),
    content: json.strOr('content'),
    createdByName: json.strOr('createdByName'),
    publishedAt: json.dateTime('publishedAt') ?? json.dateTime('createdAt'),
  );
}
