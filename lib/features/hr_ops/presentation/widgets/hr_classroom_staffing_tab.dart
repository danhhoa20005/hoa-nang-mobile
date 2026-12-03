import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';
import 'hr_classroom_assign_sheets.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 2 — Danh sách lớp học, định biên giáo viên, gán GVCN & phân công GV lớp.
class HrClassroomStaffingTab extends StatelessWidget {
  const HrClassroomStaffingTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final overview = state.overview;
    final items = overview?.classrooms ?? const <ClassroomStaffingItem>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDateSelector(date: state.date, onChanged: (d) => bloc.add(HrStaffingDateChanged(d))),
        const SizedBox(height: AppSpacing.sm),
        if (overview != null)
          HnStatStrip(
            items: [
              HnStatItem(
                label: 'Tổng số lớp',
                value: '${overview.totalClassrooms}',
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              HnStatItem(
                label: 'Thiếu GV',
                value: '${overview.missingTeacherTotal}',
                accentColor: overview.missingTeacherTotal > 0 ? context.semantic.danger : context.semantic.success,
              ),
              HnStatItem(
                label: 'Dạy thay',
                value: '${overview.activeReplacements}',
                accentColor: context.semantic.info,
              ),
            ],
          ),
        const AppSectionHeader(title: 'Phân công giáo viên theo lớp'),
        if (items.isEmpty)
          const AppEmptyState(icon: Icons.school_outlined, title: 'Chưa có lớp học đang hoạt động')
        else
          for (final cls in items) ...[
            _ClassroomStaffingCard(
              item: cls,
              onAssignHomeroom: () => _openHomeroom(context, bloc, cls),
              onAssignStaff: () => _openClassroomStaff(context, bloc, cls),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openHomeroom(BuildContext context, HrStaffingBloc bloc, ClassroomStaffingItem cls) async {
    final result = await showHrAssignHomeroomSheet(context, classroom: cls, candidates: state.teacherCandidates);
    if (result != null && context.mounted) {
      bloc.add(HrHomeroomAssigned(classroomId: cls.id, teacherId: result.teacherId));
    }
  }

  Future<void> _openClassroomStaff(BuildContext context, HrStaffingBloc bloc, ClassroomStaffingItem cls) async {
    final result = await showHrAssignClassroomStaffSheet(context, classroom: cls, candidates: state.teacherCandidates);
    if (result != null && context.mounted) {
      bloc.add(
        HrClassroomStaffAssigned(
          classroomId: cls.id,
          homeroomTeacherId: result.homeroomTeacherId,
          supportTeacherIds: result.supportTeacherIds,
          requiredTeachers: result.requiredTeachers,
          teachingWeekdays: result.teachingWeekdays,
        ),
      );
    }
  }
}

class _ClassroomStaffingCard extends StatelessWidget {
  const _ClassroomStaffingCard({required this.item, required this.onAssignHomeroom, required this.onAssignStaff});

  final ClassroomStaffingItem item;
  final VoidCallback onAssignHomeroom;
  final VoidCallback onAssignStaff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (quotaLabel, quotaTone) = switch (item.quotaStatus) {
      'shortage' => ('Thiếu ${item.missingTeachers} GV', StatusTone.danger),
      'off' => ('Ngày nghỉ lớp', StatusTone.neutral),
      'surplus' => ('Dư định biên', StatusTone.info),
      _ => ('Đủ định biên', StatusTone.success),
    };
    final assignedNames = item.assigned.map((t) => t.absent ? '${t.name} (vắng)' : t.name).join(', ');
    final replNames = item.replacements.map((t) => t.name).join(', ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              '${item.name} (${item.schoolYear})',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              'Hiện diện ${item.presentTeachers}/${item.requiredTeachers} GV',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: quotaLabel, tone: quotaTone, dense: true),
          ),
          HrInfoLine(
            icon: Icons.person_outline,
            label: 'GV phân công',
            value: assignedNames.isEmpty ? 'Chưa phân công' : assignedNames,
          ),
          if (replNames.isNotEmpty) HrInfoLine(icon: Icons.swap_horiz_rounded, label: 'GV dạy thay', value: replNames),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: onAssignHomeroom,
                icon: const Icon(Icons.star_outline_rounded, size: 16),
                label: const Text('Gán GV chủ nhiệm'),
              ),
              OutlinedButton.icon(
                onPressed: onAssignStaff,
                icon: const Icon(Icons.group_add_outlined, size: 16),
                label: const Text('Phân công GV lớp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
