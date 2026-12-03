import 'package:equatable/equatable.dart';

import 'principal_approvals_state.dart';

export 'principal_approvals_state.dart';

/// Sự kiện trung tâm phê duyệt Ban Giám hiệu.
sealed class PrincipalApprovalsEvent extends Equatable {
  const PrincipalApprovalsEvent();

  @override
  List<Object?> get props => [];
}

final class ApprovalsStarted extends PrincipalApprovalsEvent {
  const ApprovalsStarted({required this.isVicePrincipal, this.month});
  final bool isVicePrincipal;
  final String? month;
  @override
  List<Object?> get props => [isVicePrincipal, month];
}

final class ApprovalsRefreshed extends PrincipalApprovalsEvent {
  const ApprovalsRefreshed();
}

final class ApprovalsMonthChanged extends PrincipalApprovalsEvent {
  const ApprovalsMonthChanged(this.month);
  final String month;
  @override
  List<Object?> get props => [month];
}

final class PrincipalSegmentChanged extends PrincipalApprovalsEvent {
  const PrincipalSegmentChanged(this.segment);
  final PrincipalApprovalSegment segment;
  @override
  List<Object?> get props => [segment];
}

final class VicePrincipalSegmentChanged extends PrincipalApprovalsEvent {
  const VicePrincipalSegmentChanged(this.segment);
  final VicePrincipalApprovalSegment segment;
  @override
  List<Object?> get props => [segment];
}

final class PayrollConfirmed extends PrincipalApprovalsEvent {
  const PayrollConfirmed(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

final class PayrollReopened extends PrincipalApprovalsEvent {
  const PayrollReopened({required this.id, required this.reason});
  final String id;
  final String reason;
  @override
  List<Object?> get props => [id, reason];
}

final class OperatingExpenseReviewed extends PrincipalApprovalsEvent {
  const OperatingExpenseReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class RefundRequestReviewed extends PrincipalApprovalsEvent {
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

final class StaffLeaveReviewed extends PrincipalApprovalsEvent {
  const StaffLeaveReviewed({required this.id, required this.approved, this.rejectionReason = ''});
  final String id;
  final bool approved;
  final String rejectionReason;
  @override
  List<Object?> get props => [id, approved, rejectionReason];
}

final class TimekeepingCorrectionReviewed extends PrincipalApprovalsEvent {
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

final class MenuReviewed extends PrincipalApprovalsEvent {
  const MenuReviewed({required this.id, required this.approved, this.noteOrReason = ''});
  final String id;
  final bool approved;
  final String noteOrReason;
  @override
  List<Object?> get props => [id, approved, noteOrReason];
}

final class KitchenRequestReviewed extends PrincipalApprovalsEvent {
  const KitchenRequestReviewed({required this.id, required this.status, this.notes = ''});
  final String id;
  final String status;
  final String notes;
  @override
  List<Object?> get props => [id, status, notes];
}

final class ProcurementRequestReviewed extends PrincipalApprovalsEvent {
  const ProcurementRequestReviewed({required this.id, required this.status, this.rejectionReason = ''});
  final String id;
  final String status;
  final String rejectionReason;
  @override
  List<Object?> get props => [id, status, rejectionReason];
}

final class VpStudentLeaveReviewed extends PrincipalApprovalsEvent {
  const VpStudentLeaveReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}

final class VpFeedbackResponded extends PrincipalApprovalsEvent {
  const VpFeedbackResponded({required this.id, required this.response, this.status = 'responded'});
  final String id;
  final String response;
  final String status;
  @override
  List<Object?> get props => [id, response, status];
}

final class VpProfileChangeReviewed extends PrincipalApprovalsEvent {
  const VpProfileChangeReviewed({required this.id, required this.decision, this.reviewNote = ''});
  final String id;
  final String decision;
  final String reviewNote;
  @override
  List<Object?> get props => [id, decision, reviewNote];
}
