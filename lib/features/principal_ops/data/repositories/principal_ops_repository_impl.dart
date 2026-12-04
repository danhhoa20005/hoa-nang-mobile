import '../../../../core/network/api_client.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/entities/principal_report_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_core_remote_source.dart';
import 'principal_modules_remote_source.dart';

/// Triển khai [PrincipalOpsRepository] kết nối hai nguồn dữ liệu từ xa chuyên biệt.
class PrincipalOpsRepositoryImpl implements PrincipalOpsRepository {
  PrincipalOpsRepositoryImpl(ApiClient client)
    : _core = PrincipalCoreRemoteSource(client),
      _modules = PrincipalModulesRemoteSource(client);

  final PrincipalCoreRemoteSource _core;
  final PrincipalModulesRemoteSource _modules;

  @override
  Future<Result<ExecutiveSummary>> getExecutiveSummary({String? month}) => _core.getExecutiveSummary(month: month);
  @override
  Future<Result<PrincipalWorkCounts>> getPrincipalWork() => _core.getPrincipalWork();
  @override
  Future<Result<PrincipalAlerts>> getPrincipalAlerts() => _core.getPrincipalAlerts();
  @override
  Future<Result<EmergencyModeInfo?>> getActiveEmergencyMode() => _core.getActiveEmergencyMode();
  @override
  Future<Result<String>> resolveEmergencyMode({required String id, required String resolutionNote}) =>
      _core.resolveEmergencyMode(id: id, resolutionNote: resolutionNote);
  @override
  Future<Result<String>> sendInternalAnnouncement({
    required String category,
    required String priority,
    required String title,
    required String message,
    required List<String> roles,
    String location = '',
    DateTime? eventAt,
  }) => _core.sendInternalAnnouncement(
    category: category,
    priority: priority,
    title: title,
    message: message,
    roles: roles,
    location: location,
    eventAt: eventAt,
  );
  @override
  Future<Result<List<PayrollApprovalItem>>> getPayrolls({required int month, required int year}) =>
      _core.getPayrolls(month: month, year: year);
  @override
  Future<Result<String>> confirmPayroll(String id) => _core.confirmPayroll(id);
  @override
  Future<Result<String>> reopenPayroll({required String id, required String reason}) =>
      _core.reopenPayroll(id: id, reason: reason);
  @override
  Future<Result<List<OperatingExpenseApprovalItem>>> getOperatingExpenseRequests() =>
      _core.getOperatingExpenseRequests();
  @override
  Future<Result<String>> reviewOperatingExpense({
    required String id,
    required String decision,
    required String reviewNote,
  }) => _core.reviewOperatingExpense(id: id, decision: decision, reviewNote: reviewNote);
  @override
  Future<Result<List<RefundApprovalItem>>> getRefundRequests() => _core.getRefundRequests();
  @override
  Future<Result<String>> reviewRefundRequest({
    required String id,
    required String decision,
    required String reviewNote,
  }) => _core.reviewRefundRequest(id: id, decision: decision, reviewNote: reviewNote);
  @override
  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String month) => _core.getAccountingPeriod(month);
  @override
  Future<Result<String>> closeAccountingPeriod({required String month, required String reason}) =>
      _core.closeAccountingPeriod(month: month, reason: reason);
  @override
  Future<Result<String>> reopenAccountingPeriod({required String month, required String reason}) =>
      _core.reopenAccountingPeriod(month: month, reason: reason);
  @override
  Future<Result<List<StaffLeaveApprovalItem>>> getStaffLeaveRequests({String status = 'pending'}) =>
      _core.getStaffLeaveRequests(status: status);
  @override
  Future<Result<String>> reviewStaffLeave({required String id, required bool approved, String rejectionReason = ''}) =>
      _core.reviewStaffLeave(id: id, approved: approved, rejectionReason: rejectionReason);
  @override
  Future<Result<List<TimekeepingCorrectionItem>>> getPendingTimekeepingCorrections() =>
      _core.getPendingTimekeepingCorrections();
  @override
  Future<Result<String>> approveTimekeepingCorrection({
    required String id,
    required int version,
    String reviewNote = '',
  }) => _core.approveTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote);
  @override
  Future<Result<String>> rejectTimekeepingCorrection({
    required String id,
    required int version,
    required String reviewNote,
  }) => _core.rejectTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote);
  @override
  Future<Result<List<WeeklyMenuApprovalItem>>> getPendingMenus() => _core.getPendingMenus();
  @override
  Future<Result<String>> approveMenu({required String id, String note = ''}) => _core.approveMenu(id: id, note: note);
  @override
  Future<Result<String>> returnMenu({required String id, required String reason}) =>
      _core.returnMenu(id: id, reason: reason);
  @override
  Future<Result<List<KitchenRequestApprovalItem>>> getKitchenRequests({String status = 'pending'}) =>
      _core.getKitchenRequests(status: status);
  @override
  Future<Result<String>> reviewKitchenRequest({
    required String id,
    required String status,
    String approvalNotes = '',
  }) => _core.reviewKitchenRequest(id: id, status: status, approvalNotes: approvalNotes);
  @override
  Future<Result<List<ProcurementRequestApprovalItem>>> getProcurementRequests() => _core.getProcurementRequests();
  @override
  Future<Result<String>> reviewProcurementRequest({
    required String id,
    required String status,
    String rejectionReason = '',
  }) => _core.reviewProcurementRequest(id: id, status: status, rejectionReason: rejectionReason);

  @override
  Future<Result<List<PrincipalClassroom>>> getClassrooms() => _modules.getClassrooms();
  @override
  Future<Result<String>> createClassroom({
    required String name,
    required String ageGroup,
    required int maxSize,
    required String schoolYear,
    String fullName = '',
    String campus = '',
  }) => _modules.createClassroom(
    name: name,
    ageGroup: ageGroup,
    maxSize: maxSize,
    schoolYear: schoolYear,
    fullName: fullName,
    campus: campus,
  );
  @override
  Future<Result<List<TeacherCandidate>>> getTeacherCandidates() => _modules.getTeacherCandidates();
  @override
  Future<Result<String>> assignHomeroomTeacher({required String classroomId, String? teacherId}) =>
      _modules.assignHomeroomTeacher(classroomId: classroomId, teacherId: teacherId);
  @override
  Future<Result<List<PrincipalStudent>>> getStudents({String? classroomId, String? search}) =>
      _modules.getStudents(classroomId: classroomId, search: search);
  @override
  Future<Result<String>> changeStudentStatus({required String studentId, required String status, String reason = ''}) =>
      _modules.changeStudentStatus(studentId: studentId, status: status, reason: reason);
  @override
  Future<Result<String>> transferStudent({
    required String studentId,
    required String toClassroomId,
    required String reason,
    String? idempotencyKey,
  }) => _modules.transferStudent(
    studentId: studentId,
    toClassroomId: toClassroomId,
    reason: reason,
    idempotencyKey: idempotencyKey,
  );
  @override
  Future<Result<List<StudentLeaveItem>>> getStudentLeaveRequests({String? status}) =>
      _modules.getStudentLeaveRequests(status: status);
  @override
  Future<Result<String>> reviewStudentLeave({required String id, required String decision, String reviewNote = ''}) =>
      _modules.reviewStudentLeave(id: id, decision: decision, reviewNote: reviewNote);
  @override
  Future<Result<List<ParentFeedbackItem>>> getParentFeedback({String? status}) =>
      _modules.getParentFeedback(status: status);
  @override
  Future<Result<String>> respondParentFeedback({
    required String id,
    required String response,
    String status = 'responded',
  }) => _modules.respondParentFeedback(id: id, response: response, status: status);
  @override
  Future<Result<List<ProfileChangeRequestItem>>> getProfileChangeRequests({String? status}) =>
      _modules.getProfileChangeRequests(status: status);
  @override
  Future<Result<String>> reviewProfileChangeRequest({
    required String id,
    required String decision,
    String reviewNote = '',
  }) => _modules.reviewProfileChangeRequest(id: id, decision: decision, reviewNote: reviewNote);
  @override
  Future<Result<GuardLiveDashboard>> getGuardDashboard() => _modules.getGuardDashboard();
  @override
  Future<Result<List<SecurityIncidentItem>>> getSecurityIncidents() => _modules.getSecurityIncidents();
  @override
  Future<Result<String>> acknowledgeIncident(String id) => _modules.acknowledgeIncident(id);
  @override
  Future<Result<String>> closeIncident({required String id, required String resolutionNote}) =>
      _modules.closeIncident(id: id, resolutionNote: resolutionNote);
  @override
  Future<Result<AccountingSummaryReport>> getAccountingSummary(String month) => _modules.getAccountingSummary(month);
  @override
  Future<Result<FinancePeriodReport>> getFinanceReport(String period) => _modules.getFinanceReport(period);
  @override
  Future<Result<ClassQualityReport>> getClassQualityReport({required String startDate, required String endDate}) =>
      _modules.getClassQualityReport(startDate: startDate, endDate: endDate);
  @override
  Future<Result<GuardSummaryReport>> getGuardReport({required String startDate, required String endDate}) =>
      _modules.getGuardReport(startDate: startDate, endDate: endDate);
  @override
  Future<Result<List<HrAuditEntry>>> getHrAudit({required String fromDate, required String toDate}) =>
      _modules.getHrAudit(fromDate: fromDate, toDate: toDate);
  @override
  Future<Result<AbsenceReport>> getAbsenceReport({required String startDate, required String endDate}) =>
      _modules.getAbsenceReport(startDate: startDate, endDate: endDate);
  @override
  Future<Result<DailyServingsReport>> getDailyServings(String date) => _modules.getDailyServings(date);
}
