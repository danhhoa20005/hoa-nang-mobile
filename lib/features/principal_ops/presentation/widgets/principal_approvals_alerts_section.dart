import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_kpi_widgets.dart';

/// Khối hàng đợi chờ duyệt và cảnh báo điều hành ưu tiên dùng thẻ nhóm [HnGroupedCard],
/// hiển thị lỗi tải từng phần trung thực thay vì che dấu bằng trạng thái xanh (`PR01`).
class PrincipalApprovalsAndAlertsSection extends StatelessWidget {
  const PrincipalApprovalsAndAlertsSection({
    super.key,
    required this.isVicePrincipal,
    this.summary,
    this.workCounts,
    this.alerts,
    this.workFailure,
    this.alertsFailure,
    this.onRetry,
    this.onOpenApprovals,
    this.onOpenOperations,
    this.onOpenAlertsSheet,
  });

  final bool isVicePrincipal;
  final ExecutiveSummary? summary;
  final PrincipalWorkCounts? workCounts;
  final PrincipalAlerts? alerts;
  final Failure? workFailure;
  final Failure? alertsFailure;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenOperations;
  final VoidCallback? onOpenAlertsSheet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counters = isVicePrincipal
        ? (summary?.academicCareApprovals ?? const <ApprovalCounterItem>[])
        : (summary?.executiveApprovals ?? const <ApprovalCounterItem>[]);

    final queueRows = _buildQueueRows(context, counters);
    final alertRows = _buildAlertRows(context);
    final alertsAction = onOpenAlertsSheet ?? onOpenOperations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Hàng đợi chờ phê duyệt', topPadding: AppSpacing.md),
        if (queueRows.isEmpty && workFailure != null)
          AppNoticeBanner(
            tone: StatusTone.warning,
            title: 'Không thể tải danh sách chờ duyệt',
            message: failureMessage(l10n, workFailure!),
            actionLabel: onRetry != null ? 'Thử lại' : null,
            onAction: onRetry,
          )
        else if (queueRows.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Hiện không có hồ sơ tồn đọng cần phê duyệt.')
        else
          HnGroupedCard(children: queueRows),
        const AppSectionHeader(title: 'Cảnh báo ưu tiên hôm nay', topPadding: AppSpacing.md),
        if (alertsFailure != null) ...[
          AppNoticeBanner(
            tone: StatusTone.warning,
            title: 'Không thể tải cảnh báo điều hành',
            message: failureMessage(l10n, alertsFailure!),
            actionLabel: onRetry != null ? 'Thử lại' : null,
            onAction: onRetry,
          ),
          if (alerts != null) const SizedBox(height: AppSpacing.xs),
        ],
        if (alerts == null && alertsFailure == null)
          const PrincipalEmptyQueueCard(message: 'Chưa ghi nhận cảnh báo điều hành.')
        else if (alerts != null) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            onTap: alertsAction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppStatusChip(
                      label: 'Thiếu GV: ${alerts!.missingTeacherTotal}',
                      tone: alerts!.missingTeacherTotal > 0 ? StatusTone.danger : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(
                      label: 'Sự cố an ninh: ${alerts!.openSecurityIncidents}',
                      tone: alerts!.openSecurityIncidents > 0 ? StatusTone.danger : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(
                      label: 'Lệch suất ăn: ${alerts!.mealDiscrepanciesCount}',
                      tone: alerts!.mealDiscrepanciesCount > 0 ? StatusTone.warning : StatusTone.success,
                      dense: true,
                    ),
                    AppStatusChip(label: 'Chưa đón: ${alerts!.totalAtSchool} bé', tone: StatusTone.info, dense: true),
                  ],
                ),
                if (alertsAction != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Xem chi tiết cảnh báo',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (alertRows.isNotEmpty) ...[const SizedBox(height: AppSpacing.xs), HnGroupedCard(children: alertRows)],
        ],
      ],
    );
  }

  List<Widget> _buildQueueRows(BuildContext context, List<ApprovalCounterItem> counters) {
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    if (counters.isNotEmpty) {
      return [
        for (final item in counters)
          HnGroupedRow(
            title: item.label,
            subtitle: item.amount != null && !isVicePrincipal ? Formatters.money(item.amount) : null,
            icon: Icons.approval_rounded,
            tintContainer: item.count > 0 ? wBg : iBg,
            tintForeground: item.count > 0 ? wFg : iFg,
            trailing: AppStatusChip(
              label: '${item.count} hồ sơ',
              tone: item.count > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
            showChevron: onOpenApprovals != null,
            onTap: onOpenApprovals,
          ),
      ];
    }
    if (workCounts == null) return const [];
    final items = <(String, int, IconData)>[
      if (!isVicePrincipal) ...[
        ('Bảng lương chờ duyệt', workCounts!.payroll, Icons.payments_outlined),
        ('Chi vận hành chờ duyệt', workCounts!.operatingExpenses, Icons.receipt_long_outlined),
        ('Hoàn học phí chờ duyệt', workCounts!.refunds, Icons.currency_exchange_rounded),
      ],
      ('Đơn nghỉ phép nhân sự', workCounts!.leave, Icons.event_busy_outlined),
      ('Đổi hồ sơ học sinh', workCounts!.profileChanges, Icons.manage_accounts_outlined),
      ('Góp ý phụ huynh', workCounts!.parentFeedback, Icons.forum_outlined),
    ];
    return [
      for (final (label, count, icon) in items)
        HnGroupedRow(
          title: label,
          icon: icon,
          tintContainer: count > 0 ? wBg : iBg,
          tintForeground: count > 0 ? wFg : iFg,
          trailing: AppStatusChip(
            label: '$count',
            tone: count > 0 ? StatusTone.warning : StatusTone.neutral,
            dense: true,
          ),
          showChevron: onOpenApprovals != null,
          onTap: onOpenApprovals,
        ),
    ];
  }

  List<Widget> _buildAlertRows(BuildContext context) {
    if (alerts == null || alerts!.overdueItems.isEmpty) return const [];
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final onTap = onOpenAlertsSheet ?? onOpenOperations;
    return [
      for (final item in alerts!.overdueItems.take(6))
        if (!isVicePrincipal || (item.type != 'payroll' && item.type != 'refund' && item.type != 'expense'))
          HnGroupedRow(
            title: '${item.typeLabel}: ${item.title}',
            icon: Icons.schedule_rounded,
            tintContainer: dBg,
            tintForeground: dFg,
            trailing: AppStatusChip(label: 'Trễ ${item.daysOverdue}n', tone: StatusTone.danger, dense: true),
            showChevron: onTap != null,
            onTap: onTap,
          ),
    ];
  }
}
