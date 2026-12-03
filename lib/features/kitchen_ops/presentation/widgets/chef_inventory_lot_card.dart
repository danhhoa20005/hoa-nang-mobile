import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_ingredient_detail_sheet.dart';
import 'chef_inventory_return_dispose_sheets.dart';

/// Dải cảnh báo tổng hợp kho FEFO (hết hạn, cận hạn, tồn thấp).
class ChefInventoryAlertsStrip extends StatelessWidget {
  const ChefInventoryAlertsStrip({super.key, required this.alerts});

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

/// Thẻ hiển thị một lô tồn kho FEFO kèm nút hoàn trả/hủy lô và chạm mở chi tiết nguyên liệu (`CH07`).
class ChefInventoryLotCard extends StatelessWidget {
  const ChefInventoryLotCard({
    super.key,
    required this.lot,
    required this.ingredient,
    required this.state,
    required this.isKitchenHelper,
    required this.busy,
  });

  final KitchenInventoryLot lot;
  final KitchenIngredient? ingredient;
  final ChefSafetyInventoryState state;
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
    final unitMismatch = ingredient != null && lot.unit.trim().toLowerCase() != ingredient!.unit.trim().toLowerCase();
    final matchingExports = state.transactions
        .where((tx) => tx.type == 'export' && tx.lotAllocations.any((a) => a.inventoryId == lot.id))
        .toList(growable: false);

    return AppCard(
      onTap: () => showChefIngredientDetailSheet(
        context,
        ingredientId: lot.ingredientId,
        fallbackName: lot.ingredientName,
        ingredient: ingredient,
        state: state,
      ),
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
          if (unitMismatch) ...[
            const SizedBox(height: 6),
            const AppStatusChip(
              label: 'Cảnh báo khác đơn vị tính',
              tone: StatusTone.danger,
              icon: Icons.warning_amber_rounded,
              dense: true,
            ),
          ],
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
