import '../../../../core/result/result.dart';
import '../entities/hr_attendance_entities.dart';
import '../entities/hr_directory_entities.dart';
import '../entities/hr_payroll_comms_entities.dart';
import '../entities/hr_staffing_entities.dart';

/// Hợp đồng kho dữ liệu nghiệp vụ Nhân sự, Phân công, Chấm công, Sinh trắc học & Lương.
///
/// SECURITY:
/// - Không bao giờ gọi `DELETE /hr/employees/:id` (backend khóa 409); cho nghỉ việc
///   luôn dùng `PUT /hr/employees/:id` với `{status: 'resigned'}`.
/// - Chuyển lớp học sinh (`POST /students/:id/transfer`) bắt buộc gửi header `Idempotency-Key`.
/// - Tuân thủ phân tách quyền HR (không chỉnh sửa `admin`/`principal`, không gửi
///   `directive` hay `high`/`urgent`, không duyệt nghỉ phép/bổ sung công/lương).
abstract interface class HrOpsRepository {
  // ── 1. Hồ sơ nhân sự & Tài khoản nội bộ ────────────────────────────────────
  Future<Result<List<HrDepartment>>> getDepartments();
  Future<Result<List<HrEmployee>>> getEmployees({String? status, String? departmentId, String? search});
  Future<Result<HrEmployee>> createEmployee(EmployeeDraftInput input);
  Future<Result<HrEmployee>> updateEmployee(String employeeId, EmployeeDraftInput input);
  Future<Result<HrEmployee>> resignEmployee(String employeeId, {String reason = ''});
  Future<Result<List<EmployeeHistoryEntry>>> getEmployeeHistory(String employeeId);

  Future<Result<List<InternalAccount>>> getInternalAccounts({String? search, String? role, String? status});
  Future<Result<StaffAccountSyncResult>> syncStaffAccounts();
  Future<Result<InternalAccount>> createInternalAccount(InternalAccountCreateInput input);
  Future<Result<InternalAccount>> updateInternalAccount(String accountId, InternalAccountUpdateInput input);
  Future<Result<InternalAccount>> updateInternalAccountRole(
    String accountId, {
    required String role,
    required String position,
    bool releaseClassroomAssignments = false,
  });
  Future<Result<InternalAccount>> deactivateInternalAccount(String accountId);

  // ── 2. Phân công nhân sự & Chuyển lớp học sinh ─────────────────────────────
  Future<Result<StaffingOverview>> getStaffing({required String date});
  Future<Result<List<ClassroomOption>>> getClassrooms();
  Future<Result<List<TeacherCandidate>>> getTeacherCandidates();
  Future<Result<void>> assignHomeroomTeacher(String classroomId, {String? teacherId});
  Future<Result<void>> assignClassroomStaff(
    String classroomId, {
    String? homeroomTeacherId,
    List<String> supportTeacherIds = const [],
    int requiredTeachers = 1,
    List<int> teachingWeekdays = const [1, 2, 3, 4, 5],
  });
  Future<Result<void>> createShift({
    required String employeeId,
    required String name,
    required String startTime,
    required String endTime,
    required List<int> weekdays,
    required String validFrom,
    required String validUntil,
  });
  Future<Result<void>> cancelShift(String shiftId);
  Future<Result<void>> createReplacement({
    required String date,
    required String kind,
    required String absentEmployeeId,
    required String replacementEmployeeId,
    String? classroomId,
    String? shiftId,
    String note = '',
  });
  Future<Result<void>> cancelReplacement(String replacementId);
  Future<Result<List<HrStudentItem>>> searchStudents({String? search, String? classroomId});
  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(String studentId);
  Future<Result<void>> transferStudent(
    String studentId, {
    required String toClassroomId,
    required String reason,
    String? effectiveDate,
    String? idempotencyKey,
  });

  // ── 3. Chấm công, Nghỉ phép (chỉ xem) & Sinh trắc học ──────────────────────
  Future<Result<DailyTimekeepingReport>> getDailyTimekeeping(String date);
  Future<Result<List<PendingCorrectionItem>>> getPendingCorrections();
  Future<Result<List<LiveScanEvent>>> getLiveScanEvents({int limit = 15});
  Future<Result<LeaveOverviewReport>> getLeaveOverview({required int year, required String date});
  Future<Result<List<HrLeaveRequestItem>>> getLeaveRequests({int? year});
  Future<Result<BiometricOverview>> getBiometricOverview();
  Future<Result<List<BiometricDevice>>> getBiometricDevices();
  Future<Result<List<UnmappedScanEvent>>> getUnmappedEvents();
  Future<Result<List<DevicePersonMapping>>> getDevicePersonMappings(String deviceId);
  Future<Result<DevicePersonMapping>> upsertDevicePersonMapping(
    String deviceId, {
    required String externalPersonId,
    required String subjectType,
    required String subjectId,
    String displayName = '',
    String note = '',
  });
  Future<Result<void>> deleteDevicePersonMapping(String deviceId, String mappingId);

  // ── 4. Bảng lương nháp, Bảng công, Thông báo nội bộ & Kiểm toán HR ─────────
  Future<Result<HrPayrollReport>> getPayroll({required int month, required int year});
  Future<Result<HrPayrollGenerateResult>> generateDraftPayroll({required int month, required int year});
  Future<Result<HrInternalOverview>> getInternalOverview();
  Future<Result<String>> sendInternalAnnouncement(InternalAnnouncementInput input);
  Future<Result<String>> publishMonthlyTimesheet({required String employeeId, required String period});
  Future<Result<List<HrAuditCategoryOption>>> getAuditOptions();
  Future<Result<HrAuditPage>> getAuditLogs({String? category, int page = 1});
}
