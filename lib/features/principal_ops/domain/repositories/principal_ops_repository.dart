import '../../../../core/result/result.dart';
import '../entities/principal_approval_entities.dart';
import '../entities/principal_dashboard_entities.dart';
import '../entities/principal_operations_entities.dart';
import '../entities/principal_report_entities.dart';

/// Hợp đồng truy cập dữ liệu cho toàn bộ phân hệ Ban Giám hiệu (Hiệu trưởng & Phó Hiệu trưởng).
abstract interface class PrincipalOpsRepository {
  // ── Tab 1: Executive Dashboard ──────────────────────────────────────────────
  Future<Result<ExecutiveSummary>> getExecutiveSummary({String? month});
  Future<Result<PrincipalWorkCounts>> getPrincipalWork();
  Future<Result<PrincipalAlerts>> getPrincipalAlerts();
  Future<Result<EmergencyModeInfo?>> getActiveEmergencyMode();
  Future<Result<String>> resolveEmergencyMode({required String id, required String resolutionNote});
  Future<Result<String>> sendInternalAnnouncement({
    required String category,
    required String priority,
    required String title,
    required String message,
    required List<String> roles,
    String location = '',
    DateTime? eventAt,
  });

  // ── Tab 2: Approvals Center ─────────────────────────────────────────────────
  Future<Result<List<PayrollApprovalItem>>> getPayrolls({required int month, required int year});
  Future<Result<String>> confirmPayroll(String id);
  Future<Result<String>> reopenPayroll({required String id, required String reason});

  Future<Result<List<OperatingExpenseApprovalItem>>> getOperatingExpenseRequests();
  Future<Result<String>> reviewOperatingExpense({
    required String id,
    required String decision,
    required String reviewNote,
  });

  Future<Result<List<RefundApprovalItem>>> getRefundRequests();
  Future<Result<String>> reviewRefundRequest({
    required String id,
    required String decision,
    required String reviewNote,
  });

  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String month);
  Future<Result<String>> closeAccountingPeriod({required String month, required String reason});
  Future<Result<String>> reopenAccountingPeriod({required String month, required String reason});

  Future<Result<List<StaffLeaveApprovalItem>>> getStaffLeaveRequests({String status = 'pending'});
  Future<Result<String>> reviewStaffLeave({required String id, required bool approved, String rejectionReason = ''});

  Future<Result<List<TimekeepingCorrectionItem>>> getPendingTimekeepingCorrections();
  Future<Result<String>> approveTimekeepingCorrection({
    required String id,
    required int version,
    String reviewNote = '',
  });
  Future<Result<String>> rejectTimekeepingCorrection({
    required String id,
    required int version,
    required String reviewNote,
  });

  Future<Result<List<WeeklyMenuApprovalItem>>> getPendingMenus();
  Future<Result<String>> approveMenu({required String id, String note = ''});
  Future<Result<String>> returnMenu({required String id, required String reason});

  Future<Result<List<KitchenRequestApprovalItem>>> getKitchenRequests({String status = 'pending'});
  Future<Result<String>> reviewKitchenRequest({required String id, required String status, String approvalNotes = ''});

  Future<Result<List<ProcurementRequestApprovalItem>>> getProcurementRequests();
  Future<Result<String>> reviewProcurementRequest({
    required String id,
    required String status,
    String rejectionReason = '',
  });

  // ── Tab 3: School Operations ────────────────────────────────────────────────
  Future<Result<List<PrincipalClassroom>>> getClassrooms();
  Future<Result<String>> createClassroom({
    required String name,
    required String ageGroup,
    required int maxSize,
    required String schoolYear,
    String fullName = '',
    String campus = '',
  });
  Future<Result<List<TeacherCandidate>>> getTeacherCandidates();
  Future<Result<String>> assignHomeroomTeacher({required String classroomId, String? teacherId});

  Future<Result<List<PrincipalStudent>>> getStudents({String? classroomId, String? search});
  Future<Result<String>> changeStudentStatus({required String studentId, required String status, String reason = ''});
  Future<Result<String>> transferStudent({
    required String studentId,
    required String toClassroomId,
    required String reason,
    String? idempotencyKey,
  });

  Future<Result<List<StudentLeaveItem>>> getStudentLeaveRequests({String? status});
  Future<Result<String>> reviewStudentLeave({required String id, required String decision, String reviewNote = ''});

  Future<Result<List<ParentFeedbackItem>>> getParentFeedback({String? status});
  Future<Result<String>> respondParentFeedback({
    required String id,
    required String response,
    String status = 'responded',
  });

  Future<Result<List<ProfileChangeRequestItem>>> getProfileChangeRequests({String? status});
  Future<Result<String>> reviewProfileChangeRequest({
    required String id,
    required String decision,
    String reviewNote = '',
  });

  Future<Result<GuardLiveDashboard>> getGuardDashboard();
  Future<Result<List<SecurityIncidentItem>>> getSecurityIncidents();
  Future<Result<String>> acknowledgeIncident(String id);
  Future<Result<String>> closeIncident({required String id, required String resolutionNote});

  // ── Tab 4: Executive Reports ────────────────────────────────────────────────
  Future<Result<AccountingSummaryReport>> getAccountingSummary(String month);
  Future<Result<FinancePeriodReport>> getFinanceReport(String period);
  Future<Result<ClassQualityReport>> getClassQualityReport({required String startDate, required String endDate});
  Future<Result<GuardSummaryReport>> getGuardReport({required String startDate, required String endDate});
  Future<Result<List<HrAuditEntry>>> getHrAudit({required String fromDate, required String toDate});
  Future<Result<AbsenceReport>> getAbsenceReport({required String startDate, required String endDate});
  Future<Result<DailyServingsReport>> getDailyServings(String date);
}
