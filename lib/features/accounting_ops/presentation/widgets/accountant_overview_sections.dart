import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../bloc/accountant_overview_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Dải phân loại "Cần xử lý" đặt ngay trên lưới KPI giúp Kế toán nhìn thấy ngay nợ quá hạn,
/// cam kết mua sắm chờ xử lý và chạm 1 lần để tìm hóa đơn học phí.
class AccountantTriageStrip extends StatelessWidget {
  const AccountantTriageStrip({super.key, required this.state, required this.onFindTuition, this.onOpenCommitments});

  final AccountantOverviewState state;
  final VoidCallback onFindTuition;
  final VoidCallback? onOpenCommitments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sem = context.semantic;
    final overdueDebt = state.debtReport?.overdueDebt ?? state.accountingSummary?.overdue ?? 0;
    final proc = state.procurement;
    final pendingReqCount = proc?.requestCount ?? 0;
    final orderedCount = proc?.orderCount ?? 0;
    final pendingCommitment = (proc?.pendingEstimate ?? 0) + (proc?.orderedCommitment ?? 0);
    final hasUrgent = overdueDebt > 0 || pendingReqCount > 0 || orderedCount > 0;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text('Cần xử lý', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            trailing: AppStatusChip(
              dense: true,
              label: hasUrgent ? 'Ưu tiên kỳ này' : 'Ổn định',
              tone: overdueDebt > 0 ? StatusTone.danger : (hasUrgent ? StatusTone.warning : StatusTone.success),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(
                dense: true,
                label: 'Quá hạn: ${Formatters.money(overdueDebt)}',
                tone: overdueDebt > 0 ? StatusTone.danger : StatusTone.success,
                icon: Icons.warning_amber_rounded,
              ),
              AppStatusChip(
                dense: true,
                label: 'Mua sắm: $pendingReqCount đề xuất · $orderedCount đơn (${Formatters.money(pendingCommitment)})',
                tone: (pendingReqCount + orderedCount) > 0 ? StatusTone.warning : StatusTone.neutral,
                icon: Icons.shopping_bag_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Tìm học phí',
                  icon: Icons.search_rounded,
                  variant: AppButtonVariant.primary,
                  onPressed: onFindTuition,
                ),
              ),
              if (onOpenCommitments != null) ...[
                const SizedBox(width: AppSpacing.xs),
                AppButton(
                  label: 'Chi & Lương',
                  icon: Icons.payments_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: onOpenCommitments,
                ),
              ],
            ],
          ),
          if (overdueDebt > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Ưu tiên rà soát công nợ quá hạn và gửi nhắc đóng học phí trước khi chốt kỳ.',
              style: theme.textTheme.bodySmall?.copyWith(color: sem.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khối thanh phân bổ (**Lucian #472**) + biểu đồ cột biến hình (**Lucian #095**) cho Tổng quan Kế toán.
class AccountantCashflowChartsSection extends StatelessWidget {
  const AccountantCashflowChartsSection({super.key, required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final finance = state.financeReport;
    final summary = state.accountingSummary;
    final totalPaid = finance?.totalPaid ?? summary?.paidToDate ?? 0;
    final totalRemaining = finance?.totalRemaining ?? state.debtReport?.totalDebt ?? 0;
    final totalOutflow = state.totalOutflowAndPayroll;
    final chartBars = _buildChartBars(finance, summary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: 'Cơ cấu Thu · Nợ · Chi',
          summaryText: Formatters.money(totalPaid + totalRemaining + totalOutflow),
          segments: [
            LucianMeterSegment(
              label: 'Đã thu',
              value: totalPaid.toDouble(),
              valueText: Formatters.money(totalPaid),
              color: sem.success,
            ),
            LucianMeterSegment(
              label: 'Công nợ',
              value: totalRemaining.toDouble(),
              valueText: Formatters.money(totalRemaining),
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: 'Chi phí',
              value: totalOutflow.toDouble(),
              valueText: Formatters.money(totalOutflow),
              color: sem.danger,
              isRemainder: true,
            ),
          ],
        ),
        if (chartBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: finance != null && finance.byClass.isNotEmpty ? 'Thu học phí theo lớp' : 'Dòng tiền thu chi kỳ này',
            summaryValueText: Formatters.money(totalPaid),
            bars: chartBars,
          ),
        ],
      ],
    );
  }

  List<LucianBarDatum> _buildChartBars(FinanceReportSummary? finance, AccountingSummaryReport? summary) {
    if (finance != null && finance.byClass.isNotEmpty) {
      return [
        for (final cls in finance.byClass.take(7))
          LucianBarDatum(
            shortLabel: cls.className.replaceFirst('Lớp ', ''),
            fullLabel: cls.className,
            value: cls.paidAmount.toDouble(),
            formattedValue: Formatters.money(cls.paidAmount),
            deltaText: '${cls.paidCount}/${cls.totalStudents} bé',
          ),
      ];
    }
    if (summary == null) return const [];
    return [
      LucianBarDatum(
        shortLabel: 'Thu HP',
        fullLabel: 'Thu học phí',
        value: summary.tuitionIncome.toDouble(),
        formattedValue: Formatters.money(summary.tuitionIncome),
      ),
      LucianBarDatum(
        shortLabel: 'Mua sắm',
        fullLabel: 'Chi mua sắm',
        value: summary.purchaseOutflow.toDouble(),
        formattedValue: Formatters.money(summary.purchaseOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: 'V.Hành',
        fullLabel: 'Chi vận hành',
        value: summary.operatingOutflow.toDouble(),
        formattedValue: Formatters.money(summary.operatingOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: 'Lương',
        fullLabel: 'Chi lương',
        value: summary.payrollOutflow.toDouble(),
        formattedValue: Formatters.money(summary.payrollOutflow),
        isDown: true,
      ),
    ];
  }
}

/// Thẻ tỷ lệ thu học phí từng lớp kèm tiến độ thanh toán.
class AccountantClassCollectionCard extends StatelessWidget {
  const AccountantClassCollectionCard({super.key, required this.byClass});

  final List<ClassFinanceStat> byClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < byClass.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: Text(byClass[i].className, style: theme.textTheme.titleSmall)),
                Text(
                  '${(byClass[i].collectionRate * 100).round()}% · ${byClass[i].paidCount}/${byClass[i].totalStudents} bé',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            ClipRRect(
              borderRadius: AppRadius.chip,
              child: LinearProgressIndicator(
                value: byClass[i].collectionRate,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: byClass[i].collectionRate >= 0.85 ? semantic.success : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đã thu: ${Formatters.money(byClass[i].paidAmount)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.success),
                  ),
                ),
                Text(
                  'Còn nợ: ${Formatters.money(byClass[i].remainingAmount)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.danger),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Thẻ cam kết mua sắm và tổng hợp chi trả kỳ.
class AccountantCommitmentsCard extends StatelessWidget {
  const AccountantCommitmentsCard({super.key, required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final proc = state.procurement;
    final summary = state.accountingSummary;
    final payroll = state.payrollSummary;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoneyRow(
            label: 'Đề xuất mua chờ duyệt (${proc?.requestCount ?? 0})',
            value: Formatters.money(proc?.pendingEstimate ?? 0),
          ),
          MoneyRow(
            label: 'Đơn đặt mua cam kết (${proc?.orderCount ?? 0})',
            value: Formatters.money(proc?.orderedCommitment ?? 0),
          ),
          MoneyRow(
            label: 'Đã chi mua sắm kỳ này',
            value: Formatters.money(summary?.purchaseOutflow ?? 0),
            valueColor: context.semantic.info,
          ),
          MoneyRow(label: 'Đã chi vận hành kỳ này', value: Formatters.money(summary?.operatingOutflow ?? 0)),
          MoneyRow(
            label: 'Tổng quỹ lương (${payroll?.totalEmployees ?? summary?.payrollCount ?? 0} NV)',
            value: Formatters.money(payroll?.totalNet ?? summary?.payrollTotalNet ?? 0),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}
