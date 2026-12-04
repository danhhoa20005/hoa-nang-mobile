import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import 'guard_incident_sheet.dart';

/// **G11 — Trường hợp cần xác minh**: tổng hợp các lịch đón cần OTP, đối chiếu ảnh,
/// đối chiếu biển số, bé đang vắng mặt và các sự cố `invalid_picker`/`unauthorized_person`.
///
/// SECURITY: Tuyệt đối KHÔNG cung cấp nút xác nhận bàn giao nhanh hay bỏ qua xác minh.
Future<void> showGuardVerificationQueueSheet(
  BuildContext context, {
  required List<GuardPickupRecord> verificationPickups,
  required List<GuardIncident> verificationIncidents,
  required VoidCallback onOpenGate,
  ValueChanged<GuardIncident>? onOpenIncident,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) => _VerificationQueueBody(
      pickups: verificationPickups,
      incidents: verificationIncidents,
      onOpenGate: () {
        Navigator.of(sheetCtx).pop();
        onOpenGate();
      },
      onOpenIncident: onOpenIncident == null
          ? null
          : (inc) {
              Navigator.of(sheetCtx).pop();
              onOpenIncident(inc);
            },
    ),
  );
}

class _VerificationQueueBody extends StatelessWidget {
  const _VerificationQueueBody({
    required this.pickups,
    required this.incidents,
    required this.onOpenGate,
    this.onOpenIncident,
  });

  final List<GuardPickupRecord> pickups;
  final List<GuardIncident> incidents;
  final VoidCallback onOpenGate;
  final ValueChanged<GuardIncident>? onOpenIncident;

  List<String> _pickupReasons(BuildContext context, GuardPickupRecord rec) {
    final l10n = context.l10n;
    return [
      if (rec.isOtp) l10n.guardVerifyReasonOtp,
      if (rec.picker.requiresPhotoComparison) l10n.guardVerifyReasonPhoto,
      if (rec.picker.requiresVehicleComparison) l10n.guardVerifyReasonVehicle(rec.picker.vehiclePlate),
      if (rec.isStudentAbsent) l10n.guardVerifyReasonAbsent,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final total = pickups.length + incidents.length;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCardHeader(
            title: Text(l10n.guardVerificationQueueTitle, style: theme.textTheme.titleLarge),
            trailing: AppStatusChip(
              label: l10n.guardVerificationQueueCountChip(total),
              tone: total > 0 ? StatusTone.warning : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppNoticeBanner(
            tone: StatusTone.warning,
            icon: Icons.gpp_maybe_outlined,
            title: l10n.guardVerificationNoBypassTitle,
            message: l10n.guardVerificationNoBypassMsg,
          ),
          if (total == 0) ...[
            const SizedBox(height: AppSpacing.md),
            AppEmptyState(
              icon: Icons.verified_user_outlined,
              title: l10n.guardVerificationEmptyTitle,
              message: l10n.guardVerificationEmptyMsg,
            ),
          ] else ...[
            if (incidents.isNotEmpty) ...[
              AppSectionHeader(
                title: l10n.guardVerificationIncidentsHeader(incidents.length),
                topPadding: AppSpacing.md,
              ),
              for (final inc in incidents) ...[
                _VerificationIncidentItem(
                  incident: inc,
                  onTap: onOpenIncident == null ? null : () => onOpenIncident!(inc),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            if (pickups.isNotEmpty) ...[
              AppSectionHeader(title: l10n.guardVerificationPickupsHeader(pickups.length), topPadding: AppSpacing.md),
              for (final rec in pickups) ...[
                _VerificationPickupItem(record: rec, reasons: _pickupReasons(context, rec), onOpenGate: onOpenGate),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _VerificationPickupItem extends StatelessWidget {
  const _VerificationPickupItem({required this.record, required this.reasons, required this.onOpenGate});

  final GuardPickupRecord record;
  final List<String> reasons;
  final VoidCallback onOpenGate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (record.className.isNotEmpty) record.className,
                if (record.picker.fullName.isNotEmpty) l10n.guardPickerPrefix(record.picker.fullName),
                if (record.expectedPickupTime.isNotEmpty) record.expectedPickupTime,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: record.isOtp ? l10n.guardOtpChip : l10n.guardVerifyChip,
              tone: record.isStudentAbsent ? StatusTone.danger : StatusTone.warning,
              dense: true,
            ),
          ),
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: 4,
              children: [
                for (final reason in reasons)
                  AppStatusChip(label: reason, tone: StatusTone.warning, icon: Icons.rule_rounded, dense: true),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOpenGateToVerifyBtn,
            icon: Icons.qr_code_scanner_rounded,
            variant: AppButtonVariant.outlined,
            onPressed: onOpenGate,
          ),
        ],
      ),
    );
  }
}

class _VerificationIncidentItem extends StatelessWidget {
  const _VerificationIncidentItem({required this.incident, this.onTap});

  final GuardIncident incident;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('$categoryLabel · ${incident.location}', style: theme.textTheme.titleSmall),
            subtitle: Text(
              incident.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            trailing: AppStatusChip(label: l10n.guardAlertChip, tone: StatusTone.danger, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.guardHoldChildSafeWarning,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
          ),
          if (onTap != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.guardViewIncidentDetailBtn,
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: onTap,
            ),
          ],
        ],
      ),
    );
  }
}
