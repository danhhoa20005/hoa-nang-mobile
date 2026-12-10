import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Phân mục 2 của Tab Chi & Lương: Chi mua sắm (đơn đã giao chờ thanh toán + sổ chi kỳ).
class PurchaseExpensesTab extends StatelessWidget {
  const PurchaseExpensesTab({
    super.key,
    required this.state,
    required this.onRecordPurchaseExpense,
    this.onTapPurchaseExpense,
    this.onTapOrder,
  });

  final AccountantExpensesState state;
  final ValueChanged<ExpenseOrderItem> onRecordPurchaseExpense;
  final ValueChanged<PurchaseExpenseRecord>? onTapPurchaseExpense;
  final ValueChanged<ExpenseOrderItem>? onTapOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final writeLocked = isClosed || !state.canMutate;
    final orders = state.expenseOrders;
    final recorded = state.purchaseExpenses;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.acctDeliveredOrdersCount(orders.length), topPadding: 0),
        if (orders.isEmpty)
          AppEmptyState(
            title: l10n.acctNoPendingOrdersTitle,
            message: l10n.acctNoPendingOrdersMsg,
            icon: Icons.shopping_bag_outlined,
          )
        else
          for (final order in orders) ...[
            AppCard(
              onTap: onTapOrder == null ? null : () => onTapOrder!(order),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: Text('${order.orderCode} · ${order.supplierName}', style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      l10n.acctOrderDateLine(Formatters.date(order.orderDate)),
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                    trailing: AppStatusChip(dense: true, label: l10n.acctDeliveredBadge, tone: StatusTone.info),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  MoneyRow(label: l10n.acctOrderTotalLabel, value: Formatters.money(order.totalAmount)),
                  MoneyRow(label: l10n.acctMeterPaid, value: Formatters.money(order.paidAmount)),
                  MoneyRow(
                    label: l10n.acctRemainingToPayLabel,
                    value: Formatters.money(order.remainingAmount),
                    emphasize: true,
                    valueColor: semantic.danger,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: isClosed ? l10n.acctPeriodClosedChip : l10n.acctRecordPurchaseExpense,
                    icon: Icons.payments_outlined,
                    onPressed: writeLocked ? null : () => onRecordPurchaseExpense(order),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        AppSectionHeader(title: l10n.acctPurchaseLedgerHeader(state.month.periodKey, recorded?.count ?? 0)),
        if (recorded != null && recorded.count > 0) ...[
          AppCard(
            color: theme.colorScheme.surfaceContainerLow,
            child: MoneyRow(
              label: l10n.acctTotalPaidInPeriod,
              value: Formatters.money(recorded.total),
              emphasize: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (recorded == null || recorded.items.isEmpty)
          AppEmptyState(title: l10n.acctNoPurchaseVouchersPeriod, icon: Icons.receipt_long_outlined)
        else
          HnGroupedCard(
            children: [
              for (final item in recorded.items)
                HnGroupedRow(
                  title: '${item.orderCode} · ${item.supplierName}',
                  subtitle:
                      '${Formatters.date(item.paidAt)}${l10n.acctDocShort(item.documentNumber)} · ${AccountingStatusHelpers.paymentMethodLabel(item.method)}'
                      '${item.transactionRef.isNotEmpty ? l10n.acctTxnRefShort(item.transactionRef) : ''}',
                  icon: Icons.shopping_bag_outlined,
                  tintContainer: dBg,
                  tintForeground: dFg,
                  showChevron: onTapPurchaseExpense != null,
                  onTap: onTapPurchaseExpense == null ? null : () => onTapPurchaseExpense!(item),
                  trailing: Text(
                    Formatters.money(item.amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: semantic.danger,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Phân mục 3 của Tab Chi & Lương: Chi vận hành (Đề xuất chi + Giải ngân khoản đã duyệt + Sổ chi tháng).
class OperatingExpensesTab extends StatelessWidget {
  const OperatingExpensesTab({
    super.key,
    required this.state,
    required this.onCreateRequest,
    required this.onDisburseRequest,
    this.onTapOperatingExpense,
    this.onTapOperatingRequest,
  });

  final AccountantExpensesState state;
  final VoidCallback onCreateRequest;
  final ValueChanged<OperatingExpenseRequestItem> onDisburseRequest;
  final ValueChanged<OperatingExpenseRecord>? onTapOperatingExpense;
  final ValueChanged<OperatingExpenseRequestItem>? onTapOperatingRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final writeLocked = isClosed || !state.canMutate;
    final requests = state.operatingRequests;
    final expenses = state.operatingExpenses;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.acctOperatingRequestsCount(requests.length), style: theme.textTheme.titleMedium)),
            AppButton(
              label: l10n.acctCreateProposalBtn,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: state.canMutate ? onCreateRequest : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (requests.isEmpty)
          AppEmptyState(
            title: l10n.acctNoOperatingRequestsTitle,
            message: l10n.acctNoOperatingRequestsMsg,
            icon: Icons.assignment_outlined,
          )
        else
          for (final req in requests) ...[
            _OperatingRequestCard(
              request: req,
              isPeriodClosed: isClosed,
              writeLocked: writeLocked,
              onDisburse: () => onDisburseRequest(req),
              onTap: onTapOperatingRequest == null ? null : () => onTapOperatingRequest!(req),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        AppSectionHeader(title: l10n.acctOperatingLedgerHeader(state.month.displayLabel, expenses?.count ?? 0)),
        if (expenses != null && expenses.count > 0) ...[
          AppCard(
            color: theme.colorScheme.surfaceContainerLow,
            child: MoneyRow(
              label: l10n.acctTotalOperatingMonth,
              value: Formatters.money(expenses.total),
              emphasize: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (expenses == null || expenses.items.isEmpty)
          AppEmptyState(title: l10n.acctNoOperatingExpensesMonth, icon: Icons.receipt_outlined)
        else
          HnGroupedCard(
            children: [
              for (final item in expenses.items)
                HnGroupedRow(
                  title: item.payee,
                  subtitle:
                      '${AccountingStatusHelpers.operatingCategoryLabel(item.category)} · ${Formatters.date(item.paidAt)}${l10n.acctDocShort(item.documentNumber)}',
                  icon: Icons.receipt_outlined,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  showChevron: onTapOperatingExpense != null,
                  onTap: onTapOperatingExpense == null ? null : () => onTapOperatingExpense!(item),
                  trailing: Text(
                    Formatters.money(item.amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: semantic.danger,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _OperatingRequestCard extends StatelessWidget {
  const _OperatingRequestCard({
    required this.request,
    required this.isPeriodClosed,
    required this.writeLocked,
    required this.onDisburse,
    this.onTap,
  });

  final OperatingExpenseRequestItem request;
  final bool isPeriodClosed;
  final bool writeLocked;
  final VoidCallback onDisburse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.requestStatus(request.status);
    // SECURITY: Chỉ giải ngân khoản đã được Ban Giám hiệu duyệt (`approved`), kỳ đang mở và không khóa recovery.
    final canDisburse = request.canDisburse && !writeLocked;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(request.payee, style: theme.textTheme.titleSmall),
            subtitle: Text(
              AccountingStatusHelpers.operatingCategoryLabel(request.category),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(request.description, style: theme.textTheme.bodyMedium),
          MoneyRow(label: l10n.acctProposedAmountLabel, value: Formatters.money(request.amount), emphasize: true),
          if (request.reviewNote.isNotEmpty)
            Text(
              l10n.acctReviewCommentLine(request.reviewNote),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          if (request.status == 'approved') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: isPeriodClosed ? l10n.acctPeriodClosedChip : l10n.acctDisburseApprovedAction,
              icon: Icons.payments_outlined,
              onPressed: canDisburse ? onDisburse : null,
            ),
          ],
        ],
      ),
    );
  }
}
