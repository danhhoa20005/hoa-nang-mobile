import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/entities/hr_guards.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết bản công nhân viên trong ngày (`HR05` — CHỈ XEM cho HR).
///
/// SECURITY: HR không chỉnh sửa trực tiếp giờ chấm công trên màn này; mọi bổ sung
/// phải đi qua đơn điều chỉnh công do Hiệu trưởng phê duyệt.
Future<void> showHrTimekeepingDetailSheet(
  BuildContext context, {
  required DailyTimekeepingRow row,
  required String dateKey,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrTimekeepingDetailSheet(row: row, dateKey: dateKey),
  );
}

class _HrTimekeepingDetailSheet extends StatelessWidget {
  const _HrTimekeepingDetailSheet({required this.row, required this.dateKey});

  final DailyTimekeepingRow row;
  final String dateKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = _rowStatus(row, l10n);
    final shiftText = row.shiftName != null
        ? '${row.shiftName} (${row.shiftStart ?? '—'}–${row.shiftEnd ?? '—'})'
        : (row.scheduledStartTime != null
              ? l10n.hrOpsAttScheduledStart(row.scheduledStartTime!)
              : l10n.hrOpsAttNoShift);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(row.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${row.employeeCode} · ${HrHierarchyGuard.roleLabel(row.role)} · ${Formatters.dateKeyDisplay(dateKey)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(
                label: row.finalized ? l10n.hrOpsAttFinalizedChip : l10n.hrOpsAttUnfinalizedChip,
                tone: row.finalized ? StatusTone.success : StatusTone.neutral,
                dense: true,
              ),
              if (row.source.isNotEmpty)
                AppStatusChip(
                  label: l10n.hrOpsAttSourceChip(HrStatusDisplay.timekeepingSourceLabel(row.source)),
                  tone: StatusTone.info,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hrOpsAttDetailSection,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(icon: Icons.schedule_outlined, label: l10n.hrOpsAttWorkShiftLabel, value: shiftText),
                if (row.scheduledStartTime != null && row.scheduledStartTime!.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.alarm_outlined,
                    label: l10n.hrOpsAttScheduledStartLabel,
                    value: row.scheduledStartTime!,
                  ),
                HrInfoLine(
                  icon: Icons.login_rounded,
                  label: l10n.hrOpsAttCheckInLabel,
                  value:
                      '${Formatters.time(row.checkInTime)}'
                      '${row.checkInSource.isNotEmpty ? ' · ${HrStatusDisplay.timekeepingSourceLabel(row.checkInSource)}' : ''}',
                ),
                HrInfoLine(
                  icon: Icons.logout_rounded,
                  label: l10n.hrOpsAttCheckOutLabel,
                  value:
                      '${Formatters.time(row.checkOutTime)}'
                      '${row.checkOutSource.isNotEmpty ? ' · ${HrStatusDisplay.timekeepingSourceLabel(row.checkOutSource)}' : ''}',
                ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  icon: Icons.timelapse_rounded,
                  label: l10n.hrOpsAttTotalDurationLabel,
                  value: HrStatusDisplay.minutesLabel(row.workingMinutes),
                ),
                HrInfoLine(
                  icon: Icons.running_with_errors_rounded,
                  label: l10n.hrOpsLateLabel,
                  value: (row.lateMinutes ?? 0) > 0 ? l10n.hrOpsMinutesValue(row.lateMinutes!) : l10n.hrOpsNoValue,
                ),
                HrInfoLine(
                  icon: Icons.directions_walk_rounded,
                  label: l10n.hrOpsEarlyLeaveLabel,
                  value: (row.earlyLeaveMinutes ?? 0) > 0
                      ? l10n.hrOpsMinutesValue(row.earlyLeaveMinutes!)
                      : l10n.hrOpsNoValue,
                ),
                HrInfoLine(
                  icon: Icons.more_time_rounded,
                  label: l10n.hrOpsAttOvertimeLabel,
                  value: (row.overtimeMinutes ?? 0) > 0
                      ? l10n.hrOpsMinutesValue(row.overtimeMinutes!)
                      : l10n.hrOpsNoValue,
                ),
                if (row.note.isNotEmpty) ...[
                  const Divider(height: AppSpacing.md),
                  HrInfoLine(icon: Icons.notes_rounded, label: l10n.commonNote, value: row.note),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: l10n.hrOpsAttReadOnlyTitle,
            message: l10n.hrOpsAttReadOnlyMsg,
          ),
        ],
      ),
    );
  }

  static (String, StatusTone) _rowStatus(DailyTimekeepingRow row, AppLocalizations l10n) {
    if (row.hasNoPunch) return (l10n.hrOpsNoPunch, StatusTone.neutral);
    if (row.missing) return (l10n.hrOpsMissingPunch, StatusTone.warning);
    if (row.isLate) return (l10n.hrOpsLateLabel, StatusTone.warning);
    return (row.finalized ? l10n.hrOpsFinalizedShort : l10n.hrOpsCompletePunch, StatusTone.success);
  }
}
