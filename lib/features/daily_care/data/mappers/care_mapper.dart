import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/care_entities.dart';

/// Mapper DTO sổ chăm sóc — đối chiếu response đã kiểm chứng runtime
/// (`/class-communication/care-reports`, `/students/:id/daily-reports`).
abstract final class CareMapper {
  static final RegExp _plainDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static CareContent content(JsonMap json) => CareContent(
    activities: json.strOr('activities'),
    meals: json.strOr('meals'),
    sleep: json.strOr('sleep'),
    health: json.strOr('health'),
  );

  /// Quy đổi chuỗi ngày (`YYYY-MM-DD` hoặc ISO UTC) về ngày nghiệp vụ giờ trường (`yyyy-MM-dd`).
  ///
  /// NOTE: Chuỗi ISO UTC (ví dụ `2026-11-29T18:30:00.000Z` = `01:30` ngày 30/11
  /// giờ VN) được chuyển qua [SchoolTime.dateKey] thay vì cắt 10 ký tự đầu.
  static String parseDateKey(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return '';
    if (_plainDatePattern.hasMatch(trimmed)) {
      final parsed = SchoolTime.parseDateKey(trimmed);
      return parsed == null ? '' : SchoolTime.dateKey(parsed);
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) return SchoolTime.dateKey(parsed);
    final fallback = SchoolTime.parseDateKey(trimmed);
    return fallback == null ? '' : SchoolTime.dateKey(fallback);
  }

  /// Lấy ngày nghiệp vụ `yyyy-MM-dd` từ bản ghi JSON (`dateKey` ưu tiên trước `reportDate`).
  static String dateKeyOf(JsonMap json) {
    final fromKey = parseDateKey(json.str('dateKey'));
    if (fromKey.isNotEmpty) return fromKey;
    return parseDateKey(json.str('reportDate'));
  }

  static ClassCareReport classReport(JsonMap json) => ClassCareReport(
    id: json.id('_id') ?? '',
    classroomId: json.id('classroomId') ?? '',
    className: json.strOr('className'),
    dateKey: dateKeyOf(json),
    content: content(json),
    studentNotes: json
        .objList('studentNotes')
        .map(
          (n) => StudentCareNote(
            studentId: n.id('studentId') ?? '',
            studentName: n.str('studentName') ?? n.obj('studentId')?.str('fullName') ?? '',
            note: n.strOr('note'),
          ),
        )
        .where((n) => n.studentId.isNotEmpty)
        .toList(growable: false),
    recordedByName: json.strOr('recordedByName'),
    sentAt: json.dateTime('sentAt') ?? json.dateTime('updatedAt'),
  );

  static StudentDailyReport dailyReport(JsonMap json) => StudentDailyReport(
    id: json.id('_id') ?? '',
    dateKey: dateKeyOf(json),
    content: content(json),
    recordedByName: json.strOr('recordedByName'),
    sentAt: json.dateTime('sentAt'),
  );

  static JsonMap draftBody(CareReportDraft draft) {
    final c = draft.content.trimmed;
    return {
      'classroomId': draft.classroomId,
      'reportDate': draft.dateKey,
      'activities': c.activities,
      'meals': c.meals,
      'sleep': c.sleep,
      'health': c.health,
      'studentNotes': [
        for (final n in draft.nonEmptyNotes) {'studentId': n.studentId, 'note': n.note},
      ],
    };
  }

  static JsonMap dailyBody(String dateKey, CareContent content) => {
    'reportDate': dateKey,
    'activities': content.activities,
    'meals': content.meals,
    'sleep': content.sleep,
    'health': content.health,
  };
}
