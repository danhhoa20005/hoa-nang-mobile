import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Ánh xạ trạng thái nghiệp vụ HR sang nhãn bản địa hóa & sắc độ WCAG AA.
abstract final class HrStatusDisplay {
  static (String, StatusTone) employeeStatus(String status) => switch (status) {
    'active' => (PureL10n.pHrEmpStatusActive(), StatusTone.success),
    'on_leave' => (PureL10n.pHrEmpStatusOnLeave(), StatusTone.warning),
    'resigned' => (PureL10n.pHrEmpStatusResigned(), StatusTone.neutral),
    _ => (PureL10n.pHrStatusUnknown(), StatusTone.neutral),
  };

  static (String, StatusTone) accountStatus(String status) => switch (status) {
    'active' => (PureL10n.pHrAccStatusActive(), StatusTone.success),
    'suspended' => (PureL10n.pHrAccStatusSuspended(), StatusTone.warning),
    'inactive' => (PureL10n.pHrAccStatusInactive(), StatusTone.danger),
    _ => (PureL10n.pHrStatusUnknown(), StatusTone.neutral),
  };

  static (String, StatusTone) payrollStatus(String status) => switch (status) {
    'draft' => (PureL10n.pHrPayrollStatusDraft(), StatusTone.neutral),
    'reviewed' => (PureL10n.pHrPayrollStatusReviewed(), StatusTone.warning),
    'confirmed' => (PureL10n.pHrStatusConfirmed(), StatusTone.info),
    'paid' => (PureL10n.pHrPayrollStatusPaid(), StatusTone.success),
    _ => (PureL10n.pHrStatusUnknown(), StatusTone.neutral),
  };

  static (String, StatusTone) leaveStatus(String status) => switch (status) {
    'pending' => (PureL10n.pHrLeaveStatusPending(), StatusTone.warning),
    'approved' => (PureL10n.pHrLeaveStatusApproved(), StatusTone.success),
    'rejected' => (PureL10n.pHrLeaveStatusRejected(), StatusTone.danger),
    'cancelled' => (PureL10n.pHrLeaveStatusCancelled(), StatusTone.neutral),
    _ => (PureL10n.pHrStatusUnknown(), StatusTone.neutral),
  };

  static String leaveTypeLabel(String type) => switch (type.toLowerCase().trim()) {
    'annual' => PureL10n.pHrLeaveTypeAnnual(),
    'sick' => PureL10n.pHrLeaveTypeSick(),
    'maternity' => PureL10n.pHrLeaveTypeMaternity(),
    'personal' => PureL10n.pHrLeaveTypePersonal(),
    'unpaid' => PureL10n.pHrLeaveTypeUnpaid(),
    'compensatory' => PureL10n.pHrLeaveTypeCompensatory(),
    _ => PureL10n.pHrLeaveTypeOther(),
  };

  /// Dịch mã loại đơn điều chỉnh chấm công sang nhãn bản địa hóa rõ nghĩa.
  static String adjustmentTypeLabel(String type) => switch (type.toUpperCase().trim()) {
    'MISSING_CHECK_IN' => PureL10n.pHrAdjMissingCheckIn(),
    'MISSING_CHECK_OUT' => PureL10n.pHrAdjMissingCheckOut(),
    'LATE_CHECK_IN' => PureL10n.pHrAdjLateCheckIn(),
    'EARLY_CHECK_OUT' => PureL10n.pHrAdjEarlyCheckOut(),
    'ATTENDANCE_CORRECTION' => PureL10n.pHrAdjAttendanceCorrection(),
    'LATE_JUSTIFICATION' => PureL10n.pHrAdjLateJustification(),
    'DEVICE_FAILURE' => PureL10n.pHrAdjDeviceFailure(),
    'COMPENSATION' => PureL10n.pHrAdjCompensation(),
    'MANUAL_ADJUSTMENT' => PureL10n.pHrAdjManualAdjustment(),
    _ => PureL10n.pHrAdjManualAdjustment(),
  };

  /// Dịch nguồn chấm công (`biometric` / `manual` / `correction` / `merged`) sang nhãn bản địa hóa.
  static String timekeepingSourceLabel(String source) => switch (source.toLowerCase().trim()) {
    'biometric' => PureL10n.pHrSourceBiometric(),
    'manual' => PureL10n.pHrSourceManual(),
    'correction' => PureL10n.pHrSourceCorrection(),
    'merged' => PureL10n.pHrSourceMerged(),
    _ => PureL10n.pHrSourceUndetermined(),
  };

  /// Nhãn ngắn ngày trong tuần theo quy ước JS/backend (`0 = CN`, `1 = T2` ... `6 = T7`).
  static String weekdayShortLabel(int weekday) => switch (weekday) {
    0 => PureL10n.pHrWeekdaySun(),
    1 => PureL10n.pHrWeekdayMon(),
    2 => PureL10n.pHrWeekdayTue(),
    3 => PureL10n.pHrWeekdayWed(),
    4 => PureL10n.pHrWeekdayThu(),
    5 => PureL10n.pHrWeekdayFri(),
    6 => PureL10n.pHrWeekdaySat(),
    _ => '—',
  };

  /// Định dạng tổng số phút công thành chuỗi dễ đọc (`8g 15p` / `30 phút` hoặc `8h 15m` / `30 min`).
  static String minutesLabel(int? minutes) {
    if (minutes == null || minutes <= 0) return '—';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (hours == 0) return PureL10n.pHrMinutesOnly(rem);
    if (rem == 0) return PureL10n.pHrHoursOnly(hours);
    return PureL10n.pHrHoursMinutes(hours, rem);
  }

  /// Dịch danh mục nhật ký kiểm toán HR sang nhãn bản địa hóa.
  static String auditCategoryLabel(String category) => switch (category.toLowerCase().trim()) {
    'profile' => PureL10n.pHrAuditCatProfile(),
    'payroll' => PureL10n.pHrAuditCatPayroll(),
    'timekeeping' => PureL10n.pHrAuditCatTimekeeping(),
    'staffing' => PureL10n.pHrAuditCatStaffing(),
    'leave' => PureL10n.pHrSourceLeave(),
    'accounts' => PureL10n.pHrAuditCatAccounts(),
    'internal' => PureL10n.pHrAuditCatInternal(),
    'audit' => PureL10n.pHrAuditCatAudit(),
    _ => category,
  };

  /// Dịch loại thao tác kiểm toán (`read` / `change` / `export` / `blocked`).
  static String auditOperationLabel(String operation) => switch (operation.toLowerCase().trim()) {
    'read' => PureL10n.pHrAuditOpRead(),
    'change' => PureL10n.pHrAuditOpChange(),
    'export' => PureL10n.pHrAuditOpExport(),
    'blocked' => PureL10n.pHrAuditOpBlocked(),
    _ => operation,
  };

  static (String, StatusTone) deviceStatus(String status) => switch (status) {
    'ONLINE' => (PureL10n.pHrDeviceOnline(), StatusTone.success),
    'OFFLINE' => (PureL10n.pHrDeviceOffline(), StatusTone.danger),
    'AUTH_FAILED' => (PureL10n.pHrDeviceAuthFailed(), StatusTone.danger),
    'ERROR' => (PureL10n.pHrDeviceError(), StatusTone.warning),
    _ => (PureL10n.pHrDeviceUnchecked(), StatusTone.neutral),
  };

  static (String, StatusTone) timesheetStatus(String status) => switch (status) {
    'confirmed' => (PureL10n.pHrStatusConfirmed(), StatusTone.success),
    'disputed' => (PureL10n.pHrTimesheetDisputed(), StatusTone.danger),
    _ => (PureL10n.pHrTimesheetPending(), StatusTone.warning),
  };

  /// Dịch mã hành động lịch sử biến động hồ sơ nhân sự sang tiêu đề, nhãn chip ngắn và tông màu.
  static (String, String, StatusTone) employeeHistoryAction(String action) => switch (action.toUpperCase().trim()) {
    'EMPLOYEE_CREATED' => (PureL10n.pHrHistCreatedTitle(), PureL10n.pHrHistCreatedBadge(), StatusTone.success),
    'EMPLOYEE_UPDATED' => (PureL10n.pHrHistUpdatedTitle(), PureL10n.pHrHistUpdatedBadge(), StatusTone.info),
    'EMPLOYEE_RESIGNED' => (PureL10n.pHrHistResignedTitle(), PureL10n.pHrHistResignedBadge(), StatusTone.warning),
    _ => (action.isEmpty ? PureL10n.pHrHistDefaultTitle() : action, PureL10n.pHrHistUpdatedBadge(), StatusTone.info),
  };

  /// Dịch mã nguồn ghi nhận kiểm toán (`security` / `payroll` / `employee_history`...) sang nhãn bản địa hóa.
  static String auditSourceLabel(String source) => switch (source.toLowerCase().trim()) {
    'security' => PureL10n.pHrAuditSrcSecurity(),
    'payroll' => PureL10n.pHrAuditSrcPayroll(),
    'employee_history' => PureL10n.pHrAuditSrcEmpHistory(),
    'timekeeping' => PureL10n.pHrAuditCatTimekeeping(),
    'leave' => PureL10n.pHrSourceLeave(),
    'staffing' => PureL10n.pHrAuditSrcStaffing(),
    'accounts' => PureL10n.pHrAuditSrcAccounts(),
    'internal' => PureL10n.pHrAuditSrcInternal(),
    '' => PureL10n.pHrAuditSrcHrSystem(),
    _ => source,
  };

  /// Dịch loại đối tượng ánh xạ máy chấm công (`EMPLOYEE` / `STUDENT`) sang nhãn bản địa hóa.
  static String biometricSubjectLabel(String subjectType) => switch (subjectType.toUpperCase().trim()) {
    'STUDENT' => PureL10n.pHrSubjectStudent(),
    'EMPLOYEE' => PureL10n.pHrSubjectEmployee(),
    _ => PureL10n.pHrSubjectEmployee(),
  };
}

/// Alias ngắn đồng bộ tên cho helper nhãn trạng thái HR.
typedef HrStatusLabels = HrStatusDisplay;
