import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import 'hr_internal_sheets.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 2 của Tab 4 — Phát hành bảng công tháng & Gửi thông báo nội bộ.
class HrInternalCommsTab extends StatelessWidget {
  const HrInternalCommsTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final overview = state.internalOverview;
    final timesheets = overview?.timesheets ?? const <HrMonthlyTimesheet>[];
    final announcements = overview?.announcements ?? const <HrInternalAnnouncement>[];
    final activeStaff = overview?.activeEmployees ?? const <HrActiveStaffRef>[];
    final busy = state.submitStatus == SubmitStatus.submitting;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: 'Quy tắc truyền thông nội bộ HR',
          message:
              'HR gửi thông báo mức Bình thường (Thông báo chung, Lịch họp, Ca làm). Thông báo Chỉ đạo và mức Khẩn cấp dành riêng cho Ban Giám hiệu.',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Phát hành bảng công',
                icon: Icons.assignment_turned_in_outlined,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => _openPublishTimesheet(context, bloc, activeStaff),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: 'Gửi thông báo',
                icon: Icons.send_outlined,
                loading: busy,
                onPressed: () => _openSendAnnouncement(context, bloc),
              ),
            ),
          ],
        ),
        const AppSectionHeader(title: 'Bảng công tháng đã phát hành', topPadding: AppSpacing.md),
        if (timesheets.isEmpty)
          const AppEmptyState(
            title: 'Chưa có bảng công nào được phát hành',
            message: 'Phát hành bảng công các tháng đã kết thúc để nhân sự đối chiếu và xác nhận.',
            icon: Icons.fact_check_outlined,
          )
        else
          for (final sheet in timesheets) ...[_TimesheetCard(sheet: sheet), const SizedBox(height: AppSpacing.xs)],
        const AppSectionHeader(title: 'Thông báo nội bộ đã gửi', topPadding: AppSpacing.md),
        if (announcements.isEmpty)
          const AppEmptyState(
            title: 'Chưa có thông báo nội bộ nào',
            message: 'Bấm Gửi thông báo để thông tin tới nhân sự các bộ phận.',
            icon: Icons.campaign_outlined,
          )
        else
          for (final ann in announcements) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text(ann.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      '${HrAnnouncementGuard.categoryLabel(ann.category)} · ${ann.recipientCount} người nhận · '
                      '${Formatters.dateTime(ann.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: AppStatusChip(
                      label: HrAnnouncementGuard.priorityLabel(ann.priority),
                      tone: ann.priority == 'normal' ? StatusTone.info : StatusTone.warning,
                      dense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(ann.message, style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
                  if (ann.eventAt != null || ann.location.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${ann.eventAt != null ? 'Thời điểm: ${Formatters.dateTime(ann.eventAt)}' : ''}'
                      '${ann.location.isNotEmpty ? ' · Địa điểm: ${ann.location}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openPublishTimesheet(
    BuildContext context,
    HrPayrollCommsBloc bloc,
    List<HrActiveStaffRef> staff,
  ) async {
    final prevMonth = HrPayrollMonth.fromDate(SchoolTime.now()).previous();
    final res = await showHrPublishTimesheetSheet(context, employees: staff, defaultPeriod: prevMonth.periodKey);
    if (res != null && context.mounted) {
      bloc.add(HrMonthlyTimesheetPublished(employeeId: res.employeeId, period: res.period));
    }
  }

  Future<void> _openSendAnnouncement(BuildContext context, HrPayrollCommsBloc bloc) async {
    final input = await showHrSendAnnouncementSheet(context);
    if (input != null && context.mounted) {
      bloc.add(HrInternalAnnouncementSent(input));
    }
  }
}

class _TimesheetCard extends StatelessWidget {
  const _TimesheetCard({required this.sheet});

  final HrMonthlyTimesheet sheet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.timesheetStatus(sheet.status);
    final daysStr = sheet.totalWorkdays == sheet.totalWorkdays.roundToDouble()
        ? '${sheet.totalWorkdays.round()}'
        : '${sheet.totalWorkdays}';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              '${sheet.employeeName} (${sheet.employeeCode})',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              'Kỳ ${Formatters.period(sheet.period)} · $daysStr công · Lần gửi #${sheet.revision}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          if (sheet.employeeNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('Phản hồi NV: ${sheet.employeeNote}', style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
