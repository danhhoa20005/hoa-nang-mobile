import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_row.dart';

/// Thẻ điểm danh cho một học sinh: 4 nút trạng thái (chữ + icon), ghi chú, và
/// phản hồi lỗi riêng từng dòng (khi lưu một phần thất bại hoặc timeout).
class TeacherAttendanceRowCard extends StatelessWidget {
  const TeacherAttendanceRowCard({
    super.key,
    required this.row,
    required this.enabled,
    required this.onStatusSelected,
    required this.onEditNote,
    this.rowResult,
  });

  final AttendanceRow row;
  final bool enabled;
  final ValueChanged<AttendanceStatus> onStatusSelected;
  final VoidCallback onEditNote;
  final RowSaveResult? rowResult;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtitleParts = [
      if (row.student.studentCode.isNotEmpty) row.student.studentCode,
      if (row.record?.checkInTime != null) '${l10n.attendanceCheckIn}: ${Formatters.time(row.record!.checkInTime)}',
    ];
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(row: row, subtitle: subtitleParts.join(' · '), enabled: enabled, onEditNote: onEditNote),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final status in AttendanceStatus.values)
                _StatusOption(
                  studentName: row.student.fullName,
                  status: status,
                  selected: row.draftStatus == status,
                  enabled: enabled,
                  onTap: () => onStatusSelected(status),
                ),
            ],
          ),
          if (row.draftNote.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sticky_note_2_outlined, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    row.draftNote.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
          if (rowResult != null && !rowResult!.isOk) ...[
            const SizedBox(height: AppSpacing.xs),
            _RowResultBanner(result: rowResult!),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.row, required this.subtitle, required this.enabled, required this.onEditNote});

  final AttendanceRow row;
  final String subtitle;
  final bool enabled;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasNote = row.draftNote.trim().isNotEmpty;
    return Row(
      children: [
        AppAvatar(name: row.student.fullName, size: AppSizes.avatarSm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.student.fullName,
                style: theme.textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (row.isDirty) ...[
          const SizedBox(width: AppSpacing.xxs),
          AppStatusChip(
            label: l10n.attendanceUnsavedTag,
            tone: StatusTone.warning,
            icon: Icons.edit_outlined,
            dense: true,
          ),
        ],
        IconButton(
          tooltip: hasNote ? l10n.attendanceEditNote : l10n.attendanceAddNote,
          onPressed: enabled ? onEditNote : null,
          icon: Icon(
            hasNote ? Icons.sticky_note_2_rounded : Icons.note_add_outlined,
            color: hasNote ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Nút chọn 1 trong 4 trạng thái điểm danh: luôn có icon + nhãn chữ + touch ≥ 48dp.
class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.studentName,
    required this.status,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String studentName;
  final AttendanceStatus status;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final presentation = StatusPresentation.attendance(context, status.apiValue);
    final (toneBg, toneFg) = AppStatusChip.toneColors(context, presentation.tone);
    final bg = selected ? toneBg : theme.colorScheme.surface;
    final fg = selected ? toneFg : theme.colorScheme.onSurfaceVariant;
    final border = selected ? toneFg : theme.colorScheme.outlineVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: '$studentName, ${presentation.label}',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.input,
          side: BorderSide(color: border, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: AppRadius.input,
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(presentation.icon, size: AppSizes.iconSm, color: fg),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    presentation.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RowResultBanner extends StatelessWidget {
  const _RowResultBanner({required this.result});

  final RowSaveResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final (bg, fg, icon, text) = switch (result.status) {
      RowSaveStatus.unknown => (
        semantic.warningContainer,
        semantic.warning,
        Icons.help_outline_rounded,
        l10n.attendanceRowUnknown,
      ),
      RowSaveStatus.alreadyExists => (
        semantic.infoContainer,
        semantic.info,
        Icons.info_outline_rounded,
        l10n.attendanceRowAlreadyExists,
      ),
      RowSaveStatus.failed => (
        semantic.dangerContainer,
        semantic.danger,
        Icons.error_outline_rounded,
        result.failure == null ? l10n.attendanceRowFailed : failureMessage(l10n, result.failure!),
      ),
      RowSaveStatus.saved => (semantic.successContainer, semantic.success, Icons.check_circle_outline, ''),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSizes.iconSm, color: fg),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}
