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
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Phân mục 2 của Tab Học phí: Công nợ quá hạn (kèm nhắc nợ) & Biểu phí mẫu (**Lucian #044**).
class TuitionDebtsSchedulesTab extends StatelessWidget {
  const TuitionDebtsSchedulesTab({
    super.key,
    required this.state,
    required this.onRemindDebts,
    required this.onAddOrEditSchedule,
    required this.onDeleteSchedule,
    required this.onCollectDebt,
  });

  final AccountantTuitionState state;
  final ValueChanged<bool> onRemindDebts;
  final ValueChanged<FeeScheduleEntry?> onAddOrEditSchedule;
  final ValueChanged<FeeScheduleEntry> onDeleteSchedule;
  final ValueChanged<AccountantInvoice> onCollectDebt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final debts = state.debtReport;
    final isClosed = state.isPeriodClosed;
    final busy = state.submitStatus.name == 'submitting';
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCardHeader(
                title: Text('Tổng hợp công nợ kỳ ${state.month.periodKey}', style: theme.textTheme.titleSmall),
                trailing: AppStatusChip(
                  dense: true,
                  label: '${debts?.totalInvoices ?? 0} hóa đơn',
                  tone: (debts?.overdueDebt ?? 0) > 0 ? StatusTone.danger : StatusTone.warning,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              MoneyRow(label: 'Tổng công nợ còn lại', value: Formatters.money(debts?.totalDebt ?? 0), emphasize: true),
              MoneyRow(
                label: 'Trong đó quá hạn',
                value: Formatters.money(debts?.overdueDebt ?? 0),
                valueColor: semantic.danger,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppButton(
                    label: 'Nhắc tất cả nợ',
                    icon: Icons.notifications_active_outlined,
                    expand: false,
                    loading: busy,
                    onPressed: (debts == null || debts.totalInvoices == 0) ? null : () => onRemindDebts(false),
                  ),
                  AppButton(
                    label: 'Chỉ nhắc quá hạn',
                    icon: Icons.warning_amber_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: busy,
                    onPressed: (debts == null || debts.overdueDebt == 0) ? null : () => onRemindDebts(true),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppSectionHeader(title: 'Danh sách công nợ (${debts?.items.length ?? 0})'),
        if (debts == null || debts.items.isEmpty)
          const AppEmptyState(
            title: 'Không còn công nợ trong kỳ này',
            message: 'Tất cả hóa đơn hợp lệ đã được thanh toán đủ.',
            icon: Icons.check_circle_outline_rounded,
          )
        else
          HnGroupedCard(
            children: [
              for (final item in debts.items)
                HnGroupedRow(
                  title: item.invoice.studentName,
                  subtitle:
                      '${item.invoice.className} · Hạn ${Formatters.date(item.invoice.dueDate)} · Nợ ${Formatters.money(item.remainingAmount)}',
                  icon: item.overdue ? Icons.warning_amber_rounded : Icons.receipt_long_outlined,
                  tintContainer: item.overdue ? dBg : wBg,
                  tintForeground: item.overdue ? dFg : wFg,
                  trailing: AppStatusChip(
                    dense: true,
                    label: item.overdue ? 'Quá hạn' : 'Còn nợ',
                    tone: item.overdue ? StatusTone.danger : StatusTone.warning,
                  ),
                  showChevron: true,
                  onTap: () => onCollectDebt(item.invoice),
                ),
            ],
          ),
        AppSectionHeader(
          title: 'Biểu phí mẫu (${state.feeSchedules.length})',
          actionLabel: isClosed ? null : '+ Thêm mức thu',
          onAction: isClosed ? null : () => onAddOrEditSchedule(null),
        ),
        if (state.feeSchedules.isEmpty) ...[
          AppEmptyState(
            title: 'Chưa có biểu phí cho kỳ ${state.month.periodKey}',
            message: 'Thiết lập mức thu mẫu theo lớp để lập hóa đơn nhanh và chính xác.',
            icon: Icons.table_chart_outlined,
            action: isClosed
                ? null
                : AppButton(
                    label: 'Tạo biểu phí mẫu',
                    icon: Icons.add_rounded,
                    expand: false,
                    onPressed: () => onAddOrEditSchedule(null),
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianAccordion(
            initialOpenIndex: null,
            items: [
              LucianAccordionItem(
                title: 'Quy tắc áp dụng biểu phí & miễn giảm',
                subtitle: 'Hướng dẫn kế toán lập hóa đơn hàng loạt',
                body: Text(
                  'Biểu phí theo từng lớp được ưu tiên hơn mức chung toàn trường. Khi kỳ kế toán đã chốt sổ, biểu phí không thể sửa hoặc xóa để bảo toàn đối chiếu.',
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted, height: 1.45),
                ),
              ),
            ],
          ),
        ] else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final schedule in state.feeSchedules)
                LucianAccordionItem(
                  title: schedule.scopeLabel,
                  subtitle: 'Hạn đóng mặc định: ${Formatters.date(schedule.dueDate)}',
                  trailingBadge: AppStatusChip(
                    dense: true,
                    label: Formatters.money(schedule.totalAmount),
                    tone: StatusTone.primary,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MoneyRow(label: 'Học phí chính', value: Formatters.money(schedule.tuitionBase)),
                      MoneyRow(label: 'Tiền ăn', value: Formatters.money(schedule.mealFee)),
                      if (schedule.busFee > 0) MoneyRow(label: 'Tiền xe', value: Formatters.money(schedule.busFee)),
                      if (schedule.extraFee > 0)
                        MoneyRow(label: 'Khoản khác', value: Formatters.money(schedule.extraFee)),
                      if (schedule.discount > 0)
                        MoneyRow(label: 'Giảm trừ', value: '-${Formatters.money(schedule.discount)}'),
                      if (!isClosed) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => onAddOrEditSchedule(schedule),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Sửa'),
                            ),
                            TextButton.icon(
                              onPressed: () => onDeleteSchedule(schedule),
                              icon: Icon(Icons.delete_outline_rounded, size: 18, color: semantic.danger),
                              label: Text('Xóa', style: TextStyle(color: semantic.danger)),
                            ),
                          ],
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
