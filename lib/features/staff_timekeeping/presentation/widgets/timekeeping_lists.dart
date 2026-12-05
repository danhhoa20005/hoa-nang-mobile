import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';

/// Danh sách bản ghi chấm công theo ngày của nhân sự.
class TimekeepingRecordsList extends StatelessWidget {
  const TimekeepingRecordsList({super.key, required this.records, required this.lastUpdated, this.onRecordTap});

  final List<TimekeepingRecord> records;
  final DateTime? lastUpdated;
  final ValueChanged<TimekeepingRecord>? onRecordTap;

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
        return _RecordCard(record: rec, locale: locale, onTap: onRecordTap == null ? null : () => onRecordTap!(rec));
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.locale, this.onTap});

  final TimekeepingRecord record;
  final String locale;
  final VoidCallback? onTap;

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
      onTap: onTap,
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

/// Danh sách đơn điều chỉnh / bù công kèm vòng đời nháp, gửi duyệt, sửa và hủy (STT 78).
class TimekeepingCorrectionsList extends StatelessWidget {
  const TimekeepingCorrectionsList({
    super.key,
    this.corrections = const [],
    this.adjustments = const [],
    this.records = const [],
    required this.lastUpdated,
    this.canSubmitCorrection = true,
    this.busy = false,
    this.onEdit,
    this.onSubmitDraft,
    this.onCancel,
  });

  final List<TimekeepingCorrection> corrections;
  final List<AttendanceAdjustmentItem> adjustments;
  final List<TimekeepingRecord> records;
  final DateTime? lastUpdated;
  final bool canSubmitCorrection;
  final bool busy;
  final ValueChanged<AttendanceAdjustmentItem>? onEdit;
  final ValueChanged<AttendanceAdjustmentItem>? onSubmitDraft;
  final ValueChanged<AttendanceAdjustmentItem>? onCancel;

  List<AttendanceAdjustmentItem> _effectiveItems() {
    if (adjustments.isNotEmpty) return adjustments;
    return corrections.map(AttendanceAdjustmentItem.fromCorrection).toList(growable: false);
  }

  String _oldRecordedTime(AttendanceAdjustmentItem item, String notAvailable, String locale) {
    final workDate = item.workDate;
    if (workDate == null) return notAvailable;
    final targetKey = SchoolTime.dateKey(workDate);
    for (final rec in records) {
      if (rec.workDate != null && SchoolTime.dateKey(rec.workDate!) == targetKey) {
        final rawTime = item.adjustmentType == 'MISSING_CHECK_OUT' ? rec.checkOutTime : rec.checkInTime;
        return rawTime == null ? notAvailable : Formatters.time(rawTime, locale);
      }
    }
    return notAvailable;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final items = _effectiveItems();

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [
          AppSectionHeader(title: l10n.rdTkAdjSectionTitle, topPadding: 0),
          AppEmptyState(title: l10n.timekeepingEmptyCorrections, icon: Icons.edit_calendar_outlined),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
      children: [
        if (lastUpdated != null) ...[LastUpdatedLabel(time: lastUpdated), const SizedBox(height: AppSpacing.xs)],
        AppSectionHeader(title: l10n.rdTkAdjSectionTitle, topPadding: 0),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _AdjustmentCard(
              item: item,
              oldTime: _oldRecordedTime(item, l10n.commonNotAvailable, locale),
              locale: locale,
              canMutate: canSubmitCorrection && !item.isTerminal,
              busy: busy,
              onEdit: onEdit == null ? null : () => onEdit!(item),
              onSubmitDraft: onSubmitDraft == null ? null : () => onSubmitDraft!(item),
              onCancel: onCancel == null ? null : () => onCancel!(item),
              theme: theme,
            ),
          ),
      ],
    );
  }
}

class _AdjustmentCard extends StatelessWidget {
  const _AdjustmentCard({
    required this.item,
    required this.oldTime,
    required this.locale,
    required this.canMutate,
    required this.busy,
    required this.theme,
    this.onEdit,
    this.onSubmitDraft,
    this.onCancel,
  });

  final AttendanceAdjustmentItem item;
  final String oldTime;
  final String locale;
  final bool canMutate;
  final bool busy;
  final ThemeData theme;
  final VoidCallback? onEdit;
  final VoidCallback? onSubmitDraft;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typeLabel = item.adjustmentType == 'MISSING_CHECK_OUT'
        ? l10n.timekeepingMissingCheckOut
        : l10n.timekeepingMissingCheckIn;
    final proposedTime = item.requestedDayOffset == 1 ? '${item.requestedTime} (+1)' : item.requestedTime;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('${Formatters.date(item.workDate, locale)} · $proposedTime', style: theme.textTheme.titleSmall),
            trailing: _adjustmentStatusChip(context, item.normalizedStatus),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(typeLabel, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.rdTkAdjCompare(oldTime, proposedTime),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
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
          if (item.cancelReason.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(
              '${l10n.rdTkAdjCancelReasonLabel}: ${item.cancelReason}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (canMutate) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (item.canSubmit && onSubmitDraft != null)
                  AppButton(
                    label: l10n.rdTkAdjSubmitBtn,
                    icon: Icons.send_outlined,
                    expand: false,
                    onPressed: busy ? null : onSubmitDraft,
                  ),
                if (item.canEdit && onEdit != null)
                  AppButton(
                    label: l10n.rdTkAdjEditBtn,
                    icon: Icons.edit_outlined,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: busy ? null : onEdit,
                  ),
                if (item.canCancel && onCancel != null)
                  AppButton(
                    label: l10n.rdTkAdjCancelBtn,
                    icon: Icons.cancel_outlined,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: busy ? null : onCancel,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static Widget _adjustmentStatusChip(BuildContext context, String normalizedStatus) {
    final l10n = context.l10n;
    return switch (normalizedStatus) {
      'DRAFT' => AppStatusChip(
        label: l10n.rdTkAdjStatusDraft,
        tone: StatusTone.neutral,
        icon: Icons.edit_note_rounded,
        dense: true,
      ),
      'EXPIRED' => AppStatusChip(label: l10n.timekeepingStatusExpired, tone: StatusTone.neutral, dense: true),
      'REVOKED' => AppStatusChip(label: l10n.timekeepingStatusRevoked, tone: StatusTone.danger, dense: true),
      _ => StatusPresentation.request(context, normalizedStatus.toLowerCase()).chip(dense: true),
    };
  }
}
