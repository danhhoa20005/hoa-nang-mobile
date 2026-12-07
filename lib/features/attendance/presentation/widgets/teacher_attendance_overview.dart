import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';

/// Khối thống kê nhanh, thanh tiến độ gọn, tìm kiếm, bộ lọc và chọn nhanh "Có mặt" trên màn điểm danh lớp.
class TeacherAttendanceOverview extends StatelessWidget {
  const TeacherAttendanceOverview({
    super.key,
    required this.state,
    required this.onMarkAllPresent,
    required this.onUndoBulkDraft,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  final TeacherAttendanceState state;
  final VoidCallback onMarkAllPresent;
  final VoidCallback onUndoBulkDraft;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<TeacherAttendanceFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    var present = 0;
    var late = 0;
    var absent = 0;
    var permission = 0;
    for (final r in state.rows) {
      switch (r.draftStatus) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.absentPermission:
          permission++;
        case null:
          break;
      }
    }
    final total = state.rows.length;
    final absentAll = absent + permission;
    final recorded = total - state.unmarkedCount;
    final progress = total == 0 ? 0.0 : (recorded / total).clamp(0.0, 1.0);
    final hasUndo = state.bulkUndoSnapshot != null && state.bulkUndoSnapshot!.isNotEmpty;

    final filterSpecs = <(TeacherAttendanceFilter, String, int?)>[
      (TeacherAttendanceFilter.all, l10n.classroomsFilterAll, total),
      (TeacherAttendanceFilter.unmarked, l10n.ptUpAttFilterUnmarked(state.unmarkedCount), null),
      (TeacherAttendanceFilter.present, l10n.statusPresent, present),
      (TeacherAttendanceFilter.late, l10n.statusLate, late),
      (TeacherAttendanceFilter.absent, l10n.statusAbsent, absent),
      (TeacherAttendanceFilter.absentPermission, l10n.statusAbsentPermission, permission),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.attendanceHeadcount, value: '$total'),
            HnStatItem(label: l10n.statusPresent, value: '${present + late}', accentColor: semantic.success),
            HnStatItem(label: l10n.statusAbsent, value: '$absentAll', accentColor: semantic.danger),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                  valueColor: AlwaysStoppedAnimation<Color>(semantic.success),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.attendanceProgressSummary(recorded, total),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppButton(
              label: l10n.ptUpAttMarkUnmarkedPresent(state.unmarkedCount),
              icon: Icons.done_all_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: state.unmarkedCount > 0 && !state.isSubmitting ? onMarkAllPresent : null,
            ),
            if (hasUndo)
              AppButton(
                label: l10n.ptUpAttUndoBulkDraft,
                icon: Icons.undo_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: !state.isSubmitting ? onUndoBulkDraft : null,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AppSearchBar(hint: l10n.ptUpAttSearchHint, onChanged: onSearchChanged),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < filterSpecs.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                AppFilterChip(
                  label: filterSpecs[i].$2,
                  count: filterSpecs[i].$3,
                  selected: state.filter == filterSpecs[i].$1,
                  onSelected: (_) => onFilterChanged(filterSpecs[i].$1),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
