import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_overview_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Thẻ tỷ lệ thu học phí từng lớp kèm tiến độ thanh toán.
class AccountantClassCollectionCard extends StatelessWidget {
  const AccountantClassCollectionCard({super.key, required this.byClass});

  final List<ClassFinanceStat> byClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                  l10n.acctClassRateSummary(
                    (byClass[i].collectionRate * 100).round(),
                    byClass[i].paidCount,
                    byClass[i].totalStudents,
                  ),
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
                    l10n.acctCollectedAmount(Formatters.money(byClass[i].paidAmount)),
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.success),
                  ),
                ),
                Text(
                  l10n.acctRemainingAmount(Formatters.money(byClass[i].remainingAmount)),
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
    final l10n = context.l10n;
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
            label: proc == null ? l10n.acctPendingPurchaseReq : l10n.acctPendingPurchaseReqCount(proc.requestCount),
            value: proc == null ? l10n.acctNotLoaded : Formatters.money(proc.pendingEstimate),
          ),
          MoneyRow(
            label: proc == null ? l10n.acctCommittedPo : l10n.acctCommittedPoCount(proc.orderCount),
            value: proc == null ? l10n.acctNotLoaded : Formatters.money(proc.orderedCommitment),
          ),
          MoneyRow(
            label: l10n.acctPurchaseSpentPeriod,
            value: summary == null ? l10n.acctNotLoaded : Formatters.money(summary.purchaseOutflow),
            valueColor: summary == null ? context.semantic.warning : context.semantic.info,
          ),
          MoneyRow(
            label: l10n.acctOperatingSpentPeriod,
            value: summary == null ? l10n.acctNotLoaded : Formatters.money(summary.operatingOutflow),
          ),
          MoneyRow(
            label: payrollCount == null ? l10n.acctTotalPayrollFund : l10n.acctTotalPayrollFundCount(payrollCount),
            value: payrollTotal == null ? l10n.acctNotLoaded : Formatters.money(payrollTotal),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}
