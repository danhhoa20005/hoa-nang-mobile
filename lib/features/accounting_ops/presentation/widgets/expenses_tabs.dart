import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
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
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final orders = state.expenseOrders;
    final recorded = state.purchaseExpenses;
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Đơn đã giao chờ chi (${orders.length})', topPadding: 0),
        if (orders.isEmpty)
          const AppEmptyState(
            title: 'Không có đơn mua sắm chờ thanh toán',
            message: 'Mọi đơn đã giao đều đã được ghi chi đầy đủ.',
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
                      'Ngày đặt: ${Formatters.date(order.orderDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                    trailing: const AppStatusChip(dense: true, label: 'Đã giao', tone: StatusTone.info),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  MoneyRow(label: 'Tổng đơn', value: Formatters.money(order.totalAmount)),
                  MoneyRow(label: 'Đã chi', value: Formatters.money(order.paidAmount)),
                  MoneyRow(
                    label: 'Còn phải chi',
                    value: Formatters.money(order.remainingAmount),
                    emphasize: true,
                    valueColor: semantic.danger,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: isClosed ? 'Kỳ kế toán đã khóa' : 'Ghi nhận chi mua sắm',
                    icon: Icons.payments_outlined,
                    onPressed: isClosed ? null : () => onRecordPurchaseExpense(order),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        AppSectionHeader(title: 'Sổ chi mua sắm kỳ ${state.month.periodKey} (${recorded?.count ?? 0})'),
        if (recorded != null && recorded.count > 0) ...[
          AppCard(
            color: theme.colorScheme.surfaceContainerLow,
            child: MoneyRow(label: 'Tổng đã chi trong kỳ', value: Formatters.money(recorded.total), emphasize: true),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (recorded == null || recorded.items.isEmpty)
          const AppEmptyState(title: 'Chưa có chứng từ chi mua sắm trong kỳ', icon: Icons.receipt_long_outlined)
        else
          HnGroupedCard(
            children: [
              for (final item in recorded.items)
                HnGroupedRow(
                  title: '${item.orderCode} · ${item.supplierName}',
                  subtitle:
                      '${Formatters.date(item.paidAt)} · CT ${item.documentNumber} · ${AccountingStatusHelpers.paymentMethodLabel(item.method)}'
                      '${item.transactionRef.isNotEmpty ? ' · GD ${item.transactionRef}' : ''}',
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
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final requests = state.operatingRequests;
    final expenses = state.operatingExpenses;
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Đề xuất chi vận hành (${requests.length})', style: theme.textTheme.titleMedium)),
            AppButton(
              label: 'Tạo đề xuất',
              icon: Icons.add_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: onCreateRequest,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (requests.isEmpty)
          const AppEmptyState(
            title: 'Chưa có đề xuất chi vận hành',
            message: 'Tạo đề xuất chi điện, nước, bảo trì để Ban Giám hiệu phê duyệt trước khi chi.',
            icon: Icons.assignment_outlined,
          )
        else
          for (final req in requests) ...[
            _OperatingRequestCard(
              request: req,
              isPeriodClosed: isClosed,
              onDisburse: () => onDisburseRequest(req),
              onTap: onTapOperatingRequest == null ? null : () => onTapOperatingRequest!(req),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        AppSectionHeader(title: 'Sổ chi vận hành ${state.month.displayLabel} (${expenses?.count ?? 0})'),
        if (expenses != null && expenses.count > 0) ...[
          AppCard(
            color: theme.colorScheme.surfaceContainerLow,
            child: MoneyRow(label: 'Tổng chi vận hành tháng', value: Formatters.money(expenses.total), emphasize: true),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (expenses == null || expenses.items.isEmpty)
          const AppEmptyState(title: 'Chưa có khoản chi vận hành trong tháng', icon: Icons.receipt_outlined)
        else
          HnGroupedCard(
            children: [
              for (final item in expenses.items)
                HnGroupedRow(
                  title: item.payee,
                  subtitle:
                      '${AccountingStatusHelpers.operatingCategoryLabel(item.category)} · ${Formatters.date(item.paidAt)} · CT ${item.documentNumber}',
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
    required this.onDisburse,
    this.onTap,
  });

  final OperatingExpenseRequestItem request;
  final bool isPeriodClosed;
  final VoidCallback onDisburse;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.requestStatus(request.status);
    // SECURITY: Chỉ giải ngân khoản đã được Ban Giám hiệu duyệt (`approved`) và kỳ đang mở.
    final canDisburse = request.canDisburse && !isPeriodClosed;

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
          MoneyRow(label: 'Số tiền đề xuất', value: Formatters.money(request.amount), emphasize: true),
          if (request.reviewNote.isNotEmpty)
            Text(
              'Ý kiến duyệt: ${request.reviewNote}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          if (request.status == 'approved') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: isPeriodClosed ? 'Kỳ kế toán đã khóa' : 'Chi khoản đã duyệt',
              icon: Icons.payments_outlined,
              onPressed: canDisburse ? onDisburse : null,
            ),
          ],
        ],
      ),
    );
  }
}
