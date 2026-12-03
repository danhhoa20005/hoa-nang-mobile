import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_ingredient_detail_sheet.dart';
import 'chef_ingredient_sheet.dart';
import 'chef_inventory_import_export_sheets.dart';
import 'chef_inventory_lot_card.dart';
import 'chef_kitchen_history_sheet.dart';

enum _InventoryFilter { all, lowStock, expiring, expired }

/// Nhánh 2 của Tab 3: Kho FEFO tìm kiếm/lọc được (`CH06`), drill-down nguyên liệu (`CH07`) & lối mở Lịch sử bếp (`CH11`).
class ChefInventoryTab extends StatefulWidget {
  const ChefInventoryTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefSafetyInventoryState state;
  final bool isKitchenHelper;

  @override
  State<ChefInventoryTab> createState() => _ChefInventoryTabState();
}

class _ChefInventoryTabState extends State<ChefInventoryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _InventoryFilter _filter = _InventoryFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesQuery(KitchenInventoryLot lot, KitchenIngredient? ing) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return lot.ingredientName.toLowerCase().contains(q) ||
        lot.batchNumber.toLowerCase().contains(q) ||
        lot.supplierName.toLowerCase().contains(q) ||
        (ing?.code.toLowerCase().contains(q) ?? false) ||
        (ing?.name.toLowerCase().contains(q) ?? false);
  }

  List<KitchenInventoryLot> _filterLots(Map<String, KitchenIngredient> ingById) {
    final alerts = widget.state.inventoryAlerts;
    final lowIds = alerts.lowStockAlerts.map((a) => a.ingredientId).toSet();
    final expiringIds = alerts.expiringItems.map((l) => l.id).toSet();
    final expiredIds = alerts.expiredItems.map((l) => l.id).toSet();
    return widget.state.inventoryLots
        .where((lot) {
          if (!_matchesQuery(lot, ingById[lot.ingredientId])) return false;
          return switch (_filter) {
            _InventoryFilter.all => true,
            _InventoryFilter.lowStock => lowIds.contains(lot.ingredientId),
            _InventoryFilter.expiring => lot.status == 'near_expiry' || expiringIds.contains(lot.id),
            _InventoryFilter.expired => lot.status == 'expired' || expiredIds.contains(lot.id),
          };
        })
        .toList(growable: false);
  }

  List<KitchenLowStockAlert> _zeroLotLowStocks(Map<String, KitchenIngredient> ingById) {
    if (_filter != _InventoryFilter.lowStock) return const [];
    final lotIngIds = widget.state.inventoryLots.map((l) => l.ingredientId).toSet();
    final q = _query.trim().toLowerCase();
    return widget.state.inventoryAlerts.lowStockAlerts
        .where((a) {
          if (lotIngIds.contains(a.ingredientId)) return false;
          if (q.isEmpty) return true;
          final ing = ingById[a.ingredientId];
          return a.name.toLowerCase().contains(q) ||
              a.code.toLowerCase().contains(q) ||
              (ing?.code.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final busy = state.submitStatus == SubmitStatus.submitting;
    final alerts = state.inventoryAlerts;
    final ingById = {for (final i in state.ingredients) i.id: i};
    final filteredLots = _filterLots(ingById);
    final zeroLotLows = _zeroLotLowStocks(ingById);
    final hasFilter = _query.trim().isNotEmpty || _filter != _InventoryFilter.all;
    final hasAnySourceData = state.inventoryLots.isNotEmpty || alerts.lowStockAlerts.isNotEmpty;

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
            HnStatItem(label: 'Nguyên liệu', value: '${state.ingredients.length}', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.hasPartialLoadErrors) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: 'Một phần dữ liệu kho/ATTP chưa tải đủ',
            message: 'Không tải được: ${state.partialLoadErrors.join(', ')}.',
            action: AppButton(
              label: 'Thử lại',
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: () => bloc.add(const ChefSafetyInventoryRefreshed()),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (alerts.totalCount > 0) ...[ChefInventoryAlertsStrip(alerts: alerts), const SizedBox(height: AppSpacing.sm)],
        if (!widget.isKitchenHelper) ...[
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
                    : () => showExportInventorySheet(
                        context,
                        bloc: bloc,
                        ingredients: state.ingredients,
                        inventoryLots: state.inventoryLots,
                      ),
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
          const SizedBox(height: AppSpacing.sm),
        ],
        AppSearchBar(
          controller: _searchCtrl,
          hint: 'Tìm nguyên liệu, mã hoặc nhà cung cấp...',
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (f, label) in _filterChips) ...[
                AppFilterChip(label: label, selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        AppSectionHeader(title: 'Danh sách lô tồn kho (${filteredLots.length})'),
        if (filteredLots.isEmpty && zeroLotLows.isEmpty)
          hasFilter && hasAnySourceData
              ? AppFilterEmptyState(
                  title: 'Không tìm thấy nguyên liệu phù hợp',
                  message: 'Thử xóa từ khóa hoặc chọn lại bộ lọc kho.',
                  clearLabel: 'Xóa bộ lọc',
                  onClearFilter: () {
                    _searchCtrl.clear();
                    setState(() {
                      _query = '';
                      _filter = _InventoryFilter.all;
                    });
                  },
                )
              : const AppEmptyState(title: 'Chưa có lô nguyên liệu nào trong kho', icon: Icons.inventory_2_outlined)
        else ...[
          for (final lot in filteredLots) ...[
            ChefInventoryLotCard(
              lot: lot,
              ingredient: ingById[lot.ingredientId],
              state: state,
              isKitchenHelper: widget.isKitchenHelper,
              busy: busy,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          for (final low in zeroLotLows) ...[
            AppCard(
              onTap: () => showChefIngredientDetailSheet(
                context,
                ingredientId: low.ingredientId,
                fallbackName: low.name,
                ingredient: ingById[low.ingredientId],
                state: state,
              ),
              child: AppCardHeader(
                title: Text(low.name, style: theme.textTheme.titleMedium),
                subtitle: Text(
                  'Còn ${low.currentStock} ${KitchenIngredient.unitLabel(low.unit)} '
                  '(ngưỡng ${low.minStockAlert}) · Chưa có lô tồn',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: const AppStatusChip(label: 'Sắp hết', tone: StatusTone.warning, dense: true),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          onTap: () => showChefKitchenHistorySheet(
            context,
            initialTab: KitchenHistoryTab.transactions,
            initialDateKey: state.dateKey,
          ),
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: sem.info),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lịch sử bếp', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      'Tra cứu phiếu xuất/nhập kho, sổ kiểm thực 3 bước, mẫu lưu 24h & đối soát ngày',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }

  static const _filterChips = [
    (_InventoryFilter.all, 'Tất cả'),
    (_InventoryFilter.lowStock, 'Sắp hết'),
    (_InventoryFilter.expiring, 'Sắp hết hạn'),
    (_InventoryFilter.expired, 'Hết hạn'),
  ];
}
