import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_operations_bloc.dart';

/// Hộp thoại xác nhận / nhập lý do cho các thao tác trong tab Điều hành trường (`PrincipalOperationsPage`).
abstract final class OpsActionDialogs {
  static Future<void> reviewStudentLeave(BuildContext context, StudentLeaveItem item, bool approve) async {
    final l10n = context.l10n;
    final note = approve
        ? (await showAppConfirmDialog(
                context,
                title: l10n.prinApproveStudentLeaveTitle,
                message: l10n.prinChildInClass(item.studentName, item.className),
                confirmLabel: l10n.prinApproveRequest,
              )
              ? ''
              : null)
        : await showAppReasonDialog(
            context,
            title: l10n.prinRejectStudentLeaveTitle,
            label: l10n.prinResponseNoteLabel,
            confirmLabel: l10n.commonReject,
          );
    if (note != null && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(
        OpsStudentLeaveReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note.trim()),
      );
    }
  }

  static Future<void> respondFeedback(BuildContext context, ParentFeedbackItem item) async {
    final l10n = context.l10n;
    final reply = await showAppReasonDialog(
      context,
      title: l10n.prinRespondParentTitle,
      label: l10n.prinResponseContentMin3,
      message: '${item.studentName}: ${item.subject}',
      confirmLabel: l10n.prinSendResponse,
    );
    if (reply != null && reply.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(OpsFeedbackResponded(id: item.id, response: reply.trim()));
    }
  }

  static Future<void> reviewProfileChange(BuildContext context, ProfileChangeRequestItem item, bool approve) async {
    final l10n = context.l10n;
    final note = approve
        ? (await showAppConfirmDialog(
                context,
                title: l10n.prinApproveProfileChangeTitle,
                message: l10n.prinApplyProfileInfoConfirm(item.studentName),
                confirmLabel: l10n.commonApprove,
              )
              ? ''
              : null)
        : await showAppReasonDialog(
            context,
            title: l10n.prinRejectProfileChangeTitle,
            label: l10n.prinRejectReasonRequired,
            confirmLabel: l10n.commonReject,
          );
    if (note != null && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(
        OpsProfileChangeReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note.trim()),
      );
    }
  }

  static Future<void> closeIncident(BuildContext context, SecurityIncidentItem item) async {
    final l10n = context.l10n;
    final note = await showAppReasonDialog(
      context,
      title: l10n.prinCloseIncidentTitle,
      label: l10n.prinIncidentResolutionRequired,
      message: item.location,
      confirmLabel: l10n.prinConfirmClose,
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(SecurityIncidentClosed(id: item.id, resolutionNote: note.trim()));
    }
  }

  static Future<void> resolveEmergency(BuildContext context, EmergencyModeInfo emergency) async {
    final l10n = context.l10n;
    final note = await showAppReasonDialog(
      context,
      title: l10n.prinEndEmergencyTitle,
      label: l10n.prinResolutionNoteRequiredLabel,
      message: emergency.title,
      confirmLabel: l10n.prinEndEmergencyBtn,
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(OpsEmergencyResolved(id: emergency.id, resolutionNote: note.trim()));
    }
  }
}
