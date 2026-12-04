import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Thẻ kê chi tiết các khoản thu của 1 hóa đơn học phí (`AC04`).
class AccountantInvoiceBreakdownCard extends StatelessWidget {
  const AccountantInvoiceBreakdownCard({super.key, required this.invoice});

  final AccountantInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return AppCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.acctFeeBreakdownTitle, style: theme.textTheme.titleSmall),
          const Divider(height: AppSpacing.md),
          MoneyRow(label: l10n.acctTuitionBaseLabel, value: Formatters.money(invoice.tuitionBase)),
          MoneyRow(label: l10n.acctMealFeeLabel, value: Formatters.money(invoice.mealFee)),
          if (invoice.busFee > 0) MoneyRow(label: l10n.acctBusFeeFullLabel, value: Formatters.money(invoice.busFee)),
          if (invoice.extraFee > 0) MoneyRow(label: l10n.acctOtherFeeLabel, value: Formatters.money(invoice.extraFee)),
          for (final item in invoice.additionalItems) MoneyRow(label: item.name, value: Formatters.money(item.amount)),
          if (invoice.discount > 0)
            MoneyRow(
              label: l10n.acctDiscountLabel,
              value: '-${Formatters.money(invoice.discount)}',
              valueColor: semantic.success,
            ),
          const Divider(height: AppSpacing.md),
          MoneyRow(label: l10n.acctKpiTotalBilled, value: Formatters.money(invoice.totalAmount), emphasize: true),
          MoneyRow(
            label: l10n.acctCollectedShort,
            value: Formatters.money(invoice.paidAmount),
            valueColor: semantic.success,
          ),
          MoneyRow(
            label: l10n.acctRemainingToCollect,
            value: Formatters.money(invoice.remainingAmount),
            emphasize: true,
            valueColor: invoice.remainingAmount > 0 ? semantic.danger : semantic.success,
          ),
          if (invoice.dueDate != null)
            InfoRow(icon: Icons.event_outlined, label: l10n.acctDueDateLabel, value: Formatters.date(invoice.dueDate)),
          if (invoice.note.isNotEmpty)
            InfoRow(icon: Icons.notes_rounded, label: l10n.acctNoteLabel, value: invoice.note),
        ],
      ),
    );
  }
}

/// Dòng hiển thị 1 bản ghi điều chỉnh hóa đơn (`GET /finance/tuition/:id/adjustments`).
class AccountantInvoiceAdjustmentRow extends StatelessWidget {
  const AccountantInvoiceAdjustmentRow({super.key, required this.record});

  final InvoiceAdjustmentRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.adjustmentType(record.type);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(label, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${record.recordedByName.isNotEmpty ? '${record.recordedByName} · ' : ''}${Formatters.dateTime(record.createdAt ?? record.paidAt)}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: Formatters.money(record.amount), tone: tone, icon: icon),
          ),
          if (record.reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.acctReasonWithText(record.reason), style: theme.textTheme.bodySmall),
          ],
          if (record.beforeTotal != null && record.afterTotal != null)
            Text(
              l10n.acctInvoiceTotalTransition(
                Formatters.money(record.beforeTotal),
                Formatters.money(record.afterTotal),
              ),
              style: theme.textTheme.labelSmall?.copyWith(color: semantic.muted),
            ),
        ],
      ),
    );
  }
}
