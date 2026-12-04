import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_approvals_bloc.dart';
import 'accounting_period_slide_sheet.dart';

/// Hộp thoại xác nhận / nhập lý do cho mọi thao tác phê duyệt Ban Giám hiệu.
abstract final class ApprovalActionDialogs {
  static Future<void> confirmPayroll(BuildContext context, PayrollApprovalItem item) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.prinConfirmPayrollTitle,
      message: l10n.prinConfirmPayrollMessage(item.employeeName, item.month, item.year),
      confirmLabel: l10n.prinConfirmApprove,
    );
    if (ok && context.mounted) context.read<PrincipalApprovalsBloc>().add(PayrollConfirmed(item.id));
  }

  static Future<void> reopenPayroll(BuildContext context, PayrollApprovalItem item) async {
    final l10n = context.l10n;
    final reason = await showAppReasonDialog(
      context,
      title: l10n.prinReopenPayrollTitle,
      label: l10n.prinReopenReasonMin10,
      message: '${item.employeeName} (${item.month}/${item.year})',
      confirmLabel: l10n.prinReopenPayslipBtn,
    );
    if (reason != null && reason.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(PayrollReopened(id: item.id, reason: reason.trim()));
    }
  }

  /// Xác nhận đóng / mở lại kỳ kế toán kèm thanh trượt **Lucian #462**.
  static Future<void> togglePeriod(BuildContext context, bool close) async {
    final reason = await showAppBottomSheet<String>(context, builder: (_) => AccountingPeriodSlideSheet(close: close));
    if (reason != null && reason.trim().length >= 10 && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(AccountingPeriodToggled(close: close, reason: reason.trim()));
    }
  }

  static Future<void> reviewExpense(BuildContext context, OperatingExpenseApprovalItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveExpenseTitle,
      confirmMessage: l10n.prinApproveExpenseMessage(item.payee),
      rejectTitle: l10n.prinRejectExpenseTitle,
      rejectLabel: l10n.prinRejectReasonMin5,
      rejectSubject: item.payee,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        OperatingExpenseReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> reviewRefund(BuildContext context, RefundApprovalItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveRefundTitle,
      confirmMessage: l10n.prinApproveRefundMessage(item.studentName),
      rejectTitle: l10n.prinRejectRefundTitle,
      rejectLabel: l10n.prinRejectReasonMin5,
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        RefundRequestReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> reviewStaffLeave(BuildContext context, StaffLeaveApprovalItem item, bool approve) async {
    final l10n = context.l10n;
    final reason = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveStaffLeaveTitle,
      confirmMessage: l10n.prinApproveStaffLeaveMessage(item.totalDays, item.employeeName),
      rejectTitle: l10n.prinRejectStaffLeaveTitle,
      rejectLabel: l10n.prinRejectReasonMin5,
      rejectSubject: item.employeeName,
    );
    if (reason != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        StaffLeaveReviewed(id: item.id, approved: approve, rejectionReason: reason),
      );
    }
  }

  static Future<void> reviewCorrection(BuildContext context, TimekeepingCorrectionItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveCorrectionTitle,
      confirmMessage: l10n.prinApproveCorrectionMessage(item.employeeName, item.requestedTime),
      rejectTitle: l10n.prinRejectCorrectionTitle,
      rejectLabel: l10n.prinRejectReasonRequired,
      rejectSubject: item.employeeName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        TimekeepingCorrectionReviewed(id: item.id, version: item.version, approved: approve, reviewNote: note),
      );
    }
  }

  static Future<void> reviewMenu(BuildContext context, WeeklyMenuApprovalItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveMenuTitle,
      confirmMessage: l10n.prinApproveMenuMessage(item.weekNumber, item.className),
      rejectTitle: l10n.prinReturnMenuTitle,
      rejectLabel: l10n.prinReturnReasonRequired,
      rejectSubject: l10n.prinWeekAndClass(item.weekNumber, item.className),
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(MenuReviewed(id: item.id, approved: approve, noteOrReason: note));
    }
  }

  static Future<void> reviewKitchenReq(BuildContext context, KitchenRequestApprovalItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveKitchenReqTitle,
      confirmMessage: '${item.requestCode}: ${item.title}',
      rejectTitle: l10n.prinRejectKitchenReqTitle,
      rejectLabel: l10n.prinRejectNoteRequired,
      rejectSubject: item.title,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        KitchenRequestReviewed(id: item.id, status: approve ? 'approved' : 'rejected', notes: note),
      );
    }
  }

  static Future<void> reviewProcurementReq(
    BuildContext context,
    ProcurementRequestApprovalItem item,
    bool approve,
  ) async {
    final l10n = context.l10n;
    final reason = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveProcurementTitle,
      confirmMessage: '${item.requesterName} · ${item.reason}',
      rejectTitle: l10n.prinRejectProcurementTitle,
      rejectLabel: l10n.prinRejectReasonRequired,
      rejectSubject: item.requesterName,
    );
    if (reason != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        ProcurementRequestReviewed(id: item.id, status: approve ? 'approved' : 'rejected', rejectionReason: reason),
      );
    }
  }

  static Future<void> reviewVpStudentLeave(BuildContext context, StudentLeaveItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveStudentLeaveTitle,
      confirmMessage: l10n.prinChildInClass(item.studentName, item.className),
      rejectTitle: l10n.prinRejectStudentLeaveTitle,
      rejectLabel: l10n.prinResponseNoteLabel,
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        VpStudentLeaveReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<void> respondVpFeedback(BuildContext context, ParentFeedbackItem item) async {
    final l10n = context.l10n;
    final reply = await showAppReasonDialog(
      context,
      title: l10n.prinRespondFeedbackDialogTitle,
      label: l10n.prinResponseContentMin3,
      message: '${item.studentName}: ${item.subject}',
      confirmLabel: l10n.prinSendResponse,
    );
    if (reply != null && reply.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(VpFeedbackResponded(id: item.id, response: reply.trim()));
    }
  }

  static Future<void> reviewVpProfile(BuildContext context, ProfileChangeRequestItem item, bool approve) async {
    final l10n = context.l10n;
    final note = await _confirmOrReason(
      context,
      approve: approve,
      confirmTitle: l10n.prinApproveChildProfileTitle,
      confirmMessage: l10n.prinApplyChangesForChild(item.studentName),
      rejectTitle: l10n.prinRejectProfileReqTitle,
      rejectLabel: l10n.prinRejectReasonRequired,
      rejectSubject: item.studentName,
    );
    if (note != null && context.mounted) {
      context.read<PrincipalApprovalsBloc>().add(
        VpProfileChangeReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note),
      );
    }
  }

  static Future<String?> _confirmOrReason(
    BuildContext context, {
    required bool approve,
    required String confirmTitle,
    required String confirmMessage,
    required String rejectTitle,
    required String rejectLabel,
    required String rejectSubject,
  }) async {
    final l10n = context.l10n;
    if (approve) {
      final ok = await showAppConfirmDialog(
        context,
        title: confirmTitle,
        message: confirmMessage,
        confirmLabel: l10n.commonApprove,
      );
      return ok ? '' : null;
    }
    final res = await showAppReasonDialog(
      context,
      title: rejectTitle,
      label: rejectLabel,
      message: rejectSubject,
      confirmLabel: l10n.commonReject,
    );
    return res?.trim();
  }
}
