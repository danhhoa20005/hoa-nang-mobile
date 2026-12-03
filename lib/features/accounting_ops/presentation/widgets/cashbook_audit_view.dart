import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import 'accounting_status_helpers.dart';

/// Nhật ký kiểm toán lương (`GET /hr/audit?category=payroll`) và lịch sử chốt/mở kỳ kế toán (`AC11`).
class PayrollAuditTrailView extends StatelessWidget {
  const PayrollAuditTrailView({
    super.key,
    required this.logs,
    this.periodInfo,
    this.totalCount = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
  });

  final List<PayrollAuditLogEntry> logs;
  final AccountingPeriodInfo? periodInfo;
  final int totalCount;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final periodHistory = periodInfo?.history ?? const <PeriodHistoryItem>[];
    final resolvedTotal = totalCount > logs.length ? totalCount : logs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          title: 'Nhật ký kiểm toán lương & kỳ kế toán',
          message: 'Mọi thao tác điều chỉnh BHXH, chuyển duyệt, chi trả lương và chốt/mở kỳ đều được lưu vết bất biến.',
        ),
        const SizedBox(height: AppSpacing.xs),
        const AppNoticeBanner(
          tone: StatusTone.info,
          message:
              'Trên di động xem nhật ký lương, lịch sử chốt/mở kỳ và nhật ký con (điều chỉnh hóa đơn, đối soát ngày). Nhật ký kiểm toán tài chính toàn trường nằm trên bản Web.',
        ),
        if (periodHistory.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('Lịch sử chốt / mở kỳ kế toán (${periodHistory.length})', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final item in periodHistory) _periodHistoryAccordionItem(item, theme: theme, semantic: semantic),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text('Nhật ký kiểm toán lương ($resolvedTotal)', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        if (logs.isEmpty)
          const AppEmptyState(
            title: 'Chưa có nhật ký kiểm toán lương',
            message: 'Lịch sử điều chỉnh, đối soát và chi trả bảng lương sẽ được ghi nhận đầy đủ tại đây.',
            icon: Icons.history_rounded,
          )
        else ...[
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final log in logs)
                LucianAccordionItem(
                  title: log.action,
                  subtitle:
                      '${log.actorName} (${AccountingStatusHelpers.actorRoleLabel(log.actorRole)}) · '
                      '${Formatters.dateTime(log.occurredAt)}',
                  trailingBadge: AppStatusChip(
                    dense: true,
                    label: AccountingStatusHelpers.auditOperationLabel(log.operation),
                    tone: log.operation.toLowerCase().trim() == 'blocked' ? StatusTone.danger : StatusTone.info,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (log.reason.isNotEmpty) Text('Ghi chú: ${log.reason}', style: theme.textTheme.bodyMedium),
                      if (log.changes.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Trường thay đổi: ${log.changes.join(', ')}',
                          style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          if (hasMore || loadingMore) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Đang hiển thị ${logs.length}/$resolvedTotal bản ghi',
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppButton(
                    label: 'Tải thêm',
                    icon: Icons.expand_more_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: loadingMore,
                    onPressed: loadingMore ? null : onLoadMore,
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  LucianAccordionItem _periodHistoryAccordionItem(
    PeriodHistoryItem item, {
    required ThemeData theme,
    required SemanticColors semantic,
  }) {
    final (label, tone) = AccountingStatusHelpers.periodActionLabel(item.action);
    return LucianAccordionItem(
      title: '$label (Lần ${item.revision})',
      subtitle: '${item.actorName} · ${Formatters.dateTime(item.at)}',
      trailingBadge: AppStatusChip(dense: true, label: label, tone: tone),
      body: Text(
        item.reason.isEmpty ? 'Không có ghi chú bổ sung.' : 'Lý do: ${item.reason}',
        style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
      ),
    );
  }
}
