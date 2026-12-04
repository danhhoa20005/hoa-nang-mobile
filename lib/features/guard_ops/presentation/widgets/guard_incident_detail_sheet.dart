import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_logs_entities.dart';
import 'guard_incident_sheet.dart';

/// **G08 — Chi tiết sự cố an ninh**: mở khi chạm bất kỳ thẻ sự cố nào từ **G07** hoặc **G01**.
///
/// SECURITY:
/// - Chỉ hiển thị tên học sinh liên quan tối giản (`studentName`, không mở hồ sơ đầy đủ).
/// - Chỉ cho phép chuyển sang `in_progress` / `handed_over`, TUYỆT ĐỐI KHÔNG có nút `closed`.
Future<void> showGuardIncidentDetailSheet(
  BuildContext context, {
  required GuardIncident incident,
  bool busy = false,
  void Function(GuardIncidentUpdateStatus nextStatus, String resolutionNote)? onUpdateStatus,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _GuardIncidentDetailBody(incident: incident, busy: busy, onUpdateStatus: onUpdateStatus),
  );
}

class _GuardIncidentDetailBody extends StatelessWidget {
  const _GuardIncidentDetailBody({required this.incident, required this.busy, this.onUpdateStatus});

  final GuardIncident incident;
  final bool busy;
  final void Function(GuardIncidentUpdateStatus nextStatus, String resolutionNote)? onUpdateStatus;

  (String, StatusTone) _statusMeta(BuildContext context) {
    final l10n = context.l10n;
    return switch (incident.status) {
      'open' => (l10n.guardStatusNew, StatusTone.warning),
      'in_progress' => (l10n.guardStatusInProgress, StatusTone.info),
      'handed_over' => (l10n.guardStatusHandedOver, StatusTone.primary),
      'closed' => (l10n.guardStatusClosed, StatusTone.success),
      _ => (incident.status, StatusTone.neutral),
    };
  }

  (String, StatusTone) _severityMeta(BuildContext context) {
    final l10n = context.l10n;
    return switch (incident.severity) {
      'emergency' => (l10n.guardSeverityEmergency, StatusTone.danger),
      'serious' => (l10n.guardSeveritySerious, StatusTone.warning),
      _ => (l10n.guardSeverityNormal, StatusTone.neutral),
    };
  }

  String _roleLabel(BuildContext context, String role) {
    final l10n = context.l10n;
    return switch (role.toLowerCase().trim()) {
      'principal' => l10n.guardRolePrincipal,
      'vice_principal' => l10n.guardRoleVicePrincipal,
      'admin' => l10n.guardRoleAdmin,
      'guard' || 'security' => l10n.guardRoleGuard,
      'teacher' => l10n.guardRoleTeacher,
      'hr' => l10n.guardRoleHr,
      'chef' || 'kitchen' => l10n.guardRoleChef,
      'accountant' => l10n.guardRoleAccountant,
      'nurse' => l10n.guardRoleNurse,
      'system' => l10n.guardRoleSystem,
      _ => role,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categoryLabel = guardIncidentCategories[incident.category] ?? incident.category;
    final (statusLabel, statusTone) = _statusMeta(context);
    final (sevLabel, sevTone) = _severityMeta(context);
    final sortedNotes = [...incident.managementNotes]
      ..sort((a, b) => (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));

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
            title: Text(categoryLabel, style: theme.textTheme.titleLarge),
            subtitle: Text(
              '${incident.location} · ${Formatters.dateKeyDisplay(incident.incidentDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: sevLabel, tone: sevTone, dense: true),
              if (incident.studentName.isNotEmpty)
                AppStatusChip(
                  label: l10n.guardRelatedStudentChip(incident.studentName),
                  tone: StatusTone.info,
                  icon: Icons.child_care_rounded,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.guardIncidentDescLabel, style: theme.textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(incident.description, style: theme.textTheme.bodyMedium),
                if (incident.actionTaken.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.guardIncidentActionTakenLabel, style: theme.textTheme.labelMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(incident.actionTaken, style: theme.textTheme.bodySmall),
                ],
                if (incident.resolutionNote.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.guardIncidentResolutionLabel, style: theme.textTheme.labelMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(incident.resolutionNote, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          AppSectionHeader(title: l10n.guardIncidentTimelineSection, topPadding: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TimelineStep(
                  title: l10n.guardIncidentTimelineReported,
                  actor: incident.reportedByName.isEmpty ? l10n.guardSecurityTeamFallback : incident.reportedByName,
                  timestamp: incident.effectiveReportedAt,
                  tone: StatusTone.warning,
                ),
                if (incident.acknowledgedAt != null || incident.acknowledgedByName.isNotEmpty) ...[
                  const Divider(height: AppSpacing.md),
                  _TimelineStep(
                    title: l10n.guardIncidentTimelineAck,
                    actor: incident.acknowledgedByName.isEmpty
                        ? l10n.guardSchoolMgmtFallback
                        : incident.acknowledgedByName,
                    timestamp: incident.acknowledgedAt,
                    tone: StatusTone.info,
                  ),
                ],
                for (final note in sortedNotes) ...[
                  const Divider(height: AppSpacing.md),
                  _TimelineStep(
                    title: l10n.guardIncidentTimelineDirective,
                    actor: [
                      note.authorName,
                      if (note.authorRole.isNotEmpty) _roleLabel(context, note.authorRole),
                    ].join(' · '),
                    timestamp: note.createdAt,
                    body: note.note,
                    tone: StatusTone.primary,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (incident.canGuardUpdate && onUpdateStatus != null)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (incident.isOpen)
                  AppButton(
                    label: l10n.guardStatusInProgress,
                    icon: Icons.play_arrow_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: busy,
                    onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.inProgress),
                  ),
                AppButton(
                  label: l10n.guardIncidentActionHandOver,
                  icon: Icons.forward_to_inbox_rounded,
                  variant: AppButtonVariant.primary,
                  expand: false,
                  loading: busy,
                  onPressed: busy ? null : () => _promptAndUpdate(context, GuardIncidentUpdateStatus.handedOver),
                ),
              ],
            )
          else
            Text(
              incident.isHandedOver
                  ? l10n.guardIncidentLockedHandedOver
                  : incident.isClosed
                  ? l10n.guardIncidentLockedClosed
                  : l10n.guardIncidentReadOnlyHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  Future<void> _promptAndUpdate(BuildContext context, GuardIncidentUpdateStatus nextStatus) async {
    final l10n = context.l10n;
    final note = await showAppReasonDialog(
      context,
      title: l10n.guardIncidentUpdateTitle(nextStatus.label),
      label: l10n.guardIncidentResolutionNoteLabel,
      confirmLabel: l10n.guardUpdateBtn,
      required: false,
    );
    if (note == null || !context.mounted) return;
    Navigator.of(context).pop();
    onUpdateStatus?.call(nextStatus, note);
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.actor,
    required this.timestamp,
    required this.tone,
    this.body,
  });

  final String title;
  final String actor;
  final DateTime? timestamp;
  final StatusTone tone;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (_, fg) = AppStatusChip.toneColors(context, tone);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                [if (actor.isNotEmpty) actor, if (timestamp != null) Formatters.dateTime(timestamp)].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (body != null && body!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(body!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
