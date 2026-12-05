import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/announcement.dart';

/// Mapper DTO `/class-communication/announcements` và khóa ngày báo cáo Sổ bé.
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

  /// Trích tập ngày nghiệp vụ `yyyy-MM-dd` từ danh sách báo cáo Sổ bé của lớp.
  static Set<String> careReportDateKeys(List<JsonMap> rows) {
    final keys = <String>{};
    for (final row in rows) {
      final key =
          _normalizeDateKey(row.str('dateKey')) ??
          _normalizeDateKey(row.str('date')) ??
          _normalizeDateKey(row.str('reportDate'));
      if (key != null && key.isNotEmpty) keys.add(key);
    }
    return keys;
  }

  static String? _normalizeDateKey(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = SchoolTime.parseDateKey(trimmed);
    if (parsed != null) return SchoolTime.dateKey(parsed);
    final dt = DateTime.tryParse(trimmed);
    return dt == null ? null : SchoolTime.dateKey(dt);
  }
}
