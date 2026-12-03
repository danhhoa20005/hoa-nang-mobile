import '../../../../core/network/api_response.dart';
import '../../domain/entities/principal_operations_entities.dart';

/// Mapper thuần cho phân hệ Điều hành trường (Lớp & HS, PH & Hồ sơ, An ninh cổng).
abstract final class PrincipalOperationsMapper {
  static PrincipalClassroom classroomFromJson(JsonMap json) {
    final stats = json.obj('statistics') ?? const <String, Object?>{};
    final teachers = json.objList('teachers');
    String homeroomName = '';
    for (final t in teachers) {
      if (t.str('role') == 'homeroom') {
        homeroomName = t.strOr('teacherName');
        break;
      }
    }
    if (homeroomName.isEmpty) {
      final populated = json.obj('homeroomTeacherId');
      homeroomName = populated?.obj('profile')?.strOr('fullName') ?? populated?.strOr('username') ?? '';
    }
    return PrincipalClassroom(
      id: json.id('_id') ?? '',
      name: json.strOr('name'),
      fullName: json.strOr('fullName'),
      ageGroup: json.strOr('ageGroup'),
      schoolYear: json.strOr('schoolYear'),
      campus: json.strOr('campus', 'Cơ sở chính'),
      maxSize: json.intOr('maxSize', 25),
      currentStudents: stats.intOr('currentStudents'),
      status: json.strOr('status', 'active'),
      homeroomTeacherId: json.id('homeroomTeacherId') ?? '',
      homeroomTeacherName: homeroomName,
    );
  }

  static TeacherCandidate teacherCandidateFromJson(JsonMap json) {
    final profile = json.obj('profile');
    final username = json.strOr('username');
    return TeacherCandidate(
      id: json.id('_id') ?? '',
      fullName: profile?.strOr('fullName', username) ?? username,
      username: username,
      employeeCode: json.strOr('employeeCode'),
      campus: json.strOr('campus'),
    );
  }

  static PrincipalStudent studentFromJson(JsonMap json) => PrincipalStudent(
    id: json.id('_id') ?? '',
    studentCode: json.strOr('studentCode'),
    fullName: json.strOr('fullName'),
    classroomId: json.id('classroomId') ?? json.id('currentClassroomId') ?? '',
    className: json.strOr('className', json.strOr('currentClassName')),
    status: json.strOr('status', 'enrolled'),
    gender: json.strOr('gender'),
    birthDate: json.dateTime('birthDate'),
  );

  static StudentLeaveItem studentLeaveFromJson(JsonMap json) => StudentLeaveItem(
    id: json.id('_id') ?? '',
    studentName: json.strOr('studentName'),
    className: json.strOr('className'),
    requesterName: json.strOr('requesterName'),
    startDate: json.strOr('startDate'),
    endDate: json.strOr('endDate'),
    reason: json.strOr('reason'),
    status: json.strOr('status', 'pending'),
    reviewNote: json.strOr('reviewNote'),
  );

  static ParentFeedbackItem parentFeedbackFromJson(JsonMap json) => ParentFeedbackItem(
    id: json.id('_id') ?? '',
    studentName: json.strOr('studentName'),
    className: json.strOr('className'),
    parentName: json.strOr('parentName'),
    category: json.strOr('category', 'general'),
    subject: json.strOr('subject'),
    message: json.strOr('message'),
    status: json.strOr('status', 'pending'),
    response: json.strOr('response'),
    createdAt: json.dateTime('createdAt'),
  );

  static ProfileChangeRequestItem profileChangeFromJson(JsonMap json) {
    final changes = json.obj('changes') ?? const <String, Object?>{};
    return ProfileChangeRequestItem(
      id: json.id('_id') ?? '',
      studentName: json.strOr('studentName'),
      className: json.strOr('className'),
      requesterName: json.strOr('requesterName'),
      changedFields: changes.keys.toList(growable: false),
      status: json.strOr('status', 'pending'),
      reviewNote: json.strOr('reviewNote'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static GuardLiveDashboard guardDashboardFromJson(JsonMap json) {
    final s = json.obj('summary') ?? const <String, Object?>{};
    return GuardLiveDashboard(
      date: json.strOr('date'),
      enrolled: s.intOr('enrolled'),
      arrived: s.intOr('arrived'),
      departed: s.intOr('departed'),
      remaining: s.intOr('remaining'),
      pickupPending: s.intOr('pickupPending'),
      pickupCompleted: s.intOr('pickupCompleted'),
      visitorsInside: s.intOr('visitorsInside'),
      openIncidents: s.intOr('openIncidents'),
    );
  }

  static SecurityIncidentItem securityIncidentFromJson(JsonMap json) => SecurityIncidentItem(
    id: json.id('_id') ?? '',
    incidentDate: json.strOr('incidentDate'),
    category: json.strOr('category', 'other'),
    severity: json.strOr('severity', 'normal'),
    location: json.strOr('location'),
    description: json.strOr('description'),
    status: json.strOr('status', 'open'),
    reportedByName: json.strOr('reportedByName'),
    acknowledgedAt: json.dateTime('acknowledgedAt'),
    acknowledgedByName: json.strOr('acknowledgedByName'),
    resolutionNote: json.strOr('resolutionNote'),
    createdAt: json.dateTime('createdAt'),
  );
}
