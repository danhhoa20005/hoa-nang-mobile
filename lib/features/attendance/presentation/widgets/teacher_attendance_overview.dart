import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';

/// Khối thống kê nhanh, thanh tiến độ và nút "Có mặt tất cả" trên màn hình điểm danh lớp.
class TeacherAttendanceOverview extends StatelessWidget {
  const TeacherAttendanceOverview({super.key, required this.state, required this.onMarkAllPresent});

  final TeacherAttendanceState state;
  final VoidCallback onMarkAllPresent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
    LucianMeterSegment seg(String label, int v, Color c, {bool rem = false}) =>
        LucianMeterSegment(label: label, value: v.toDouble(), valueText: '$v', color: c, isRemainder: rem);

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
        const SizedBox(height: AppSpacing.xs),
        LucianSegmentedMeter(
          title: l10n.attendanceProgressTitle,
          summaryText: l10n.attendanceProgressSummary(recorded, total),
          segments: [
            seg(l10n.statusPresent, present, semantic.success),
            if (late > 0) seg(l10n.statusLate, late, semantic.warning),
            seg(l10n.statusAbsent, absentAll, semantic.danger),
            seg(l10n.statusNotRecorded, state.unmarkedCount, Theme.of(context).colorScheme.outlineVariant, rem: true),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.attendanceMarkAllPresent,
            icon: Icons.done_all_rounded,
            variant: AppButtonVariant.tonal,
            expand: false,
            onPressed: state.unmarkedCount > 0 && !state.isSubmitting ? onMarkAllPresent : null,
          ),
        ),
      ],
    );
  }
}
