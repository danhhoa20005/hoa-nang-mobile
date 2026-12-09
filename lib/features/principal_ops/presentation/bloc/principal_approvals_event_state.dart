import 'package:equatable/equatable.dart';

import 'principal_approvals_state.dart';

export 'principal_approvals_state.dart';

/// Sự kiện trung tâm phê duyệt Ban Giám hiệu.
sealed class PrincipalApprovalsEvent extends Equatable {
  const PrincipalApprovalsEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm sự kiện khởi tạo hoặc đồng bộ phạm vi phân hệ trường học (`restartable` chung).
sealed class ApprovalsScopeEvent extends PrincipalApprovalsEvent {
  const ApprovalsScopeEvent();
}

final class ApprovalsStarted extends ApprovalsScopeEvent {
  const ApprovalsStarted({
    required this.isVicePrincipal,
    this.month,
    this.enabledModules = const {},
    this.moduleGateConfigured = false,
  });

  final bool isVicePrincipal;
  final String? month;
  final Set<String> enabledModules;
  final bool moduleGateConfigured;

  @override
  List<Object?> get props => [isVicePrincipal, month, enabledModules, moduleGateConfigured];
}

final class ApprovalsModulesChanged extends ApprovalsScopeEvent {
  const ApprovalsModulesChanged({required this.enabledModules, required this.moduleGateConfigured});

  final Set<String> enabledModules;
  final bool moduleGateConfigured;

  @override
  List<Object?> get props => [enabledModules, moduleGateConfigured];
}

/// Nhóm sự kiện làm mới, đổi tháng hoặc chuyển phân mục hàng đợi duyệt (`restartable` chung).
sealed class ApprovalsViewQueryEvent extends PrincipalApprovalsEvent {
  const ApprovalsViewQueryEvent();
}

final class ApprovalsRefreshed extends ApprovalsViewQueryEvent {
  const ApprovalsRefreshed();
}

final class ApprovalsMonthChanged extends ApprovalsViewQueryEvent {
  const ApprovalsMonthChanged(this.month);
  final String month;
  @override
  List<Object?> get props => [month];
}

final class PrincipalSegmentChanged extends ApprovalsViewQueryEvent {
  const PrincipalSegmentChanged(this.segment);
  final PrincipalApprovalSegment segment;
  @override
  List<Object?> get props => [segment];
}

final class VicePrincipalSegmentChanged extends ApprovalsViewQueryEvent {
  const VicePrincipalSegmentChanged(this.segment);
  final VicePrincipalApprovalSegment segment;
  @override
  List<Object?> get props => [segment];
}

/// Nhóm thao tác xác nhận / mở lại bảng lương (chỉ dành cho Hiệu trưởng).
sealed class PayrollApprovalEvent extends PrincipalApprovalsEvent {
  const PayrollApprovalEvent();
}

final class PayrollConfirmed extends PayrollApprovalEvent {
  const PayrollConfirmed(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

final class PayrollReopened extends PayrollApprovalEvent {
  const PayrollReopened({required this.id, required this.reason});
  final String id;
  final String reason;
  @override
  List<Object?> get props => [id, reason];
}

/// Nhóm thao tác duyệt phiếu chi vận hành & hoàn học phí (chỉ dành cho Hiệu trưởng).
sealed class FinanceRequestApprovalEvent extends PrincipalApprovalsEvent {
  const FinanceRequestApprovalEvent();
}

final class OperatingExpenseReviewed extends FinanceRequestApprovalEvent {
  const OperatingExpenseReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class RefundRequestReviewed extends FinanceRequestApprovalEvent {
  const RefundRequestReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class AccountingPeriodToggled extends PrincipalApprovalsEvent {
  const AccountingPeriodToggled({required this.close, required this.reason});
  final bool close;
  final String reason;
  @override
  List<Object?> get props => [close, reason];
}

/// Nhóm thao tác duyệt đơn nghỉ nhân sự & điều chỉnh chấm công.
sealed class HrApprovalEvent extends PrincipalApprovalsEvent {
  const HrApprovalEvent();
}

final class StaffLeaveReviewed extends HrApprovalEvent {
  const StaffLeaveReviewed({required this.id, required this.approved, this.rejectionReason = ''});
  final String id;
  final bool approved;
  final String rejectionReason;
  @override
  List<Object?> get props => [id, approved, rejectionReason];
}

final class TimekeepingCorrectionReviewed extends HrApprovalEvent {
  const TimekeepingCorrectionReviewed({
    required this.id,
    required this.version,
    required this.approved,
    this.reviewNote = '',
  });
  final String id;
  final int version;
  final bool approved;
  final String reviewNote;
  @override
  List<Object?> get props => [id, version, approved, reviewNote];
}

/// Nhóm thao tác duyệt thực đơn tuần, đề xuất bếp & đề xuất mua sắm.
sealed class KitchenApprovalEvent extends PrincipalApprovalsEvent {
  const KitchenApprovalEvent();
}

final class MenuReviewed extends KitchenApprovalEvent {
  const MenuReviewed({required this.id, required this.approved, this.noteOrReason = ''});
  final String id;
  final bool approved;
  final String noteOrReason;
  @override
  List<Object?> get props => [id, approved, noteOrReason];
}

final class KitchenRequestReviewed extends KitchenApprovalEvent {
  const KitchenRequestReviewed({required this.id, required this.status, this.notes = ''});
  final String id;
  final String status;
  final String notes;
  @override
  List<Object?> get props => [id, status, notes];
}

final class ProcurementRequestReviewed extends KitchenApprovalEvent {
  const ProcurementRequestReviewed({required this.id, required this.status, this.rejectionReason = ''});
  final String id;
  final String status;
  final String rejectionReason;
  @override
  List<Object?> get props => [id, status, rejectionReason];
}

/// Nhóm thao tác Phó Hiệu trưởng xử lý đơn nghỉ học sinh, góp ý phụ huynh & yêu cầu đổi hồ sơ.
sealed class VpParentStudentApprovalEvent extends PrincipalApprovalsEvent {
  const VpParentStudentApprovalEvent();
}

final class VpStudentLeaveReviewed extends VpParentStudentApprovalEvent {
  const VpStudentLeaveReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class VpFeedbackResponded extends VpParentStudentApprovalEvent {
  const VpFeedbackResponded({required this.id, required this.response, this.status = 'responded'});
  final String id;
  final String response;
  final String status;
  @override
  List<Object?> get props => [id, response, status];
}

final class VpProfileChangeReviewed extends VpParentStudentApprovalEvent {
  const VpProfileChangeReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}
