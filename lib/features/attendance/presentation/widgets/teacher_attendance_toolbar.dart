import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';

/// Thanh thống kê nhanh theo bản nháp và nút "Có mặt tất cả" cho các bé chưa chọn.
class TeacherAttendanceToolbar extends StatelessWidget {
  const TeacherAttendanceToolbar({super.key, required this.state});

  final TeacherAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherAttendanceBloc>();
    var present = 0, late = 0, absent = 0, permission = 0;
    for (final row in state.rows) {
      switch (row.draftStatus) {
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xxs,
            children: [
              _tallyChip(context, 'present', present),
              _tallyChip(context, 'late', late),
              _tallyChip(context, 'absent', absent),
              _tallyChip(context, 'absent_permission', permission),
              if (state.unmarkedCount > 0) _tallyChip(context, null, state.unmarkedCount),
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
              onPressed: state.unmarkedCount > 0 && !state.isSubmitting
                  ? () => bloc.add(const TeacherAttendanceAllPresentMarked())
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tallyChip(BuildContext context, String? rawStatus, int count) {
    final p = StatusPresentation.attendance(context, rawStatus);
    return AppStatusChip(label: '${p.label}: $count', tone: p.tone, icon: p.icon, dense: true);
  }
}
