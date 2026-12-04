import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';

/// Mở bottom sheet chi tiết món ăn: phân nhóm, độ tuổi, định lượng, công thức, nguyên liệu & dinh dưỡng (`CH03`).
Future<void> showChefDishDetailSheet(BuildContext context, {required KitchenDish dish}) {
  return showAppBottomSheet<void>(context, builder: (_) => _ChefDishDetailBody(dish: dish));
}

class _ChefDishDetailBody extends StatelessWidget {
  const _ChefDishDetailBody({required this.dish});

  final KitchenDish dish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final ageLabels = dish.ageGroup.isEmpty
        ? [l10n.kitchNoAgeGroup]
        : dish.ageGroup.map(KitchenDishAgeGroupCatalog.label).toList(growable: false);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(dish.name, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.kitchDishDetailSubtitle(
                KitchenDishCategoryCatalog.label(dish.category),
                dish.servingSizeGram.round(),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [for (final age in ageLabels) AppStatusChip(label: age, tone: StatusTone.info, dense: true)],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.kitchNutritionPerServingTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  if (!dish.hasNutritionData)
                    Text(
                      l10n.kitchNoNutritionData,
                      style: theme.textTheme.bodyMedium?.copyWith(color: sem.muted, fontWeight: FontWeight.w600),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (dish.calories > 0)
                          AppStatusChip(label: '${dish.calories.round()} kcal', tone: StatusTone.primary, dense: true),
                        if (dish.protein > 0)
                          AppStatusChip(
                            label: l10n.kitchMacroProtein(dish.protein),
                            tone: StatusTone.info,
                            dense: true,
                          ),
                        if (dish.fat > 0)
                          AppStatusChip(label: l10n.kitchMacroFat(dish.fat), tone: StatusTone.warning, dense: true),
                        if (dish.carbs > 0)
                          AppStatusChip(label: l10n.kitchMacroCarbs(dish.carbs), tone: StatusTone.neutral, dense: true),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.kitchAllergenWarningTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  if (dish.allergens.isEmpty)
                    Text(l10n.kitchNoMajorAllergens, style: theme.textTheme.bodySmall?.copyWith(color: sem.muted))
                  else
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final a in dish.allergens)
                          AppStatusChip(
                            label: KitchenAllergenCatalog.label(a),
                            tone: StatusTone.danger,
                            icon: Icons.warning_amber_rounded,
                            dense: true,
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.kitchDishIngredientsTitle(dish.ingredients.length), style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  if (dish.ingredients.isEmpty)
                    Text(l10n.kitchNoIngredientsDeclared, style: theme.textTheme.bodySmall?.copyWith(color: sem.muted))
                  else
                    for (final ing in dish.ingredients)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                        child: Row(
                          children: [
                            Expanded(child: Text('• ${ing.ingredientName}', style: theme.textTheme.bodyMedium)),
                            Text(
                              '${ing.quantity == ing.quantity.roundToDouble() ? ing.quantity.round() : ing.quantity} '
                              '${KitchenIngredient.unitLabel(ing.unit)}',
                              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.kitchRecipeTitle, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    dish.recipe.trim().isEmpty ? l10n.kitchNoRecipeYet : dish.recipe.trim(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: dish.recipe.trim().isEmpty ? sem.muted : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
