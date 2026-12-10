import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_period_control.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/principal_report_entities.dart';
import 'principal_kpi_widgets.dart';
import 'principal_report_detail_sheet.dart';

export 'reports_security_audit_section.dart';

/// Báo cáo Kế toán tổng hợp & Học phí theo kỳ (chỉ Hiệu trưởng) kết hợp **Lucian #047, #095, #044**.
class ReportsAccountingFinanceSection extends StatelessWidget {
  const ReportsAccountingFinanceSection({super.key, this.accounting, this.finance});

  final AccountingSummaryReport? accounting;
  final FinancePeriodReport? finance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (accounting == null && finance == null) {
      return PrincipalEmptyQueueCard(message: l10n.prinEmptyFinanceReport);
    }
    final acc = accounting;
    final fin = finance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (acc != null) ...[
          LucianPeriodControl(series: _buildPeriodSeries(l10n, acc)),
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: acc.byClass.isNotEmpty
                ? l10n.prinTuitionByClassTitle
                : l10n.prinCashflowChartTitle(Formatters.period(acc.month)),
            summaryValueText: Formatters.money(acc.paidToDate),
            summaryDeltaText: acc.billed > 0
                ? l10n.prinPercentAchievedShort(((acc.paidToDate / acc.billed) * 100).round())
                : null,
            bars: _buildBars(l10n, acc),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: l10n.prinKpiTotalReceivable,
                value: Formatters.money(acc.billed),
                subtitle: l10n.prinCountInvoices(acc.invoiceCount),
                icon: Icons.receipt_long_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiCumulativeCollected,
                value: Formatters.money(acc.paidToDate),
                subtitle: l10n.prinRemainingSubtitle(Formatters.money(acc.remaining)),
                icon: Icons.payments_rounded,
                tone: StatusTone.success,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiNetCashflow,
                value: Formatters.money(acc.recordedNet),
                subtitle: l10n.prinIncomeSubtitle(Formatters.money(acc.tuitionIncome)),
                icon: Icons.account_balance_rounded,
                tone: acc.recordedNet >= 0 ? StatusTone.info : StatusTone.danger,
              ),
              PrincipalKpiData(
                label: l10n.prinKpiMonthlyPayroll,
                value: Formatters.money(acc.payrollTotalNet),
                subtitle: l10n.prinCountPayslips(acc.payrollCount),
                icon: Icons.badge_rounded,
                tone: StatusTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        LucianAccordion(
          items: [
            if (acc != null)
              LucianAccordionItem(
                title: l10n.prinCashflowAccordionTitle,
                subtitle: l10n.prinCashflowAccordionSub(Formatters.period(acc.month)),
                body: Column(
                  children: [
                    PrincipalKeyValueRow(label: l10n.prinRowTuitionIncome, value: Formatters.money(acc.tuitionIncome)),
                    PrincipalKeyValueRow(
                      label: l10n.prinRowPayrollOutflow,
                      value: Formatters.money(acc.payrollOutflow),
                    ),
                    PrincipalKeyValueRow(label: l10n.prinFilterExpense, value: Formatters.money(acc.operatingOutflow)),
                    PrincipalKeyValueRow(
                      label: l10n.prinRowProcurementOutflow,
                      value: Formatters.money(acc.purchaseOutflow),
                    ),
                    PrincipalKeyValueRow(label: l10n.prinRowRefundOutflow, value: Formatters.money(acc.refundOutflow)),
                    if (acc.overdue > 0)
                      PrincipalKeyValueRow(
                        label: l10n.prinKpiOverdueDebt,
                        value: Formatters.money(acc.overdue),
                        valueColor: context.semantic.danger,
                      ),
                  ],
                ),
              ),
            if (fin != null)
              LucianAccordionItem(
                title: l10n.prinInvoiceStatusTitle(fin.period),
                subtitle: l10n.prinCountTuitionInvoices(fin.totalInvoices),
                trailingBadge: AppStatusChip(
                  label: l10n.prinPaidCountChip(fin.paidCount),
                  tone: StatusTone.success,
                  dense: true,
                ),
                body: Column(
                  children: [
                    PrincipalKeyValueRow(label: l10n.prinRowTotalInvoices, value: '${fin.totalInvoices}'),
                    PrincipalKeyValueRow(
                      label: l10n.prinRowPaidFull,
                      value: '${fin.paidCount}',
                      valueColor: context.semantic.success,
                    ),
                    PrincipalKeyValueRow(
                      label: l10n.prinRowPartialPaid,
                      value: '${fin.partialCount}',
                      valueColor: context.semantic.warning,
                    ),
                    PrincipalKeyValueRow(
                      label: l10n.prinRowUnpaid,
                      value: '${fin.unpaidCount}',
                      valueColor: context.semantic.danger,
                    ),
                  ],
                ),
              ),
            if (acc != null && acc.byClass.isNotEmpty)
              LucianAccordionItem(
                title: l10n.prinClassTuitionAccordionTitle,
                subtitle: l10n.prinClassesInPeriodSub(acc.byClass.length),
                body: Column(
                  children: [
                    for (var i = 0; i < acc.byClass.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _openClassFinanceDetail(context, acc.month, acc.byClass[i]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                          child: Column(
                            children: [
                              PrincipalKeyValueRow(
                                label: l10n.prinClassInvoiceCount(acc.byClass[i].className, acc.byClass[i].invoices),
                                value:
                                    '${Formatters.money(acc.byClass[i].paidToDate)} / ${Formatters.money(acc.byClass[i].billed)}',
                              ),
                              if (acc.byClass[i].remaining > 0)
                                PrincipalKeyValueRow(
                                  label: l10n.prinRemainingTapDetail,
                                  value: Formatters.money(acc.byClass[i].remaining),
                                  valueColor: context.semantic.warning,
                                ),
                            ],
                          ),
                        ),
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

  static void _openClassFinanceDetail(BuildContext context, String month, ClassFinanceBreakdown cls) {
    final l10n = context.l10n;
    final pct = cls.billed > 0 ? ((cls.paidToDate / cls.billed) * 100).round() : 0;
    showPrincipalReportDetailSheet(
      context,
      title: l10n.prinClassTuitionSheetTitle(cls.className),
      subtitle: l10n.prinPeriodInvoiceCount(Formatters.period(month), cls.invoices),
      badge: AppStatusChip(
        label: l10n.prinAchievedPercent(pct),
        tone: pct >= 85 ? StatusTone.success : StatusTone.warning,
        dense: true,
      ),
      rows: [
        (l10n.prinKpiTotalReceivable, Formatters.money(cls.billed)),
        (l10n.prinKpiCumulativeCollected, Formatters.money(cls.paidToDate)),
        (l10n.prinRemainingReceivable, Formatters.money(cls.remaining)),
      ],
    );
  }

  List<LucianPeriodSeries> _buildPeriodSeries(AppLocalizations l10n, AccountingSummaryReport acc) {
    final totalOut = acc.payrollOutflow + acc.operatingOutflow + acc.purchaseOutflow + acc.refundOutflow;
    final collectPct = acc.billed > 0 ? ((acc.paidToDate / acc.billed) * 100).round() : 0;
    final knownClassRatios = [
      for (final c in acc.byClass)
        if (c.billed > 0) c.paidToDate / c.billed,
    ];
    final classRatios = knownClassRatios.isNotEmpty
        ? knownClassRatios
        : (acc.billed > 0 ? <double>[acc.paidToDate / acc.billed] : const <double>[]);

    final maxOut = [
      acc.payrollOutflow,
      acc.operatingOutflow,
      acc.purchaseOutflow,
      acc.refundOutflow,
    ].fold<int>(0, math.max).toDouble();
    final outPoints = maxOut <= 0.0
        ? const <double>[0.0, 0.0, 0.0, 0.0]
        : <double>[
            acc.payrollOutflow / maxOut,
            acc.operatingOutflow / maxOut,
            acc.purchaseOutflow / maxOut,
            acc.refundOutflow / maxOut,
          ];

    final stepAfterPayroll = acc.tuitionIncome - acc.payrollOutflow;
    final stepAfterOps = stepAfterPayroll - acc.operatingOutflow;
    final maxAbsFlow = [
      acc.tuitionIncome.abs(),
      stepAfterPayroll.abs(),
      stepAfterOps.abs(),
      acc.recordedNet.abs(),
      totalOut.abs(),
    ].fold<int>(0, math.max).toDouble();
    final netSteps = maxAbsFlow <= 0.0
        ? const <double>[0.0, 0.0, 0.0, 0.0]
        : <double>[
            acc.tuitionIncome / maxAbsFlow,
            stepAfterPayroll / maxAbsFlow,
            stepAfterOps / maxAbsFlow,
            acc.recordedNet / maxAbsFlow,
          ];

    return [
      LucianPeriodSeries(
        key: 'income',
        label: l10n.prinStatCollected,
        caption: l10n.prinTuitionCollectedCaption(Formatters.period(acc.month)),
        valueText: Formatters.money(acc.paidToDate),
        deltaText: acc.billed > 0 ? l10n.prinPercentOfPlan(collectPct) : null,
        points: classRatios,
      ),
      LucianPeriodSeries(
        key: 'outflow',
        label: l10n.prinSeriesTotalOutflow,
        caption: l10n.prinOutflowCaption,
        valueText: Formatters.money(totalOut),
        deltaText: l10n.prinCountPayslips(acc.payrollCount),
        isDown: totalOut > 0,
        points: outPoints,
      ),
      LucianPeriodSeries(
        key: 'net',
        label: l10n.prinSeriesNet,
        caption: l10n.prinNetCaption,
        valueText: Formatters.money(acc.recordedNet),
        deltaText: acc.recordedNet >= 0 ? l10n.prinPositiveNet : l10n.prinNegativeNet,
        isDown: acc.recordedNet < 0,
        points: netSteps,
      ),
    ];
  }

  List<LucianBarDatum> _buildBars(AppLocalizations l10n, AccountingSummaryReport acc) {
    if (acc.byClass.isNotEmpty) {
      return [
        for (final cls in acc.byClass.take(7))
          LucianBarDatum(
            shortLabel: cls.className.replaceFirst(l10n.prinClassPrefixStrip, ''),
            fullLabel: cls.className,
            value: cls.paidToDate.toDouble(),
            formattedValue: Formatters.money(cls.paidToDate),
            deltaText: cls.billed > 0 ? '${((cls.paidToDate / cls.billed) * 100).round()}%' : null,
          ),
      ];
    }
    return [
      LucianBarDatum(
        shortLabel: l10n.prinBarShortTuition,
        fullLabel: l10n.prinRowTuitionIncome,
        value: acc.tuitionIncome.toDouble(),
        formattedValue: Formatters.money(acc.tuitionIncome),
      ),
      LucianBarDatum(
        shortLabel: l10n.prinTypePayrollShort,
        fullLabel: l10n.prinRowPayrollOutflow,
        value: acc.payrollOutflow.toDouble(),
        formattedValue: Formatters.money(acc.payrollOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: l10n.prinBarShortOps,
        fullLabel: l10n.prinFilterExpense,
        value: acc.operatingOutflow.toDouble(),
        formattedValue: Formatters.money(acc.operatingOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: l10n.prinFilterProcurement,
        fullLabel: l10n.prinRowProcurementOutflow,
        value: acc.purchaseOutflow.toDouble(),
        formattedValue: Formatters.money(acc.purchaseOutflow),
        isDown: true,
      ),
    ];
  }
}
