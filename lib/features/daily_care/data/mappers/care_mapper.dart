import '../../../../core/network/api_response.dart';
import '../../domain/entities/care_entities.dart';

/// Mapper DTO sổ chăm sóc — đối chiếu response đã kiểm chứng runtime
/// (`/class-communication/care-reports`, `/students/:id/daily-reports`).
abstract final class CareMapper {
  static CareContent content(JsonMap json) => CareContent(
    activities: json.strOr('activities'),
    meals: json.strOr('meals'),
    sleep: json.strOr('sleep'),
    health: json.strOr('health'),
  );

  /// NOTE: backend lưu `reportDate` là nửa đêm UTC của ngày client gửi
  /// (`YYYY-MM-DD`), nên 10 ký tự đầu chính là ngày nghiệp vụ. Không đổi sang
  /// giờ địa phương (sẽ lệch ngày).
  static String dateKeyOf(JsonMap json) {
    final key = json.str('dateKey');
    if (key != null && key.length >= 10) return key.substring(0, 10);
    final raw = json.str('reportDate');
    if (raw != null && raw.length >= 10) return raw.substring(0, 10);
    return '';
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
