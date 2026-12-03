import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../bloc/accountant_cashbook_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Giao diện Sổ quỹ & Đối soát quỹ cuối ngày cho Tab 4 kết hợp **Lucian #072, #472, #044**.
class CashbookLedgerView extends StatelessWidget {
  const CashbookLedgerView({super.key, required this.state, required this.onReconcileDay});

  final AccountantCashbookState state;
  final ValueChanged<CashbookDaySummary> onReconcileDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final overall = state.cashbook?.overall ?? CashMethodTotals.empty;
    final summary = state.summary;
    final daily = state.cashbook?.daily ?? const <CashbookDaySummary>[];
    final entries = state.cashbook?.entries ?? const <CashbookLedgerEntry>[];
    final isClosed = state.isPeriodClosed;
    final todayKey = SchoolTime.todayKey();
    final activeDays = daily
        .where((d) => d.totals.count > 0 || d.reconciliation != null || d.workDate == todayKey)
        .take(10)
        .toList();
    final issueCount = entries.where((e) => e.issue.isNotEmpty).length;
    final unreconciledCount = activeDays.where((d) => d.reconciliation == null).length;
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (issueCount > 0 || unreconciledCount > 0) ...[
          LucianInlineAlert(
            tone: issueCount > 0 ? LucianAlertTone.danger : LucianAlertTone.warning,
            icon: Icons.fact_check_outlined,
            title: issueCount > 0
                ? 'Phát hiện $issueCount bút toán cần kiểm tra chứng từ'
                : 'Còn $unreconciledCount ngày chưa đối soát quỹ cuối ngày',
            message: 'Kiểm tra sao kê ngân hàng và biên bản kiểm quỹ để đảm bảo khớp sổ trước khi chốt kỳ.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        LucianSegmentedMeter(
          title: 'Phân bổ dòng tiền sổ quỹ',
          summaryText: Formatters.money(overall.totalIn + overall.totalOut),
          subtitle: 'Chênh lệch ròng: ${Formatters.money(summary?.recordedNet ?? overall.netTotal)}',
          segments: [
            LucianMeterSegment(
              label: 'Tổng thu',
              value: overall.totalIn.toDouble(),
              valueText: Formatters.money(overall.totalIn),
              color: semantic.success,
            ),
            LucianMeterSegment(
              label: 'Tổng chi',
              value: overall.totalOut.toDouble(),
              valueText: Formatters.money(overall.totalOut),
              color: semantic.danger,
              isRemainder: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianAccordion(
          initialOpenIndex: 0,
          items: [
            LucianAccordionItem(
              title: 'Cân đối Thu · Chi theo kênh thanh toán',
              subtitle: state.month.displayLabel,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MoneyRow(
                    label: 'Tổng thu trong kỳ',
                    value: Formatters.money(overall.totalIn),
                    valueColor: semantic.success,
                  ),
                  MoneyRow(
                    label: 'Tổng chi trong kỳ',
                    value: Formatters.money(overall.totalOut),
                    valueColor: semantic.danger,
                  ),
                  MoneyRow(
                    label: 'Chênh lệch ròng cuối kỳ',
                    value: Formatters.money(summary?.recordedNet ?? overall.netTotal),
                    emphasize: true,
                  ),
                  const Divider(height: AppSpacing.md),
                  MoneyRow(
                    label: 'Tiền mặt (Thu / Chi)',
                    value: '${Formatters.money(overall.cashIn)} / ${Formatters.money(overall.cashOut)}',
                  ),
                  MoneyRow(
                    label: 'Chuyển khoản (Thu / Chi)',
                    value: '${Formatters.money(overall.bankIn)} / ${Formatters.money(overall.bankOut)}',
                  ),
                  if (overall.walletIn > 0 || overall.walletOut > 0)
                    MoneyRow(
                      label: 'Ví điện tử (Thu / Chi)',
                      value: '${Formatters.money(overall.walletIn)} / ${Formatters.money(overall.walletOut)}',
                    ),
                ],
              ),
            ),
            if (activeDays.isNotEmpty)
              LucianAccordionItem(
                title: 'Đối soát quỹ cuối ngày (${activeDays.length} ngày)',
                subtitle: unreconciledCount > 0
                    ? '$unreconciledCount ngày chưa đối soát'
                    : 'Đã đối soát đủ các ngày phát sinh',
                trailingBadge: AppStatusChip(
                  dense: true,
                  label: unreconciledCount > 0 ? '$unreconciledCount chờ' : 'Đủ',
                  tone: unreconciledCount > 0 ? StatusTone.warning : StatusTone.success,
                ),
                body: Column(
                  children: [
                    for (var i = 0; i < activeDays.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      _DailyReconciliationRow(
                        day: activeDays[i],
                        isPeriodClosed: isClosed,
                        onReconcile: () => onReconcileDay(activeDays[i]),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
        AppSectionHeader(title: 'Bút toán sổ quỹ (${state.cashbook?.totalEntries ?? entries.length})'),
        if (entries.isEmpty)
          const AppEmptyState(
            title: 'Chưa phát sinh bút toán trong tháng',
            message: 'Các khoản thu học phí, hoàn tiền, chi mua sắm, chi vận hành và chi lương sẽ tự động lên sổ.',
            icon: Icons.account_balance_wallet_outlined,
          )
        else
          HnGroupedCard(
            children: [
              for (final entry in entries)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HnGroupedRow(
                      title: entry.party,
                      subtitle:
                          '${AccountingStatusHelpers.cashbookSourceLabel(entry.source)} · ${AccountingStatusHelpers.paymentMethodLabel(entry.method)} · ${Formatters.dateTime(entry.paidAt)}'
                          '${entry.documentNumber.isNotEmpty ? ' · CT ${entry.documentNumber}' : ''}',
                      icon: entry.isInflow ? Icons.south_west_rounded : Icons.north_east_rounded,
                      tintContainer: entry.isInflow ? sBg : dBg,
                      tintForeground: entry.isInflow ? sFg : dFg,
                      trailing: Text(
                        '${entry.isInflow ? '+' : '-'}${Formatters.money(entry.amount)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: entry.isInflow ? semantic.success : semantic.danger,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (entry.issue.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs, left: 48),
                        child: AppStatusChip(dense: true, label: entry.issue, tone: StatusTone.warning),
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _DailyReconciliationRow extends StatelessWidget {
  const _DailyReconciliationRow({required this.day, required this.isPeriodClosed, required this.onReconcile});

  final CashbookDaySummary day;
  final bool isPeriodClosed;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.reconciliationStatus(day.reconciliationStatus);
    final canEdit = !isPeriodClosed && day.workDate.compareTo(SchoolTime.todayKey()) <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCardHeader(
          title: Text('Ngày ${Formatters.dateKeyDisplay(day.workDate)}', style: theme.textTheme.titleSmall),
          subtitle: Text(
            '${day.totals.count} GD · Thu ${Formatters.money(day.totals.totalIn)} · Chi ${Formatters.money(day.totals.totalOut)}',
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
        ),
        if (day.reconciliation != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              'Chứng từ: ${day.reconciliation!.evidenceReference} · Bởi ${day.reconciliation!.recordedByName}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: AppButton(
            label: day.reconciliation == null ? 'Đối soát quỹ' : 'Cập nhật đối soát',
            icon: Icons.fact_check_outlined,
            variant: AppButtonVariant.outlined,
            expand: false,
            onPressed: canEdit ? onReconcile : null,
          ),
        ),
      ],
    );
  }
}

/// Nhật ký kiểm toán lương (`GET /hr/audit?category=payroll`) dùng **Lucian #072 & #044**.
class PayrollAuditTrailView extends StatelessWidget {
  const PayrollAuditTrailView({super.key, required this.logs});

  final List<PayrollAuditLogEntry> logs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    if (logs.isEmpty) {
      return const AppEmptyState(
        title: 'Chưa có nhật ký kiểm toán lương',
        message: 'Lịch sử điều chỉnh, đối soát và chi trả bảng lương sẽ được ghi nhận đầy đủ tại đây.',
        icon: Icons.history_rounded,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          title: 'Nhật ký kiểm toán lương bất biến',
          message: 'Mọi thao tác điều chỉnh BHXH, chuyển duyệt và chi trả bảng lương đều được lưu vết đầy đủ.',
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianAccordion(
          initialOpenIndex: 0,
          items: [
            for (final log in logs)
              LucianAccordionItem(
                title: log.action,
                subtitle: '${log.actorName} (${log.actorRole}) · ${Formatters.dateTime(log.occurredAt)}',
                trailingBadge: AppStatusChip(
                  dense: true,
                  label: log.operation.isEmpty ? 'Lương' : log.operation,
                  tone: StatusTone.info,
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
      ],
    );
  }
}
