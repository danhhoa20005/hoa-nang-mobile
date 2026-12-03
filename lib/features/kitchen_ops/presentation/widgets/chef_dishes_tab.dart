import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_dish_editor_sheet.dart';
import 'chef_meal_dish_detail_sheet.dart';

/// Nhánh 2 của Tab 2: Danh mục món ăn tìm kiếm được, gắn thẻ dị nguyên & dinh dưỡng (`CH02`/`CH03`).
class ChefDishesTab extends StatefulWidget {
  const ChefDishesTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefMenusState state;
  final bool isKitchenHelper;

  @override
  State<ChefDishesTab> createState() => _ChefDishesTabState();
}

class _ChefDishesTabState extends State<ChefDishesTab> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefMenusBloc>();
    final busy = widget.state.submitStatus == SubmitStatus.submitting;
    final hasFilter = _searchCtrl.text.trim().isNotEmpty || widget.state.dishCategory != null;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: 'Tìm kiếm món ăn...',
          onChanged: (q) => bloc.add(ChefDishesFiltered(search: q, category: widget.state.dishCategory)),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: 'Tất cả',
                selected: widget.state.dishCategory == null,
                onSelected: (_) => bloc.add(ChefDishesFiltered(search: _searchCtrl.text)),
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final code in KitchenDishCategoryCatalog.codes) ...[
                AppFilterChip(
                  label: KitchenDishCategoryCatalog.label(code),
                  selected: widget.state.dishCategory == code,
                  onSelected: (_) => bloc.add(ChefDishesFiltered(search: _searchCtrl.text, category: code)),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!widget.isKitchenHelper) ...[
          AppButton(
            label: 'Thêm món ăn mới',
            icon: Icons.add_rounded,
            onPressed: busy ? null : () => showChefDishEditorSheet(context, bloc: bloc),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.state.dishes.isEmpty)
          hasFilter
              ? AppFilterEmptyState(
                  title: 'Không tìm thấy món ăn phù hợp',
                  message: 'Thử xóa từ khóa hoặc đổi nhóm món để xem toàn bộ danh mục.',
                  clearLabel: 'Xóa bộ lọc',
                  onClearFilter: () {
                    _searchCtrl.clear();
                    bloc.add(const ChefDishesFiltered());
                  },
                )
              : const AppEmptyState(title: 'Chưa có món ăn trong danh mục', icon: Icons.restaurant_menu_rounded)
        else
          for (final dish in widget.state.dishes) ...[
            _DishCard(dish: dish, isKitchenHelper: widget.isKitchenHelper, busy: busy),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({required this.dish, required this.isKitchenHelper, required this.busy});

  final KitchenDish dish;
  final bool isKitchenHelper;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<ChefMenusBloc>();
    return AppCard(
      onTap: () => showChefDishDetailSheet(context, dish: dish),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(dish.name, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${KitchenDishCategoryCatalog.label(dish.category)} · ${dish.servingSizeGram.round()}g/suất'
              '${dish.ingredients.isNotEmpty ? ' · ${dish.ingredients.length} nguyên liệu' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: dish.calories > 0
                ? AppStatusChip(label: '${dish.calories.round()} kcal', tone: StatusTone.primary, dense: true)
                : const AppStatusChip(label: 'Chi tiết', tone: StatusTone.neutral, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (!dish.hasNutritionData)
                const AppStatusChip(label: 'Chưa có dữ liệu dinh dưỡng', tone: StatusTone.neutral, dense: true)
              else ...[
                if (dish.protein > 0) AppStatusChip(label: 'Đạm ${dish.protein}g', tone: StatusTone.info, dense: true),
                if (dish.fat > 0) AppStatusChip(label: 'Béo ${dish.fat}g', tone: StatusTone.warning, dense: true),
                if (dish.carbs > 0) AppStatusChip(label: 'Bột ${dish.carbs}g', tone: StatusTone.neutral, dense: true),
              ],
              for (final a in dish.allergens)
                AppStatusChip(
                  label: KitchenAllergenCatalog.label(a),
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
            ],
          ),
          if (!isKitchenHelper) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppButton(
                  label: 'Chỉnh sửa',
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy ? null : () => showChefDishEditorSheet(context, bloc: bloc, existing: dish),
                ),
                AppButton(
                  label: 'Xóa',
                  icon: Icons.delete_outline_rounded,
                  variant: AppButtonVariant.danger,
                  expand: false,
                  onPressed: busy ? null : () => _confirmDelete(context, bloc),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ChefMenusBloc bloc) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Xóa món "${dish.name}"?',
      message: 'Nếu món đã nằm trong thực đơn cũ, hệ thống sẽ chuyển sang ngừng sử dụng để giữ lịch sử dị ứng.',
      confirmLabel: 'Xác nhận xóa',
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(ChefDishDeleted(dish.id));
  }
}
