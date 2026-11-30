import '../../../../core/network/api_response.dart';
import '../../domain/entities/teacher_home_entities.dart';

/// Mapper DTO cho các khối dashboard giáo viên — đối chiếu trực tiếp
/// `reportController`, `pickupController`, `attendanceController`,
/// `nutritionController`, `notificationController`.
abstract final class TeacherHomeMapper {
  /// Top-level `unread` từ `GET /notifications?limit=1`.
  static int unreadCount(Object? body) => requireMap(body).intOr('unread');

  /// `GET /reports/class/:classroomId` → `data`.
  static ClassOverview classOverview(JsonMap data) => ClassOverview(
    className: data.strOr('className'),
    totalStudents: data.intOr('totalStudents'),
    present: data.intOr('present'),
    late: data.intOr('late'),
    absent: data.intOr('absent'),
    absentPermission: data.integer('absentPermission') ?? data.intOr('absent_permission'),
  );

  /// `GET /pickups/class-roster/:classroomId` → `data.summary`.
  static PickupOverview pickupOverview(JsonMap data) {
    final summary = data.obj('summary') ?? data;
    return PickupOverview(
      totalStudents: summary.intOr('totalStudents'),
      presentCount: summary.intOr('presentCount'),
      departedCount: summary.intOr('departedCount'),
      waitingCount: summary.intOr('waitingCount'),
    );
  }

  /// `GET /attendance/leave-requests?status=pending` — lọc đúng lớp đang chọn.
  static List<PendingLeaveItem> pendingLeaves(List<JsonMap> items, {required String classroomId}) {
    return items
        .map(
          (json) => PendingLeaveItem(
            id: json.id('_id') ?? '',
            studentName: json.strOr('studentName'),
            classroomId: json.id('classroomId') ?? '',
            startDate: json.strOr('startDate'),
            endDate: json.strOr('endDate'),
            reason: json.strOr('reason'),
          ),
        )
        .where((item) => item.classroomId == classroomId)
        .toList(growable: false);
  }

  /// `GET /nutrition/classrooms/:id/dietary-alerts` — `count`, `classroomName`,
  /// `blockedAllergens` và `data` đều nằm ở top-level.
  static DietaryAlertsOverview dietaryAlerts(JsonMap body) {
    final alerts = body
        .objList('data')
        .map(
          (json) => StudentDietaryAlert(
            studentId: json.id('studentId') ?? json.id('_id') ?? '',
            studentName: json.strOr('studentName'),
            allergens: _parseAllergens(json['allergies']),
            medicalNote: json.strOr('medicalNote'),
          ),
        )
        .toList(growable: false);
    return DietaryAlertsOverview(
      classroomName: body.strOr('classroomName'),
      count: body.integer('count') ?? alerts.length,
      blockedAllergens: body.strList('blockedAllergens'),
      alerts: alerts,
    );
  }

  /// `GET /reports/dashboard` → `data.operationalAlerts`.
  static List<OperationalAlert> operationalAlerts(JsonMap data) {
    return data
        .objList('operationalAlerts')
        .map(
          (json) => OperationalAlert(
            key: json.strOr('key'),
            title: json.strOr('title'),
            message: json.strOr('message'),
            severity: json.strOr('severity', 'info'),
            type: json.strOr('type'),
            link: json.strOr('link'),
          ),
        )
        .where((a) => a.title.isNotEmpty || a.message.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _parseAllergens(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return raw
        .map(
          (e) => switch (e) {
            final String s => s.trim(),
            final Map<String, Object?> m => [
              m.str('allergen'),
              m.str('note'),
            ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' — '),
            _ => '',
          },
        )
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
}
