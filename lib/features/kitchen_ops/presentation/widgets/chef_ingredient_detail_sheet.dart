import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Mở bottom sheet chi tiết nguyên liệu & danh sách lô tồn kho thật (`CH07`).
///
/// Không tự dựng hạn sử dụng khi nguyên liệu không có lô nào; cảnh báo rõ nếu
/// có lô lệch đơn vị tính so với nguyên liệu chuẩn.
Future<void> showChefIngredientDetailSheet(
  BuildContext context, {
  required String ingredientId,
  required String fallbackName,
  required ChefSafetyInventoryState state,
  KitchenIngredient? ingredient,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ChefIngredientDetailBody(
      ingredientId: ingredientId,
      fallbackName: fallbackName,
      state: state,
      ingredient: ingredient,
    ),
  );
}

class _ChefIngredientDetailBody extends StatelessWidget {
  const _ChefIngredientDetailBody({
    required this.ingredientId,
    required this.fallbackName,
    required this.state,
    this.ingredient,
  });

  final String ingredientId;
  final String fallbackName;
  final ChefSafetyInventoryState state;
  final KitchenIngredient? ingredient;

  KitchenIngredient? _resolveIngredient() {
    if (ingredient != null) return ingredient;
    for (final item in state.ingredients) {
      if (item.id == ingredientId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final master = _resolveIngredient();
    final lots = state.inventoryLots.where((l) => l.ingredientId == ingredientId).toList(growable: false);
    final activeLots = lots
        .where((l) => l.quantity > 0 && l.status != 'disposed' && l.status != 'depleted')
        .toList(growable: false);
    final mismatchedLots = master == null
        ? const <KitchenInventoryLot>[]
        : lots.where((l) => l.unit.trim().toLowerCase() != master.unit.trim().toLowerCase()).toList(growable: false);
    final matchingStock = activeLots
        .where((l) => master == null || l.unit.trim().toLowerCase() == master.unit.trim().toLowerCase())
        .fold<double>(0, (sum, l) => sum + l.quantity);
    final recentTxs = state.transactions.where((t) => t.ingredientId == ingredientId).take(20).toList(growable: false);
    final title = master?.name.isNotEmpty == true ? master!.name : fallbackName;
    final unitText = master != null
        ? KitchenIngredient.unitLabel(master.unit)
        : (lots.isNotEmpty ? KitchenIngredient.unitLabel(lots.first.unit) : '');
    final isLowStock =
        (master != null && master.minStockAlert > 0 && matchingStock <= master.minStockAlert) ||
        state.inventoryAlerts.lowStockAlerts.any((a) => a.ingredientId == ingredientId);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              [
                if (master != null && master.code.isNotEmpty) l10n.kitchCodeColon(master.code),
                if (master != null) KitchenIngredient.categoryLabel(master.category),
                if (unitText.isNotEmpty) l10n.kitchStdUnitColon(unitText),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppStatusChip(
                  label: l10n.kitchCurrentStockChip(_fmtQty(matchingStock), unitText),
                  tone: isLowStock ? StatusTone.warning : StatusTone.success,
                  dense: true,
                ),
                if (master != null)
                  AppStatusChip(
                    label: l10n.kitchMinStockChip(_fmtQty(master.minStockAlert), unitText),
                    tone: StatusTone.info,
                    dense: true,
                  ),
                if (mismatchedLots.isNotEmpty)
                  AppStatusChip(
                    label: l10n.kitchUnitMismatchWarn,
                    tone: StatusTone.danger,
                    icon: Icons.warning_amber_rounded,
                    dense: true,
                  ),
              ],
            ),
            if (master != null && master.description.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(master.description.trim(), style: theme.textTheme.bodySmall),
            ],
            if (mismatchedLots.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.danger,
                icon: Icons.warning_amber_rounded,
                title: l10n.kitchUnitMismatchWarn,
                message: l10n.kitchUnitMismatchDetailMsg(
                  mismatchedLots.length,
                  KitchenIngredient.unitLabel(master!.unit),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.kitchIngredientLotsHeader(lots.length),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (lots.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  l10n.kitchIngredientNoLotsMsg,
                  style: theme.textTheme.bodySmall?.copyWith(color: sem.muted),
                ),
              )
            else
              for (final lot in lots) ...[
                _LotDetailTile(
                  lot: lot,
                  unitMismatch: master != null && lot.unit.trim().toLowerCase() != master.unit.trim().toLowerCase(),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.kitchRecentTxHeader(recentTxs.length),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (recentTxs.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(l10n.kitchNoRecentTxMsg, style: theme.textTheme.bodySmall?.copyWith(color: sem.muted)),
              )
            else
              for (final tx in recentTxs) ...[_IngredientTxTile(tx: tx), const SizedBox(height: AppSpacing.xs)],
          ],
        ),
      ),
    );
  }

  static String _fmtQty(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);
}

class _LotDetailTile extends StatelessWidget {
  const _LotDetailTile({required this.lot, required this.unitMismatch});

  final KitchenInventoryLot lot;
  final bool unitMismatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tone = switch (lot.status) {
      'available' => StatusTone.success,
      'near_expiry' => StatusTone.warning,
      'expired' || 'disposed' => StatusTone.danger,
      _ => StatusTone.neutral,
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              l10n.kitchLotPrefix(lot.batchNumber.isEmpty ? '—' : lot.batchNumber),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              l10n.kitchLotDetailSub(
                Formatters.date(lot.expiryDate),
                lot.quantity,
                KitchenIngredient.unitLabel(lot.unit),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: lot.statusLabel, tone: tone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (unitMismatch)
                AppStatusChip(
                  label: l10n.kitchUnitMismatchShort,
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
              if (lot.costPerUnit > 0)
                AppStatusChip(
                  label: l10n.kitchUnitPriceChip(Formatters.money(lot.costPerUnit)),
                  tone: StatusTone.neutral,
                  dense: true,
                ),
              if (lot.supplierName.isNotEmpty)
                AppStatusChip(label: l10n.kitchSupplierChip(lot.supplierName), tone: StatusTone.neutral, dense: true),
              if (lot.storageLocation.isNotEmpty)
                AppStatusChip(label: l10n.kitchLocationChip(lot.storageLocation), tone: StatusTone.info, dense: true),
            ],
          ),
          if (lot.updatedAt != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.kitchUpdatedAtColon(Formatters.dateTime(lot.updatedAt)),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _IngredientTxTile extends StatelessWidget {
  const _IngredientTxTile({required this.tx});

  final KitchenInventoryTransaction tx;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tone = switch (tx.type) {
      'import' || 'return' => StatusTone.success,
      'export' => StatusTone.info,
      'spoilage' => StatusTone.danger,
      _ => StatusTone.neutral,
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xs + 2),
      child: AppCardHeader(
        title: Text(
          '${tx.typeLabel} · ${tx.quantity} ${KitchenIngredient.unitLabel(tx.unit)}',
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: AppReadableText(
          '${Formatters.dateTime(tx.createdAt)}'
          '${tx.batchNumber.isNotEmpty ? ' · ${l10n.kitchLotPrefix(tx.batchNumber)}' : ''}'
          '${tx.reason.isNotEmpty ? ' · ${tx.reason}' : ''}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          preferSingleLine: false,
        ),
        trailing: AppStatusChip(label: tx.typeLabel, tone: tone, dense: true),
      ),
    );
  }
}
