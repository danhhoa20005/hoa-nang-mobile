import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import 'hr_shared_widgets.dart';
import 'hr_shift_replacement_sheets.dart';

/// Mở bottom sheet theo dõi toàn bộ thiếu nhân sự đứng lớp & ca trực (`HR09`)
/// kèm lối tắt điều động thay thế trực tiếp (`POST /hr/staffing/replacements`).
Future<void> showHrShortageSheet(
  BuildContext context, {
  required String dateKey,
  StaffingOverview? overview,
  LeaveOverviewReport? leaveOverview,
  List<HrEmployee> employees = const [],
  ValueChanged<ReplacementCreateDraft>? onCreateReplacement,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrShortageSheet(
      dateKey: dateKey,
      overview: overview,
      leaveOverview: leaveOverview,
      employees: employees,
      onCreateReplacement: onCreateReplacement,
    ),
  );
}

class _HrShortageSheet extends StatelessWidget {
  const _HrShortageSheet({
    required this.dateKey,
    this.overview,
    this.leaveOverview,
    required this.employees,
    this.onCreateReplacement,
  });

  final String dateKey;
  final StaffingOverview? overview;
  final LeaveOverviewReport? leaveOverview;
  final List<HrEmployee> employees;
  final ValueChanged<ReplacementCreateDraft>? onCreateReplacement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortageClasses =
        (overview?.classrooms ?? const <ClassroomStaffingItem>[]).where((c) => c.hasShortage).toList(growable: false)
          ..sort((a, b) => b.missingTeachers.compareTo(a.missingTeachers));
    final uncoveredDuties = (overview?.duties ?? const <StaffShiftItem>[])
        .where((d) => d.uncovered)
        .toList(growable: false);
    final leaveClasses = leaveOverview?.shortageClassroomNames ?? const <String>[];
    final leaveShifts = leaveOverview?.uncoveredShifts ?? const <UncoveredShiftImpact>[];
    final hasAnyShortage =
        shortageClasses.isNotEmpty || uncoveredDuties.isNotEmpty || leaveClasses.isNotEmpty || leaveShifts.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(
              'Thiếu nhân sự · ${Formatters.dateKeyDisplay(dateKey)}',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              'Rà soát lớp thiếu giáo viên, ca trực chưa phủ và điều động người thay kịp thời.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: hasAnyShortage ? 'Cần điều động' : 'Đủ nhân sự',
              tone: hasAnyShortage ? StatusTone.danger : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!hasAnyShortage)
            const AppEmptyState(
              icon: Icons.verified_outlined,
              title: 'Đủ giáo viên đứng lớp và ca trực',
              message: 'Hiện không ghi nhận lớp thiếu định biên hoặc ca trực bếp/bảo vệ bị trống.',
            )
          else ...[
            if (shortageClasses.isNotEmpty) ...[
              const AppSectionHeader(title: 'Lớp thiếu giáo viên', topPadding: AppSpacing.xs),
              for (final cls in shortageClasses) ...[
                _ShortageClassroomCard(
                  classroom: cls,
                  canAssign: onCreateReplacement != null && employees.length >= 2,
                  onAssignReplacement: () => _openReplacement(
                    context,
                    kind: 'classroom',
                    classroomId: cls.id,
                    absentEmployeeId: cls.assigned.where((a) => a.absent).map((a) => a.employeeId).firstOrNull,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            if (uncoveredDuties.isNotEmpty) ...[
              const AppSectionHeader(title: 'Ca trực hỗ trợ chưa phủ (Bếp / Bảo vệ)', topPadding: AppSpacing.xs),
              for (final duty in uncoveredDuties) ...[
                _UncoveredDutyCard(
                  duty: duty,
                  canAssign: onCreateReplacement != null && employees.length >= 2,
                  onAssignReplacement: () =>
                      _openReplacement(context, kind: 'shift', shiftId: duty.id, absentEmployeeId: duty.employeeId),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            if (leaveClasses.isNotEmpty || leaveShifts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              LucianInlineAlert(
                tone: LucianAlertTone.warning,
                icon: Icons.event_busy_outlined,
                title: 'Ảnh hưởng từ nghỉ phép hôm nay',
                message: [
                  if (leaveClasses.isNotEmpty) 'Lớp thiếu GV: ${leaveClasses.join(', ')}',
                  if (leaveShifts.isNotEmpty)
                    'Ca trực trống: ${leaveShifts.map((s) => '${s.shiftName} (${s.employeeName})').join(', ')}',
                ].join('\n'),
              ),
            ],
            if (onCreateReplacement != null && employees.length >= 2) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Điều động thay thế',
                icon: Icons.swap_horiz_rounded,
                onPressed: () => _openReplacement(context, kind: shortageClasses.isNotEmpty ? 'classroom' : 'shift'),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _openReplacement(
    BuildContext context, {
    required String kind,
    String? classroomId,
    String? shiftId,
    String? absentEmployeeId,
  }) async {
    final callback = onCreateReplacement;
    if (callback == null) return;
    final draft = await showHrCreateReplacementSheet(
      context,
      date: dateKey,
      employees: employees,
      classrooms: overview?.classrooms ?? const [],
      shifts: overview?.shifts.isNotEmpty == true ? overview!.shifts : (overview?.duties ?? const []),
      initialKind: kind,
      initialClassroomId: classroomId,
      initialShiftId: shiftId,
      initialAbsentEmployeeId: absentEmployeeId,
    );
    if (draft != null && context.mounted) {
      callback(draft);
      Navigator.of(context).pop();
    }
  }
}

class _ShortageClassroomCard extends StatelessWidget {
  const _ShortageClassroomCard({required this.classroom, required this.canAssign, required this.onAssignReplacement});

  final ClassroomStaffingItem classroom;
  final bool canAssign;
  final VoidCallback onAssignReplacement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final absentNames = classroom.assigned.where((t) => t.absent).map((t) => t.name).join(', ');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(classroom.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              'Hiện diện ${classroom.presentTeachers}/${classroom.requiredTeachers} GV',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: 'Thiếu ${classroom.missingTeachers} GV',
              tone: StatusTone.danger,
              dense: true,
            ),
          ),
          if (absentNames.isNotEmpty) HrInfoLine(icon: Icons.person_off_outlined, label: 'GV vắng', value: absentNames),
          if (canAssign) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: onAssignReplacement,
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: const Text('Điều động thay thế'),
            ),
          ],
        ],
      ),
    );
  }
}

class _UncoveredDutyCard extends StatelessWidget {
  const _UncoveredDutyCard({required this.duty, required this.canAssign, required this.onAssignReplacement});

  final StaffShiftItem duty;
  final bool canAssign;
  final VoidCallback onAssignReplacement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              '${duty.name} (${duty.startTime}–${duty.endTime})',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              '${duty.employeeName} · ${HrHierarchyGuard.roleLabel(duty.role)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: const AppStatusChip(label: 'Chưa phủ', tone: StatusTone.danger, dense: true),
          ),
          if (canAssign) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: onAssignReplacement,
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: const Text('Điều động thay thế'),
            ),
          ],
        ],
      ),
    );
  }
}
