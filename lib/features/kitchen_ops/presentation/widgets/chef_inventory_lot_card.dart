import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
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
    final l10n = context.l10n;
    final summaryParts = <String>[
      if (alerts.expiredItems.isNotEmpty) l10n.kitchAlertExpiredLots(alerts.expiredItems.length),
      if (alerts.expiringItems.isNotEmpty) l10n.kitchAlertExpiringLots(alerts.expiringItems.length),
      if (alerts.lowStockAlerts.isNotEmpty) l10n.kitchAlertLowStockCount(alerts.lowStockAlerts.length),
    ];
    final details = alerts.lowStockAlerts
        .take(5)
        .map(
          (low) => l10n.kitchAlertLowStockBullet(
            low.name,
            low.currentStock,
            KitchenIngredient.unitLabel(low.unit),
            low.minStockAlert,
          ),
        )
        .join('\n');

    return LucianInlineAlert(
      tone: alerts.expiredItems.isNotEmpty ? LucianAlertTone.danger : LucianAlertTone.warning,
      title: l10n.kitchFefoAlertsTitle(alerts.totalCount),
      message: summaryParts.join(' · '),
      details: details.isEmpty ? null : details,
      detailsLabel: l10n.kitchViewLowStockLabel,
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
    final l10n = context.l10n;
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
              '${l10n.kitchLotBatchExpiry(lot.batchNumber, Formatters.date(lot.expiryDate))}'
              '${lot.storageLocation.isNotEmpty ? ' · ${lot.storageLocation}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: lot.statusLabel, tone: tone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${l10n.kitchLotStockQty(lot.quantity, KitchenIngredient.unitLabel(lot.unit))}'
            '${lot.supplierName.isNotEmpty ? l10n.kitchLotSupplierSuffix(lot.supplierName) : ''}',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (unitMismatch) ...[
            const SizedBox(height: AppSpacing.xs),
            AppStatusChip(
              label: l10n.kitchUnitMismatchWarn,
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
                    label: l10n.kitchBtnReturnLot,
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
                    label: l10n.kitchBtnDisposeLot,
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
