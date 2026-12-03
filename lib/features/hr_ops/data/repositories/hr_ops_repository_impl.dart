import '../../../../core/network/api_client.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import '../datasources/hr_attendance_remote.dart';
import '../datasources/hr_directory_remote.dart';
import '../datasources/hr_payroll_comms_remote.dart';
import '../datasources/hr_staffing_remote.dart';

/// Điều phối kho dữ liệu nghiệp vụ HR qua 4 remote datasource chuyên biệt.
class HrOpsRepositoryImpl implements HrOpsRepository {
  HrOpsRepositoryImpl(ApiClient client)
    : _directory = HrDirectoryRemote(client),
      _staffing = HrStaffingRemote(client),
      _attendance = HrAttendanceRemote(client),
      _payrollComms = HrPayrollCommsRemote(client);

  final HrDirectoryRemote _directory;
  final HrStaffingRemote _staffing;
  final HrAttendanceRemote _attendance;
  final HrPayrollCommsRemote _payrollComms;

  @override
  Future<Result<List<HrDepartment>>> getDepartments() => _directory.getDepartments();

  @override
  Future<Result<List<HrEmployee>>> getEmployees({String? status, String? departmentId, String? search}) =>
      _directory.getEmployees(status: status, departmentId: departmentId, search: search);

  @override
  Future<Result<HrEmployee>> createEmployee(EmployeeDraftInput input) => _directory.createEmployee(input);

  @override
  Future<Result<HrEmployee>> updateEmployee(String employeeId, EmployeeDraftInput input) =>
      _directory.updateEmployee(employeeId, input);

  @override
  Future<Result<HrEmployee>> resignEmployee(String employeeId, {String reason = ''}) =>
      _directory.resignEmployee(employeeId, reason: reason);

  @override
  Future<Result<List<EmployeeHistoryEntry>>> getEmployeeHistory(String employeeId) =>
      _directory.getEmployeeHistory(employeeId);

  @override
  Future<Result<List<InternalAccount>>> getInternalAccounts({String? search, String? role, String? status}) =>
      _directory.getInternalAccounts(search: search, role: role, status: status);

  @override
  Future<Result<StaffAccountSyncResult>> syncStaffAccounts() => _directory.syncStaffAccounts();

  @override
  Future<Result<InternalAccount>> createInternalAccount(InternalAccountCreateInput input) =>
      _directory.createInternalAccount(input);

  @override
  Future<Result<InternalAccount>> updateInternalAccount(String accountId, InternalAccountUpdateInput input) =>
      _directory.updateInternalAccount(accountId, input);

  @override
  Future<Result<InternalAccount>> updateInternalAccountRole(
    String accountId, {
    required String role,
    required String position,
    bool releaseClassroomAssignments = false,
  }) => _directory.updateInternalAccountRole(
    accountId,
    role: role,
    position: position,
    releaseClassroomAssignments: releaseClassroomAssignments,
  );

  @override
  Future<Result<InternalAccount>> deactivateInternalAccount(String accountId) =>
      _directory.deactivateInternalAccount(accountId);

  @override
  Future<Result<StaffingOverview>> getStaffing({required String date}) => _staffing.getStaffing(date: date);

  @override
  Future<Result<List<ClassroomOption>>> getClassrooms() => _staffing.getClassrooms();

  @override
  Future<Result<List<TeacherCandidate>>> getTeacherCandidates() => _staffing.getTeacherCandidates();

  @override
  Future<Result<void>> assignHomeroomTeacher(String classroomId, {String? teacherId}) =>
      _staffing.assignHomeroomTeacher(classroomId, teacherId: teacherId);

  @override
  Future<Result<void>> assignClassroomStaff(
    String classroomId, {
    String? homeroomTeacherId,
    List<String> supportTeacherIds = const [],
    int requiredTeachers = 1,
    List<int> teachingWeekdays = const [1, 2, 3, 4, 5],
  }) => _staffing.assignClassroomStaff(
    classroomId,
    homeroomTeacherId: homeroomTeacherId,
    supportTeacherIds: supportTeacherIds,
    requiredTeachers: requiredTeachers,
    teachingWeekdays: teachingWeekdays,
  );

  @override
  Future<Result<void>> createShift({
    required String employeeId,
    required String name,
    required String startTime,
    required String endTime,
    required List<int> weekdays,
    required String validFrom,
    required String validUntil,
  }) => _staffing.createShift(
    employeeId: employeeId,
    name: name,
    startTime: startTime,
    endTime: endTime,
    weekdays: weekdays,
    validFrom: validFrom,
    validUntil: validUntil,
  );

  @override
  Future<Result<void>> cancelShift(String shiftId) => _staffing.cancelShift(shiftId);

  @override
  Future<Result<void>> createReplacement({
    required String date,
    required String kind,
    required String absentEmployeeId,
    required String replacementEmployeeId,
    String? classroomId,
    String? shiftId,
    String note = '',
  }) => _staffing.createReplacement(
    date: date,
    kind: kind,
    absentEmployeeId: absentEmployeeId,
    replacementEmployeeId: replacementEmployeeId,
    classroomId: classroomId,
    shiftId: shiftId,
    note: note,
  );

  @override
  Future<Result<void>> cancelReplacement(String replacementId) => _staffing.cancelReplacement(replacementId);

  @override
  Future<Result<List<HrStudentItem>>> searchStudents({String? search, String? classroomId}) =>
      _staffing.searchStudents(search: search, classroomId: classroomId);

  @override
  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(String studentId) =>
      _staffing.getStudentTransferHistory(studentId);

  @override
  Future<Result<void>> transferStudent(
    String studentId, {
    required String toClassroomId,
    required String reason,
    String? effectiveDate,
    String? idempotencyKey,
  }) => _staffing.transferStudent(
    studentId,
    toClassroomId: toClassroomId,
    reason: reason,
    effectiveDate: effectiveDate,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<Result<DailyTimekeepingReport>> getDailyTimekeeping(String date) => _attendance.getDailyTimekeeping(date);

  @override
  Future<Result<List<PendingCorrectionItem>>> getPendingCorrections() => _attendance.getPendingCorrections();

  @override
  Future<Result<List<LiveScanEvent>>> getLiveScanEvents({int limit = 15}) =>
      _attendance.getLiveScanEvents(limit: limit);

  @override
  Future<Result<LeaveOverviewReport>> getLeaveOverview({required int year, required String date}) =>
      _attendance.getLeaveOverview(year: year, date: date);

  @override
  Future<Result<List<HrLeaveRequestItem>>> getLeaveRequests({int? year}) => _attendance.getLeaveRequests(year: year);

  @override
  Future<Result<BiometricOverview>> getBiometricOverview() => _attendance.getBiometricOverview();

  @override
  Future<Result<List<BiometricDevice>>> getBiometricDevices() => _attendance.getBiometricDevices();

  @override
  Future<Result<List<UnmappedScanEvent>>> getUnmappedEvents() => _attendance.getUnmappedEvents();

  @override
  Future<Result<List<DevicePersonMapping>>> getDevicePersonMappings(String deviceId) =>
      _attendance.getDevicePersonMappings(deviceId);

  @override
  Future<Result<DevicePersonMapping>> upsertDevicePersonMapping(
    String deviceId, {
    required String externalPersonId,
    required String subjectType,
    required String subjectId,
    String displayName = '',
    String note = '',
  }) => _attendance.upsertDevicePersonMapping(
    deviceId,
    externalPersonId: externalPersonId,
    subjectType: subjectType,
    subjectId: subjectId,
    displayName: displayName,
    note: note,
  );

  @override
  Future<Result<void>> deleteDevicePersonMapping(String deviceId, String mappingId) =>
      _attendance.deleteDevicePersonMapping(deviceId, mappingId);

  @override
  Future<Result<HrPayrollReport>> getPayroll({required int month, required int year}) =>
      _payrollComms.getPayroll(month: month, year: year);

  @override
  Future<Result<HrPayrollGenerateResult>> generateDraftPayroll({required int month, required int year}) =>
      _payrollComms.generateDraftPayroll(month: month, year: year);

  @override
  Future<Result<HrInternalOverview>> getInternalOverview() => _payrollComms.getInternalOverview();

  @override
  Future<Result<String>> sendInternalAnnouncement(InternalAnnouncementInput input) =>
      _payrollComms.sendInternalAnnouncement(input);

  @override
  Future<Result<String>> publishMonthlyTimesheet({required String employeeId, required String period}) =>
      _payrollComms.publishMonthlyTimesheet(employeeId: employeeId, period: period);

  @override
  Future<Result<List<HrAuditCategoryOption>>> getAuditOptions() => _payrollComms.getAuditOptions();

  @override
  Future<Result<HrAuditPage>> getAuditLogs({String? category, int page = 1}) =>
      _payrollComms.getAuditLogs(category: category, page: page);
}
