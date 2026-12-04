import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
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
    final l10n = context.l10n;
    final overview = state.internalOverview;
    final timesheets = overview?.timesheets ?? const <HrMonthlyTimesheet>[];
    final announcements = overview?.announcements ?? const <HrInternalAnnouncement>[];
    final activeStaff = overview?.activeEmployees ?? const <HrActiveStaffRef>[];
    final busy = state.submitStatus == SubmitStatus.submitting;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianInlineAlert(tone: LucianAlertTone.info, title: l10n.hrOpsCommRulesTitle, message: l10n.hrOpsCommRulesMsg),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.hrOpsCommPublishTimesheetBtn,
                icon: Icons.assignment_turned_in_outlined,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => _openPublishTimesheet(context, bloc, activeStaff),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: l10n.hrOpsCommSendNoticeBtn,
                icon: Icons.send_outlined,
                loading: busy,
                onPressed: () => _openSendAnnouncement(context, bloc),
              ),
            ),
          ],
        ),
        AppSectionHeader(title: l10n.hrOpsCommPublishedHeader, topPadding: AppSpacing.md),
        if (timesheets.isEmpty)
          AppEmptyState(
            title: l10n.hrOpsCommPublishedEmptyTitle,
            message: l10n.hrOpsCommPublishedEmptyMsg,
            icon: Icons.fact_check_outlined,
          )
        else
          for (final sheet in timesheets) ...[_TimesheetCard(sheet: sheet), const SizedBox(height: AppSpacing.xs)],
        AppSectionHeader(title: l10n.hrOpsCommNoticesHeader, topPadding: AppSpacing.md),
        if (announcements.isEmpty)
          AppEmptyState(
            title: l10n.hrOpsCommNoticesEmptyTitle,
            message: l10n.hrOpsCommNoticesEmptyMsg,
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
                      l10n.hrOpsCommNoticeMeta(
                        HrAnnouncementGuard.categoryLabel(ann.category),
                        ann.recipientCount,
                        Formatters.dateTime(ann.createdAt),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    trailing: AppStatusChip(
                      label: HrAnnouncementGuard.priorityLabel(ann.priority),
                      tone: ann.priority == 'normal' ? StatusTone.info : StatusTone.warning,
                      dense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  AppReadableText(ann.message, style: theme.textTheme.bodySmall, preferSingleLine: false),
                  if (ann.eventAt != null || ann.location.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${ann.eventAt != null ? l10n.hrOpsCommEventAtPrefix(Formatters.dateTime(ann.eventAt)) : ''}'
                      '${ann.location.isNotEmpty ? l10n.hrOpsCommLocationPrefix(ann.location) : ''}',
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
    final l10n = context.l10n;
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
              l10n.hrOpsCommTimesheetMeta(Formatters.period(sheet.period), daysStr, sheet.revision),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          if (sheet.employeeNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.hrOpsCommStaffFeedback(sheet.employeeNote), style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
