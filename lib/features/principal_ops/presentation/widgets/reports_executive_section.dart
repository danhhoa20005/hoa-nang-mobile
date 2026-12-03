import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_period_control.dart';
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
    if (accounting == null && finance == null) {
      return const PrincipalEmptyQueueCard(message: 'Chưa có dữ liệu báo cáo tài chính cho tháng này.');
    }
    final acc = accounting;
    final fin = finance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (acc != null) ...[
          LucianPeriodControl(series: _buildPeriodSeries(acc)),
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: acc.byClass.isNotEmpty
                ? 'Thu học phí theo lớp'
                : 'Cơ cấu thu chi kỳ ${Formatters.period(acc.month)}',
            summaryValueText: Formatters.money(acc.paidToDate),
            summaryDeltaText: acc.billed > 0 ? '${((acc.paidToDate / acc.billed) * 100).round()}% đạt' : null,
            bars: _buildBars(acc),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrincipalKpiGrid(
            items: [
              PrincipalKpiData(
                label: 'Tổng phải thu',
                value: Formatters.money(acc.billed),
                subtitle: '${acc.invoiceCount} hóa đơn',
                icon: Icons.receipt_long_rounded,
                tone: StatusTone.primary,
              ),
              PrincipalKpiData(
                label: 'Đã thu lũy kế',
                value: Formatters.money(acc.paidToDate),
                subtitle: 'Còn lại: ${Formatters.money(acc.remaining)}',
                icon: Icons.payments_rounded,
                tone: StatusTone.success,
              ),
              PrincipalKpiData(
                label: 'Dòng tiền ròng',
                value: Formatters.money(acc.recordedNet),
                subtitle: 'Thu: ${Formatters.money(acc.tuitionIncome)}',
                icon: Icons.account_balance_rounded,
                tone: acc.recordedNet >= 0 ? StatusTone.info : StatusTone.danger,
              ),
              PrincipalKpiData(
                label: 'Quỹ lương tháng',
                value: Formatters.money(acc.payrollTotalNet),
                subtitle: '${acc.payrollCount} phiếu lương',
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
                title: 'Cơ cấu dòng tiền trong kỳ',
                subtitle: 'Kỳ ${Formatters.period(acc.month)} · Thu-Chi chi tiết',
                body: Column(
                  children: [
                    PrincipalKeyValueRow(label: 'Thu học phí', value: Formatters.money(acc.tuitionIncome)),
                    PrincipalKeyValueRow(label: 'Chi lương', value: Formatters.money(acc.payrollOutflow)),
                    PrincipalKeyValueRow(label: 'Chi vận hành', value: Formatters.money(acc.operatingOutflow)),
                    PrincipalKeyValueRow(label: 'Chi mua sắm', value: Formatters.money(acc.purchaseOutflow)),
                    PrincipalKeyValueRow(label: 'Hoàn học phí', value: Formatters.money(acc.refundOutflow)),
                    if (acc.overdue > 0)
                      PrincipalKeyValueRow(
                        label: 'Công nợ quá hạn',
                        value: Formatters.money(acc.overdue),
                        valueColor: context.semantic.danger,
                      ),
                  ],
                ),
              ),
            if (fin != null)
              LucianAccordionItem(
                title: 'Trạng thái hóa đơn kỳ ${fin.period}',
                subtitle: '${fin.totalInvoices} hóa đơn học phí',
                trailingBadge: AppStatusChip(label: '${fin.paidCount} đủ', tone: StatusTone.success, dense: true),
                body: Column(
                  children: [
                    PrincipalKeyValueRow(label: 'Tổng hóa đơn', value: '${fin.totalInvoices}'),
                    PrincipalKeyValueRow(
                      label: 'Đã đóng đủ',
                      value: '${fin.paidCount}',
                      valueColor: context.semantic.success,
                    ),
                    PrincipalKeyValueRow(
                      label: 'Đóng một phần',
                      value: '${fin.partialCount}',
                      valueColor: context.semantic.warning,
                    ),
                    PrincipalKeyValueRow(
                      label: 'Chưa đóng',
                      value: '${fin.unpaidCount}',
                      valueColor: context.semantic.danger,
                    ),
                  ],
                ),
              ),
            if (acc != null && acc.byClass.isNotEmpty)
              LucianAccordionItem(
                title: 'Chi tiết học phí theo lớp',
                subtitle: '${acc.byClass.length} lớp trong kỳ',
                body: Column(
                  children: [
                    for (var i = 0; i < acc.byClass.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _openClassFinanceDetail(context, acc.month, acc.byClass[i]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              PrincipalKeyValueRow(
                                label: '${acc.byClass[i].className} (${acc.byClass[i].invoices} HĐ)',
                                value:
                                    '${Formatters.money(acc.byClass[i].paidToDate)} / ${Formatters.money(acc.byClass[i].billed)}',
                              ),
                              if (acc.byClass[i].remaining > 0)
                                PrincipalKeyValueRow(
                                  label: 'Còn nợ · Chạm xem chi tiết',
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
    final pct = cls.billed > 0 ? ((cls.paidToDate / cls.billed) * 100).round() : 0;
    showPrincipalReportDetailSheet(
      context,
      title: 'Học phí lớp ${cls.className}',
      subtitle: 'Kỳ ${Formatters.period(month)} · ${cls.invoices} hóa đơn',
      badge: AppStatusChip(label: 'Đạt $pct%', tone: pct >= 85 ? StatusTone.success : StatusTone.warning, dense: true),
      rows: [
        ('Tổng phải thu', Formatters.money(cls.billed)),
        ('Đã thu lũy kế', Formatters.money(cls.paidToDate)),
        ('Còn phải thu', Formatters.money(cls.remaining)),
      ],
    );
  }

  List<LucianPeriodSeries> _buildPeriodSeries(AccountingSummaryReport acc) {
    final totalOut = acc.payrollOutflow + acc.operatingOutflow + acc.purchaseOutflow + acc.refundOutflow;
    final collectPct = acc.billed > 0 ? ((acc.paidToDate / acc.billed) * 100).round() : 0;
    final classRatios = acc.byClass.length >= 2
        ? acc.byClass.map((c) => c.billed > 0 ? c.paidToDate / c.billed : 0.2).toList()
        : [0.35, acc.billed > 0 ? (acc.paidToDate / acc.billed).clamp(0.1, 1.0) : 0.5];
    final maxOut = math.max(
      1.0,
      [
        acc.payrollOutflow,
        acc.operatingOutflow,
        acc.purchaseOutflow,
        acc.refundOutflow,
      ].fold<int>(0, math.max).toDouble(),
    );
    final outPoints = [
      acc.payrollOutflow / maxOut,
      acc.operatingOutflow / maxOut,
      acc.purchaseOutflow / maxOut,
      acc.refundOutflow / maxOut,
    ];
    final maxFlow = math.max(1.0, math.max(acc.tuitionIncome, totalOut).toDouble());
    final netSteps = [
      acc.tuitionIncome / maxFlow,
      ((acc.tuitionIncome - acc.payrollOutflow).clamp(0, acc.tuitionIncome)) / maxFlow,
      ((acc.tuitionIncome - acc.payrollOutflow - acc.operatingOutflow).clamp(0, acc.tuitionIncome)) / maxFlow,
      (acc.recordedNet.clamp(0, acc.tuitionIncome)) / maxFlow,
    ];

    return [
      LucianPeriodSeries(
        key: 'income',
        label: 'Thực thu',
        caption: 'Học phí đã thu · Kỳ ${Formatters.period(acc.month)}',
        valueText: Formatters.money(acc.paidToDate),
        deltaText: '$collectPct% kế hoạch',
        points: classRatios,
      ),
      LucianPeriodSeries(
        key: 'outflow',
        label: 'Tổng chi',
        caption: 'Lương, vận hành, mua sắm & hoàn phí',
        valueText: Formatters.money(totalOut),
        deltaText: '${acc.payrollCount} phiếu lương',
        isDown: true,
        points: outPoints,
      ),
      LucianPeriodSeries(
        key: 'net',
        label: 'Ròng',
        caption: 'Chênh lệch dòng tiền ghi nhận',
        valueText: Formatters.money(acc.recordedNet),
        deltaText: acc.recordedNet >= 0 ? 'Dương' : 'Âm kỳ',
        isDown: acc.recordedNet < 0,
        points: netSteps,
      ),
    ];
  }

  List<LucianBarDatum> _buildBars(AccountingSummaryReport acc) {
    if (acc.byClass.isNotEmpty) {
      return [
        for (final cls in acc.byClass.take(7))
          LucianBarDatum(
            shortLabel: cls.className.replaceFirst('Lớp ', ''),
            fullLabel: cls.className,
            value: cls.paidToDate.toDouble(),
            formattedValue: Formatters.money(cls.paidToDate),
            deltaText: cls.billed > 0 ? '${((cls.paidToDate / cls.billed) * 100).round()}%' : null,
          ),
      ];
    }
    return [
      LucianBarDatum(
        shortLabel: 'Thu HP',
        fullLabel: 'Thu học phí',
        value: acc.tuitionIncome.toDouble(),
        formattedValue: Formatters.money(acc.tuitionIncome),
      ),
      LucianBarDatum(
        shortLabel: 'Lương',
        fullLabel: 'Chi lương',
        value: acc.payrollOutflow.toDouble(),
        formattedValue: Formatters.money(acc.payrollOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: 'V.Hành',
        fullLabel: 'Chi vận hành',
        value: acc.operatingOutflow.toDouble(),
        formattedValue: Formatters.money(acc.operatingOutflow),
        isDown: true,
      ),
      LucianBarDatum(
        shortLabel: 'Mua sắm',
        fullLabel: 'Chi mua sắm',
        value: acc.purchaseOutflow.toDouble(),
        formattedValue: Formatters.money(acc.purchaseOutflow),
        isDown: true,
      ),
    ];
  }
}
