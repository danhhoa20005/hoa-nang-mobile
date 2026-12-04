import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../mappers/hr_staffing_mapper.dart';

/// Nguồn dữ liệu API cho phân công lớp, ca trực, dạy thay và chuyển lớp học sinh.
class HrStaffingRemote {
  const HrStaffingRemote(this._client);

  final ApiClient _client;

  Future<Result<StaffingOverview>> getStaffing({required String date}) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.hrStaffing, query: {'date': date});
    return HrStaffingMapper.staffingOverviewFromJson(requireMap(body));
  });

  Future<Result<List<ClassroomOption>>> getClassrooms() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.classrooms);
    return requireDataList(body).map(HrStaffingMapper.classroomOptionFromJson).toList(growable: false);
  });

  Future<Result<List<TeacherCandidate>>> getTeacherCandidates() => guardResult(() async {
    final body = await _client.get(ApiEndpoints.classroomTeacherCandidates);
    return requireDataList(body).map(HrStaffingMapper.teacherCandidateFromJson).toList(growable: false);
  });

  Future<Result<void>> assignHomeroomTeacher(String classroomId, {String? teacherId}) => guardResult(() async {
    await _client.put(ApiEndpoints.classroomHomeroomTeacher(classroomId), body: {'teacherId': teacherId});
  });

  Future<Result<void>> assignClassroomStaff(
    String classroomId, {
    String? homeroomTeacherId,
    List<String> supportTeacherIds = const [],
    int requiredTeachers = 1,
    List<int> teachingWeekdays = const [1, 2, 3, 4, 5],
  }) => guardResult(() async {
    await _client.put(
      ApiEndpoints.hrStaffingClassroom(classroomId),
      body: <String, Object?>{
        'homeroomTeacherId': homeroomTeacherId,
        'supportTeacherIds': supportTeacherIds,
        'requiredTeachers': requiredTeachers,
        'teachingWeekdays': teachingWeekdays,
      },
    );
  });

  Future<Result<void>> createShift({
    required String employeeId,
    required String name,
    required String startTime,
    required String endTime,
    required List<int> weekdays,
    required String validFrom,
    required String validUntil,
  }) => guardResult(() async {
    await _client.post(
      ApiEndpoints.hrStaffingShifts,
      body: <String, Object?>{
        'employeeId': employeeId,
        'name': name.trim(),
        'startTime': startTime,
        'endTime': endTime,
        'weekdays': weekdays,
        'validFrom': validFrom,
        'validUntil': validUntil,
      },
    );
  });

  Future<Result<void>> cancelShift(String shiftId) => guardResult(() async {
    await _client.delete(ApiEndpoints.hrStaffingShift(shiftId));
  });

  Future<Result<void>> createReplacement({
    required String date,
    required String kind,
    required String absentEmployeeId,
    required String replacementEmployeeId,
    String? classroomId,
    String? shiftId,
    String note = '',
  }) => guardResult(() async {
    await _client.post(
      ApiEndpoints.hrStaffingReplacements,
      body: <String, Object?>{
        'date': date,
        'kind': kind,
        'absentEmployeeId': absentEmployeeId,
        'replacementEmployeeId': replacementEmployeeId,
        if (classroomId != null && classroomId.isNotEmpty) 'classroomId': classroomId,
        if (shiftId != null && shiftId.isNotEmpty) 'shiftId': shiftId,
        'note': note.trim(),
      },
    );
  });

  Future<Result<void>> cancelReplacement(String replacementId) => guardResult(() async {
    await _client.delete(ApiEndpoints.hrStaffingReplacement(replacementId));
  });

  Future<Result<List<HrStudentItem>>> searchStudents({String? search, String? classroomId}) => guardResult(() async {
    final body = await _client.get(
      ApiEndpoints.students,
      query: {'search': search, 'classroomId': classroomId, 'limit': 50},
    );
    return requireDataList(body).map(HrStaffingMapper.studentFromJson).toList(growable: false);
  });

  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(String studentId) => guardResult(() async {
    final body = await _client.get(ApiEndpoints.studentTransferHistory(studentId));
    return requireDataList(body).map(HrStaffingMapper.transferRecordFromJson).toList(growable: false);
  });

  Future<Result<void>> transferStudent(
    String studentId, {
    required String toClassroomId,
    required String reason,
    String? effectiveDate,
    String? idempotencyKey,
  }) => guardResult(() async {
    // SECURITY/CONTRACT: POST /students/:id/transfer bắt buộc gửi Idempotency-Key (16-128 ký tự).
    final trimmedKey = idempotencyKey?.trim();
    final key = (trimmedKey != null && trimmedKey.length >= 16) ? trimmedKey : generateIdempotencyKey();
    await _client.post(
      ApiEndpoints.studentTransfer(studentId),
      headers: {'Idempotency-Key': key},
      body: <String, Object?>{
        'toClassroomId': toClassroomId,
        'reason': reason.trim(),
        if (effectiveDate != null && effectiveDate.isNotEmpty) 'effectiveDate': effectiveDate,
      },
    );
  });
}
