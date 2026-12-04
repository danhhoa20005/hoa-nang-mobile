import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';

/// Danh sách bản ghi chấm công theo ngày của giáo viên.
class TimekeepingRecordsList extends StatelessWidget {
  const TimekeepingRecordsList({super.key, required this.records, required this.lastUpdated});

  final List<TimekeepingRecord> records;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    if (records.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [AppEmptyState(title: l10n.timekeepingEmptyRecords, icon: Icons.access_time_outlined)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
      itemCount: records.length + (lastUpdated != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (lastUpdated != null && index == 0) return LastUpdatedLabel(time: lastUpdated);
        final rec = records[lastUpdated != null ? index - 1 : index];
        return _RecordCard(record: rec, locale: locale);
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.locale});

  final TimekeepingRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dayText = record.workday == record.workday.roundToDouble()
        ? record.workday.toInt().toString()
        : record.workday.toStringAsFixed(1);
    final (statusLabel, statusTone) = switch (record.status.trim().toLowerCase()) {
      'present' => (l10n.timekeepingWorkdayValue(dayText), StatusTone.success),
      'incomplete' => (l10n.timekeepingIncomplete, StatusTone.warning),
      'absent' => (l10n.statusAbsent, StatusTone.danger),
      'leave' => (l10n.statusAbsentPermission, StatusTone.info),
      _ => (l10n.statusUnknown, StatusTone.neutral),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(Formatters.date(record.workDate, locale), style: theme.textTheme.titleSmall),
            subtitle: record.shift != null
                ? Text(
                    '${record.shift!.name} (${record.shift!.startTime}–${record.shift!.endTime})',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  )
                : null,
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(
            icon: Icons.login_rounded,
            label: l10n.timekeepingCheckIn,
            value: Formatters.time(record.checkInTime),
          ),
          InfoRow(
            icon: Icons.logout_rounded,
            label: l10n.timekeepingCheckOut,
            value: Formatters.time(record.checkOutTime),
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (record.source.trim().isNotEmpty) _sourceChip(context, record.source),
              if (record.finalized) AppStatusChip(label: l10n.timekeepingFinalized, tone: StatusTone.info, dense: true),
              if ((record.lateMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingLateMinutes(record.lateMinutes!),
                  tone: StatusTone.warning,
                  dense: true,
                ),
              if ((record.earlyLeaveMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingEarlyMinutes(record.earlyLeaveMinutes!),
                  tone: StatusTone.warning,
                  dense: true,
                ),
              if ((record.overtimeMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingOvertimeMinutes(record.overtimeMinutes!),
                  tone: StatusTone.primary,
                  dense: true,
                ),
            ],
          ),
          if (record.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(record.note, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  static Widget _sourceChip(BuildContext context, String raw) {
    final l10n = context.l10n;
    final (label, icon) = switch (raw.trim().toLowerCase()) {
      'biometric' || 'device' => (l10n.timekeepingSourceBiometric, Icons.fingerprint_rounded),
      'manual' => (l10n.timekeepingSourceManual, Icons.edit_note_rounded),
      'correction' => (l10n.timekeepingSourceCorrection, Icons.tune_rounded),
      'merged' => (l10n.timekeepingSourceMerged, Icons.merge_type_rounded),
      _ => (raw.trim(), Icons.info_outline_rounded),
    };
    return AppStatusChip(label: label, tone: StatusTone.neutral, icon: icon, dense: true);
  }
}

/// Danh sách đơn giải trình bổ sung công của giáo viên.
class TimekeepingCorrectionsList extends StatelessWidget {
  const TimekeepingCorrectionsList({super.key, required this.corrections, required this.lastUpdated});

  final List<TimekeepingCorrection> corrections;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    if (corrections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [AppEmptyState(title: l10n.timekeepingEmptyCorrections, icon: Icons.edit_calendar_outlined)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
      itemCount: corrections.length + (lastUpdated != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (lastUpdated != null && index == 0) return LastUpdatedLabel(time: lastUpdated);
        final item = corrections[lastUpdated != null ? index - 1 : index];
        final typeLabel = item.adjustmentType == 'MISSING_CHECK_OUT'
            ? l10n.timekeepingMissingCheckOut
            : l10n.timekeepingMissingCheckIn;
        final statusChip = _correctionChip(context, item.status);
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCardHeader(
                title: Text(
                  '${Formatters.date(item.workDate, locale)} · ${item.requestedTime}',
                  style: theme.textTheme.titleSmall,
                ),
                trailing: statusChip,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(typeLabel, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
              if (item.reason.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(item.reason, style: theme.textTheme.bodyMedium),
              ],
              if (item.reviewNote.isNotEmpty) ...[
                const Divider(height: AppSpacing.md),
                Text(
                  item.reviewNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static Widget _correctionChip(BuildContext context, String status) {
    final l10n = context.l10n;
    return switch (status) {
      'draft' => AppStatusChip(label: l10n.timekeepingStatusDraft, tone: StatusTone.neutral, dense: true),
      'expired' => AppStatusChip(label: l10n.timekeepingStatusExpired, tone: StatusTone.neutral, dense: true),
      'revoked' => AppStatusChip(label: l10n.timekeepingStatusRevoked, tone: StatusTone.danger, dense: true),
      _ => StatusPresentation.request(context, status).chip(dense: true),
    };
  }
}
