import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import 'hr_shared_widgets.dart';

/// Thẻ lớp học trong màn Phân công giáo viên (`HR02`) hỗ trợ chạm tên GV để mở hồ sơ an toàn (`HR03`).
class HrClassroomStaffingCard extends StatelessWidget {
  const HrClassroomStaffingCard({
    super.key,
    required this.item,
    required this.onAssignHomeroom,
    required this.onAssignStaff,
    required this.onTapStaff,
  });

  final ClassroomStaffingItem item;
  final VoidCallback onAssignHomeroom;
  final VoidCallback onAssignStaff;
  final ValueChanged<AssignedTeacherRef> onTapStaff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (quotaLabel, quotaTone) = switch (item.quotaStatus) {
      'shortage' => (l10n.hrOpsMissingTeachersChip(item.missingTeachers), StatusTone.danger),
      'off' => (l10n.hrOpsQuotaOff, StatusTone.neutral),
      'surplus' => (l10n.hrOpsQuotaSurplus, StatusTone.info),
      _ => (l10n.hrOpsQuotaSufficient, StatusTone.success),
    };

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
              l10n.hrOpsPresentTeachersRatio(item.presentTeachers, item.requiredTeachers),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: quotaLabel, tone: quotaTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (item.assigned.isEmpty)
            HrInfoLine(icon: Icons.person_outline, label: l10n.hrOpsAssignedTeachersLabel, value: l10n.hrOpsUnassigned)
          else
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final teacher in item.assigned)
                  ActionChip(
                    avatar: Icon(teacher.absent ? Icons.person_off_outlined : Icons.person_outline, size: 16),
                    label: Text(teacher.absent ? l10n.hrOpsAbsentSuffix(teacher.name) : teacher.name),
                    onPressed: () => onTapStaff(teacher),
                  ),
              ],
            ),
          if (item.replacements.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final repl in item.replacements)
                  ActionChip(
                    avatar: const Icon(Icons.swap_horiz_rounded, size: 16),
                    label: Text(l10n.hrOpsReplacedByShort(repl.name)),
                    onPressed: () => onTapStaff(repl),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: onAssignHomeroom,
                icon: const Icon(Icons.star_outline_rounded, size: 16),
                label: Text(l10n.hrOpsAssignHomeroomBtn),
              ),
              OutlinedButton.icon(
                onPressed: onAssignStaff,
                icon: const Icon(Icons.group_add_outlined, size: 16),
                label: Text(l10n.hrOpsAssignClassStaffBtn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Thẻ ca trực hỗ trợ (Bếp / Bảo vệ) trong màn Phân công (`HR02`).
class HrSupportDutyCard extends StatelessWidget {
  const HrSupportDutyCard({super.key, required this.duty, required this.onTap});

  final StaffShiftItem duty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          '${duty.name} (${duty.startTime}–${duty.endTime})',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${duty.employeeName} · ${HrHierarchyGuard.roleLabel(duty.role)}'
          '${duty.replacementName != null ? l10n.hrOpsDutyReplacedBy(duty.replacementName!) : ''}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: AppStatusChip(
          label: duty.uncovered ? l10n.hrOpsUncovered : l10n.hrOpsOnDuty,
          tone: duty.uncovered ? StatusTone.danger : StatusTone.success,
          dense: true,
        ),
      ),
    );
  }
}
