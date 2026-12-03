import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';
import 'hr_shared_widgets.dart';
import 'hr_shift_replacement_sheets.dart';

/// Phân đoạn 2 của Tab 2 — Ca trực (Bếp / Bảo vệ) và Phân công dạy thay dạng **Lucian #044** accordion.
class HrShiftsReplacementsTab extends StatelessWidget {
  const HrShiftsReplacementsTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final sem = context.semantic;
    final overview = state.overview;
    final shifts = overview?.shifts ?? const <StaffShiftItem>[];
    final replacements = overview?.replacements ?? const <StaffReplacementItem>[];
    final uncoveredCount = shifts.where((s) => s.uncovered).length;
    final busy = state.submitStatus == SubmitStatus.submitting;
    final dateKey = SchoolTime.dateKey(state.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Ca trực', value: '${shifts.length}', accentColor: Theme.of(context).colorScheme.primary),
            HnStatItem(
              label: 'Chưa phủ',
              value: '$uncoveredCount',
              accentColor: uncoveredCount > 0 ? sem.danger : sem.success,
            ),
            HnStatItem(label: 'Thay thế', value: '${replacements.length}', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Tạo ca trực',
                icon: Icons.add_alarm_outlined,
                loading: busy,
                onPressed: () => _openCreateShift(context, bloc, dateKey),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: 'Phân dạy thay',
                icon: Icons.swap_horiz_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => _openCreateReplacement(context, bloc, dateKey),
              ),
            ),
          ],
        ),
        const AppSectionHeader(title: 'Ca trực đang hiệu lực (Bếp / Bảo vệ)'),
        if (shifts.isEmpty)
          const AppEmptyState(
            icon: Icons.schedule_outlined,
            title: 'Chưa có ca trực trong ngày',
            message: 'Bấm Tạo ca trực để phân ca cho nhân viên bếp hoặc bảo vệ.',
          )
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final shift in shifts)
                LucianAccordionItem(
                  title: '${shift.name} · ${shift.startTime}–${shift.endTime}',
                  subtitle: '${shift.employeeName} (${HrHierarchyGuard.roleLabel(shift.role)})',
                  trailingBadge: AppStatusChip(
                    label: shift.uncovered ? 'Chưa phủ' : 'Đang trực',
                    tone: shift.uncovered ? StatusTone.danger : StatusTone.success,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HrInfoLine(
                        icon: Icons.date_range_outlined,
                        label: 'Hiệu lực',
                        value:
                            '${Formatters.dateKeyDisplay(shift.validFrom)} → '
                            '${Formatters.dateKeyDisplay(shift.validUntil)}',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: () => _confirmCancelShift(context, bloc, shift),
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Kết thúc ca trực'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const AppSectionHeader(title: 'Phân công dạy thay / thay ca'),
        if (replacements.isEmpty)
          const AppEmptyState(icon: Icons.swap_horiz_rounded, title: 'Chưa có phân công thay thế trong ngày')
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final rep in replacements)
                LucianAccordionItem(
                  title: rep.kind == 'classroom' ? 'Lớp ${rep.classroomName}' : 'Ca ${rep.shiftName}',
                  subtitle: '${rep.replacementEmployeeName} thay ${rep.absentEmployeeName}',
                  trailingBadge: AppStatusChip(
                    label: rep.kind == 'classroom' ? 'Dạy thay' : 'Thay ca',
                    tone: StatusTone.info,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HrInfoLine(icon: Icons.event_outlined, label: 'Ngày', value: Formatters.dateKeyDisplay(rep.date)),
                      HrInfoLine(icon: Icons.person_off_outlined, label: 'Người vắng', value: rep.absentEmployeeName),
                      HrInfoLine(icon: Icons.person_outline, label: 'Người thay', value: rep.replacementEmployeeName),
                      if (rep.note.isNotEmpty) HrInfoLine(icon: Icons.notes_rounded, label: 'Ghi chú', value: rep.note),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: () => _confirmCancelReplacement(context, bloc, rep),
                        icon: const Icon(Icons.delete_outline_rounded, size: 16),
                        label: const Text('Hủy phân công'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _openCreateShift(BuildContext context, HrStaffingBloc bloc, String dateKey) async {
    final shiftEligible = state.activeEmployees
        .where((e) => e.payrollRole == 'chef' || e.payrollRole == 'guard')
        .toList(growable: false);
    final res = await showHrCreateShiftSheet(context, employees: shiftEligible, defaultDate: dateKey);
    if (res != null && context.mounted) {
      bloc.add(
        HrShiftCreated(
          employeeId: res.employeeId,
          name: res.name,
          startTime: res.startTime,
          endTime: res.endTime,
          weekdays: res.weekdays,
          validFrom: res.validFrom,
          validUntil: res.validUntil,
        ),
      );
    }
  }

  Future<void> _openCreateReplacement(BuildContext context, HrStaffingBloc bloc, String dateKey) async {
    final res = await showHrCreateReplacementSheet(
      context,
      date: dateKey,
      employees: state.activeEmployees,
      classrooms: state.overview?.classrooms ?? const [],
      shifts: state.overview?.shifts ?? const [],
    );
    if (res != null && context.mounted) {
      bloc.add(
        HrReplacementCreated(
          date: dateKey,
          kind: res.kind,
          absentEmployeeId: res.absentEmployeeId,
          replacementEmployeeId: res.replacementEmployeeId,
          classroomId: res.classroomId,
          shiftId: res.shiftId,
          note: res.note,
        ),
      );
    }
  }

  Future<void> _confirmCancelShift(BuildContext context, HrStaffingBloc bloc, StaffShiftItem shift) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Kết thúc ca trực?',
      message: 'Hủy ca "${shift.name}" (${shift.startTime}–${shift.endTime}) của ${shift.employeeName}?',
      confirmLabel: 'Kết thúc ca',
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(HrShiftCancelled(shift.id));
  }

  Future<void> _confirmCancelReplacement(BuildContext context, HrStaffingBloc bloc, StaffReplacementItem rep) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Hủy phân công thay thế?',
      message: 'Hủy phân công ${rep.replacementEmployeeName} thay cho ${rep.absentEmployeeName} ngày ${rep.date}?',
      confirmLabel: 'Hủy phân công',
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(HrReplacementCancelled(rep.id));
  }
}
