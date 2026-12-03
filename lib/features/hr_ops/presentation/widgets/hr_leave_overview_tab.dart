import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 2 của Tab 3 — Tổng hợp nghỉ phép & thiếu hụt phân công (CHỈ XEM với HR).
///
/// SECURITY: HR tuyệt đối không có nút duyệt/từ chối đơn nghỉ phép; chỉ Hiệu trưởng phê duyệt.
class HrLeaveOverviewTab extends StatelessWidget {
  const HrLeaveOverviewTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final overview = state.leaveOverview;
    final requests = state.leaveRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: 'Hiệu trưởng phê duyệt đơn nghỉ phép',
          message:
              'HR theo dõi tổng hợp ngày nghỉ và ảnh hưởng thiếu giáo viên/ca trực để sắp xếp người thay thế kịp thời.',
        ),
        const SizedBox(height: AppSpacing.sm),
        if (overview != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: 'Thiếu GV',
                value: '${overview.missingTeacherTotal}',
                accentColor: overview.missingTeacherTotal > 0 ? sem.danger : sem.success,
              ),
              HnStatItem(
                label: 'Ca trống',
                value: '${overview.uncoveredShifts.length}',
                accentColor: overview.uncoveredShifts.isNotEmpty ? sem.warning : sem.success,
              ),
              HnStatItem(label: 'Đơn nghỉ', value: '${requests.length}', accentColor: sem.info),
            ],
          ),
          if (overview.shortageClassroomNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: 'Lớp thiếu giáo viên ngày ${Formatters.dateKeyDisplay(overview.date)}',
              message: overview.shortageClassroomNames.join(', '),
            ),
          ],
          if (overview.uncoveredShifts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: 'Ca trực chưa có người thay',
              message: overview.uncoveredShifts.map((s) => '${s.shiftName} (${s.employeeName})').join(', '),
            ),
          ],
        ],
        const AppSectionHeader(title: 'Danh sách đơn nghỉ phép', topPadding: AppSpacing.md),
        if (requests.isEmpty)
          const AppEmptyState(
            title: 'Chưa có đơn nghỉ phép trong năm',
            message: 'Các đơn nghỉ phép nhân sự sẽ hiển thị tại đây ở chế độ theo dõi.',
            icon: Icons.event_note_outlined,
          )
        else
          for (final req in requests) ...[
            _LeaveReadOnlyCard(
              employeeName: req.employeeName,
              employeeCode: req.employeeCode,
              leaveType: req.leaveType,
              startDate: req.startDate,
              endDate: req.endDate,
              totalDays: req.totalDays,
              reason: req.reason,
              status: req.status,
              approvedByName: req.approvedByName,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        if (overview != null && overview.employees.any((e) => e.approvedDays > 0 || e.pendingDays > 0)) ...[
          AppSectionHeader(title: 'Tổng ngày nghỉ năm ${overview.year}', topPadding: AppSpacing.md),
          for (final emp in overview.employees.where((e) => e.approvedDays > 0 || e.pendingDays > 0)) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(emp.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  '${emp.employeeCode} · ${HrHierarchyGuard.roleLabel(emp.payrollRole)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: 'Duyệt ${emp.approvedDays}d · Chờ ${emp.pendingDays}d',
                  tone: emp.pendingDays > 0 ? StatusTone.warning : StatusTone.info,
                  dense: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ],
    );
  }
}

class _LeaveReadOnlyCard extends StatelessWidget {
  const _LeaveReadOnlyCard({
    required this.employeeName,
    required this.employeeCode,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    required this.approvedByName,
  });

  final String employeeName;
  final String employeeCode;
  final String leaveType;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalDays;
  final String reason;
  final String status;
  final String approvedByName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.leaveStatus(status);
    final daysStr = totalDays == totalDays.roundToDouble() ? '${totalDays.round()}' : '$totalDays';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '$employeeCode · ${HrStatusDisplay.leaveTypeLabel(leaveType)} · $daysStr ngày',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${Formatters.date(startDate)} → ${Formatters.date(endDate)}',
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (reason.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('Lý do: $reason', style: theme.textTheme.bodySmall),
          ],
          if (approvedByName.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Người xử lý: $approvedByName',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
