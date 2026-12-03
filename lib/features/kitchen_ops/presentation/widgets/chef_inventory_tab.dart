import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_ingredient_sheet.dart';
import 'chef_inventory_import_export_sheets.dart';
import 'chef_inventory_return_dispose_sheets.dart';

/// Nhánh 2 của Tab 3: Kho FEFO, cảnh báo hết hạn/tồn thấp (**Lucian #072**), danh sách lô & nhật ký giao dịch.
class ChefInventoryTab extends StatelessWidget {
  const ChefInventoryTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefSafetyInventoryState state;
  final bool isKitchenHelper;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final busy = state.submitStatus == SubmitStatus.submitting;
    final alerts = state.inventoryAlerts;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Lô tồn', value: '${state.inventoryLots.length}', accentColor: theme.colorScheme.primary),
            HnStatItem(
              label: 'Cảnh báo',
              value: '${alerts.totalCount}',
              accentColor: alerts.expiredItems.isNotEmpty
                  ? sem.danger
                  : (alerts.totalCount > 0 ? sem.warning : sem.success),
            ),
            HnStatItem(label: 'Giao dịch', value: '${state.transactions.length}', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (alerts.totalCount > 0) ...[_AlertsStrip(alerts: alerts), const SizedBox(height: AppSpacing.sm)],
        if (!isKitchenHelper) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: 'Nhập kho',
                icon: Icons.move_to_inbox_rounded,
                expand: false,
                onPressed: busy || state.ingredients.isEmpty
                    ? null
                    : () => showImportInventorySheet(
                        context,
                        bloc: bloc,
                        ingredients: state.ingredients,
                        suppliers: state.suppliers,
                      ),
              ),
              AppButton(
                label: 'Xuất bếp FEFO',
                icon: Icons.outbox_rounded,
                variant: AppButtonVariant.tonal,
                expand: false,
                onPressed: busy || state.ingredients.isEmpty
                    ? null
                    : () => showExportInventorySheet(context, bloc: bloc, ingredients: state.ingredients),
              ),
              AppButton(
                label: '+ Nguyên liệu',
                icon: Icons.egg_alt_outlined,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: busy ? null : () => showCreateIngredientSheet(context, bloc: bloc),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        AppSectionHeader(title: 'Danh sách lô tồn kho (${state.inventoryLots.length})'),
        if (state.inventoryLots.isEmpty)
          AppCard(
            child: Text(
              'Chưa có lô nguyên liệu nào trong kho.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final lot in state.inventoryLots) ...[
            _InventoryLotCard(lot: lot, transactions: state.transactions, isKitchenHelper: isKitchenHelper, busy: busy),
            const SizedBox(height: AppSpacing.sm),
          ],
        AppSectionHeader(title: 'Giao dịch kho gần đây (${state.transactions.length})'),
        if (state.transactions.isEmpty)
          AppCard(
            child: Text(
              'Chưa có giao dịch nhập/xuất kho.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final tx in state.transactions.take(15)) ...[
            _TransactionTile(tx: tx),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _AlertsStrip extends StatelessWidget {
  const _AlertsStrip({required this.alerts});

  final KitchenInventoryAlerts alerts;

  @override
  Widget build(BuildContext context) {
    final summaryParts = <String>[
      if (alerts.expiredItems.isNotEmpty) '${alerts.expiredItems.length} lô hết hạn',
      if (alerts.expiringItems.isNotEmpty) '${alerts.expiringItems.length} lô cận date',
      if (alerts.lowStockAlerts.isNotEmpty) '${alerts.lowStockAlerts.length} nguyên liệu tồn thấp',
    ];
    final details = alerts.lowStockAlerts
        .take(5)
        .map(
          (low) =>
              '• ${low.name}: còn ${low.currentStock} ${KitchenIngredient.unitLabel(low.unit)} '
              '(ngưỡng ${low.minStockAlert})',
        )
        .join('\n');

    return LucianInlineAlert(
      tone: alerts.expiredItems.isNotEmpty ? LucianAlertTone.danger : LucianAlertTone.warning,
      title: 'Cảnh báo kho FEFO (${alerts.totalCount})',
      message: summaryParts.join(' · '),
      details: details.isEmpty ? null : details,
      detailsLabel: 'Xem nguyên liệu tồn thấp',
    );
  }
}

class _InventoryLotCard extends StatelessWidget {
  const _InventoryLotCard({
    required this.lot,
    required this.transactions,
    required this.isKitchenHelper,
    required this.busy,
  });

  final KitchenInventoryLot lot;
  final List<KitchenInventoryTransaction> transactions;
  final bool isKitchenHelper;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final tone = switch (lot.status) {
      'available' => StatusTone.success,
      'near_expiry' => StatusTone.warning,
      'expired' || 'disposed' => StatusTone.danger,
      _ => StatusTone.neutral,
    };

    final matchingExports = transactions
        .where((tx) => tx.type == 'export' && tx.lotAllocations.any((a) => a.inventoryId == lot.id))
        .toList(growable: false);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(lot.ingredientName, style: theme.textTheme.titleMedium),
            subtitle: Text(
              'Lô ${lot.batchNumber} · HSD: ${Formatters.date(lot.expiryDate)}'
              '${lot.storageLocation.isNotEmpty ? ' · ${lot.storageLocation}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: lot.statusLabel, tone: tone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tồn kho: ${lot.quantity} ${KitchenIngredient.unitLabel(lot.unit)}'
            '${lot.supplierName.isNotEmpty ? ' · NCC: ${lot.supplierName}' : ''}',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (!isKitchenHelper && (lot.canReturn || lot.canDispose)) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (lot.canReturn)
                  AppButton(
                    label: 'Hoàn trả kho',
                    icon: Icons.undo_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: busy
                        ? null
                        : () => showReturnInventoryLotSheet(
                            context,
                            bloc: bloc,
                            lot: lot,
                            exportTransactions: matchingExports,
                          ),
                  ),
                if (lot.canDispose)
                  AppButton(
                    label: 'Hủy lô',
                    icon: Icons.delete_outline_rounded,
                    variant: AppButtonVariant.danger,
                    expand: false,
                    onPressed: busy ? null : () => showDisposeInventoryLotDialog(context, bloc: bloc, lot: lot),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final KitchenInventoryTransaction tx;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = switch (tx.type) {
      'import' || 'return' => StatusTone.success,
      'export' => StatusTone.info,
      'spoilage' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          '${tx.ingredientName} (${tx.quantity} ${KitchenIngredient.unitLabel(tx.unit)})',
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${Formatters.dateTime(tx.createdAt)}'
          '${tx.reason.isNotEmpty ? ' · ${tx.reason}' : ''}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: AppStatusChip(label: tx.typeLabel, tone: tone, dense: true),
      ),
    );
  }
}
