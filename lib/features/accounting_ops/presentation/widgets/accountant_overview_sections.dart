import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../bloc/accountant_overview_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Biểu ngữ cảnh báo khi một phần nguồn dữ liệu trên `AC01` chưa tải được (KHÔNG che lỗi thành `0 đ`).
class AccountantPartialFailureBanner extends StatelessWidget {
  const AccountantPartialFailureBanner({super.key, required this.state, required this.onRetry});

  final AccountantOverviewState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!state.hasPartialFailures) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: AppNoticeBanner(
        tone: StatusTone.warning,
        message:
            'Chưa tải được một phần dữ liệu: ${state.failedSourceLabels.join(', ')}. Các chỉ số thiếu không hiển thị 0 đ.',
        actionLabel: 'Thử lại',
        onAction: onRetry,
      ),
    );
  }
}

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
    final overdueDebt = state.resolvedOverdueDebt;
    final proc = state.procurement;
    final pendingReqCount = proc?.requestCount;
    final orderedCount = proc?.orderCount;
    final pendingCommitment = proc == null ? null : (proc.pendingEstimate + proc.orderedCommitment);
    final hasUrgent =
        (overdueDebt ?? 0) > 0 || (pendingReqCount ?? 0) > 0 || (orderedCount ?? 0) > 0 || state.hasPartialFailures;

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
              tone: (overdueDebt ?? 0) > 0 ? StatusTone.danger : (hasUrgent ? StatusTone.warning : StatusTone.success),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(
                dense: true,
                label: overdueDebt == null ? 'Quá hạn: Chưa tải được' : 'Quá hạn: ${Formatters.money(overdueDebt)}',
                tone: overdueDebt == null
                    ? StatusTone.warning
                    : (overdueDebt > 0 ? StatusTone.danger : StatusTone.success),
                icon: Icons.warning_amber_rounded,
              ),
              AppStatusChip(
                dense: true,
                label: pendingCommitment == null
                    ? 'Mua sắm: Chưa tải được'
                    : 'Mua sắm: $pendingReqCount đề xuất · $orderedCount đơn (${Formatters.money(pendingCommitment)})',
                tone: proc == null || ((pendingReqCount ?? 0) + (orderedCount ?? 0)) > 0
                    ? StatusTone.warning
                    : StatusTone.neutral,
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
          if ((overdueDebt ?? 0) > 0) ...[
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
    final totalPaid = state.resolvedTotalPaid;
    final totalRemaining = state.resolvedTotalRemaining;
    final totalOutflow = state.resolvedTotalOutflow;
    final chartBars = _buildChartBars(finance, summary);

    if (totalPaid == null && totalRemaining == null && totalOutflow == null) {
      return const AppNoticeBanner(
        tone: StatusTone.warning,
        message: 'Chưa tải được dữ liệu cơ cấu Thu · Nợ · Chi cho kỳ này.',
      );
    }

    final safePaid = totalPaid ?? 0;
    final safeRemaining = totalRemaining ?? 0;
    final safeOutflow = totalOutflow ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: 'Cơ cấu Thu · Nợ · Chi',
          summaryText: (totalPaid != null && totalRemaining != null && totalOutflow != null)
              ? Formatters.money(safePaid + safeRemaining + safeOutflow)
              : 'Một phần dữ liệu',
          segments: [
            LucianMeterSegment(
              label: 'Đã thu',
              value: safePaid.toDouble(),
              valueText: totalPaid == null ? 'Chưa tải được' : Formatters.money(totalPaid),
              color: sem.success,
            ),
            LucianMeterSegment(
              label: 'Công nợ',
              value: safeRemaining.toDouble(),
              valueText: totalRemaining == null ? 'Chưa tải được' : Formatters.money(totalRemaining),
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: 'Chi phí',
              value: safeOutflow.toDouble(),
              valueText: totalOutflow == null ? 'Chưa tải được' : Formatters.money(totalOutflow),
              color: sem.danger,
              isRemainder: true,
            ),
          ],
        ),
        if (chartBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: finance != null && finance.byClass.isNotEmpty ? 'Thu học phí theo lớp' : 'Dòng tiền thu chi kỳ này',
            summaryValueText: totalPaid == null ? 'Chưa tải được' : Formatters.money(totalPaid),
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
    final items = <(String, String, int, bool)>[
      ('Thu HP', 'Thu học phí', summary.tuitionIncome, false),
      ('Mua sắm', 'Chi mua sắm', summary.purchaseOutflow, true),
      ('V.Hành', 'Chi vận hành', summary.operatingOutflow, true),
      ('Lương', 'Chi lương', summary.payrollOutflow, true),
    ];
    return [
      for (final (shortLabel, fullLabel, value, isDown) in items)
        LucianBarDatum(
          shortLabel: shortLabel,
          fullLabel: fullLabel,
          value: value.toDouble(),
          formattedValue: Formatters.money(value),
          isDown: isDown,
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

/// Thẻ cam kết mua sắm và tổng hợp chi trả kỳ (không quy nguồn lỗi về `0 đ`).
class AccountantCommitmentsCard extends StatelessWidget {
  const AccountantCommitmentsCard({super.key, required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final proc = state.procurement;
    final summary = state.accountingSummary;
    final payroll = state.payrollSummary;
    final payrollTotal = payroll?.totalNet ?? summary?.payrollTotalNet;
    final payrollCount = payroll?.totalEmployees ?? summary?.payrollCount;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoneyRow(
            label: proc == null ? 'Đề xuất mua chờ duyệt' : 'Đề xuất mua chờ duyệt (${proc.requestCount})',
            value: proc == null ? 'Chưa tải được' : Formatters.money(proc.pendingEstimate),
          ),
          MoneyRow(
            label: proc == null ? 'Đơn đặt mua cam kết' : 'Đơn đặt mua cam kết (${proc.orderCount})',
            value: proc == null ? 'Chưa tải được' : Formatters.money(proc.orderedCommitment),
          ),
          MoneyRow(
            label: 'Đã chi mua sắm kỳ này',
            value: summary == null ? 'Chưa tải được' : Formatters.money(summary.purchaseOutflow),
            valueColor: summary == null ? context.semantic.warning : context.semantic.info,
          ),
          MoneyRow(
            label: 'Đã chi vận hành kỳ này',
            value: summary == null ? 'Chưa tải được' : Formatters.money(summary.operatingOutflow),
          ),
          MoneyRow(
            label: payrollCount == null ? 'Tổng quỹ lương' : 'Tổng quỹ lương ($payrollCount NV)',
            value: payrollTotal == null ? 'Chưa tải được' : Formatters.money(payrollTotal),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}
