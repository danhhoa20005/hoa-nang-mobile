import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import 'chef_dish_detail_sheet.dart';

export 'chef_dish_detail_sheet.dart';

/// Mở bottom sheet chi tiết thực đơn một ngày: đủ 4 bữa + 4 nhóm món trưa, ghi chú, năng lượng & dị ứng (`CH03`).
Future<void> showChefMenuDayDetailSheet(
  BuildContext context, {
  required KitchenWeeklyMenu menu,
  required KitchenMenuDay day,
  List<KitchenDish> dishes = const [],
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ChefMenuDayDetailBody(menu: menu, day: day, dishes: dishes),
  );
}

class _ChefMenuDayDetailBody extends StatelessWidget {
  const _ChefMenuDayDetailBody({required this.menu, required this.day, required this.dishes});

  final KitchenWeeklyMenu menu;
  final KitchenMenuDay day;
  final List<KitchenDish> dishes;

  KitchenDish? _findDish(KitchenMenuMealItem item) {
    for (final d in dishes) {
      if (item.dishId != null && item.dishId!.isNotEmpty && d.id == item.dishId) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dayWarnings = menu.allergyWarnings
        .where((w) => w.dayOfWeek.isEmpty || w.dayOfWeek.toLowerCase() == day.dayOfWeek.toLowerCase())
        .toList(growable: false);
    final caloriesText = day.totalCalories > 0 ? '${day.totalCalories.round()} kcal' : l10n.kitchNoData;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${KitchenMenuDay.dayLabel(day.dayOfWeek)} · ${menu.className}', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${l10n.kitchWeekNumber(menu.weekNumber)}'
              '${day.date != null ? ' · ${Formatters.date(day.date)}' : ''} · ${menu.dietaryTypeLabel}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppStatusChip(label: menu.statusLabel, tone: StatusTone.info, dense: true),
                AppStatusChip(
                  label: l10n.kitchDailyCaloriesChip(caloriesText),
                  tone: day.totalCalories > 0 ? StatusTone.primary : StatusTone.neutral,
                  dense: true,
                ),
              ],
            ),
            if (dayWarnings.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.danger,
                icon: Icons.warning_amber_rounded,
                title: l10n.kitchDayAllergyWarningsTitle(dayWarnings.length),
                message: dayWarnings
                    .map(
                      (w) => l10n.kitchDayAllergyWarningLine(
                        w.studentName,
                        KitchenAllergenCatalog.label(w.allergenMatched),
                        KitchenAllergyItem.labelForSeverity(w.severity),
                        w.dishName,
                      ),
                    )
                    .join('\n'),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            _MealSectionCard(
              title: l10n.kitchMealBreakfast,
              groups: [(l10n.kitchMealBreakfastItems, day.breakfast.items)],
              notes: day.breakfast.notes,
              findDish: _findDish,
            ),
            const SizedBox(height: AppSpacing.xs),
            _MealSectionCard(
              title: l10n.kitchMealMorningSnack,
              groups: [(l10n.kitchMealMorningSnackItems, day.morningSnack.items)],
              notes: day.morningSnack.notes,
              findDish: _findDish,
            ),
            const SizedBox(height: AppSpacing.xs),
            _MealSectionCard(
              title: l10n.kitchMealLunch4Groups,
              groups: [
                (l10n.kitchDishMainCourse, day.lunch.mainDishes),
                (l10n.kitchDishStirFry, day.lunch.stirFryDishes),
                (l10n.kitchDishSoup, day.lunch.soupDishes),
                (l10n.kitchDishDessert, day.lunch.desserts),
              ],
              notes: day.lunch.notes,
              findDish: _findDish,
            ),
            const SizedBox(height: AppSpacing.xs),
            _MealSectionCard(
              title: l10n.kitchMealAfternoonSnack,
              groups: [(l10n.kitchMealAfternoonSnackItems, day.afternoonSnack.items)],
              notes: day.afternoonSnack.notes,
              findDish: _findDish,
            ),
            if (menu.allergensExcluded.isNotEmpty || menu.medicalNotes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.kitchNutritionExclusionsTitle, style: theme.textTheme.titleSmall),
                    if (menu.allergensExcluded.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final a in menu.allergensExcluded)
                            AppStatusChip(label: KitchenAllergenCatalog.label(a), tone: StatusTone.danger, dense: true),
                        ],
                      ),
                    ],
                    if (menu.medicalNotes.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(menu.medicalNotes.trim(), style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MealSectionCard extends StatelessWidget {
  const _MealSectionCard({required this.title, required this.groups, required this.notes, required this.findDish});

  final String title;
  final List<(String, List<KitchenMenuMealItem>)> groups;
  final String notes;
  final KitchenDish? Function(KitchenMenuMealItem) findDish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.xxs),
          for (final (groupLabel, items) in groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                groupLabel,
                style: theme.textTheme.labelSmall?.copyWith(color: sem.muted, fontWeight: FontWeight.w700),
              ),
            ),
            if (items.isEmpty)
              Text('—', style: theme.textTheme.bodySmall?.copyWith(color: sem.muted))
            else
              for (final item in items) _MealDishLine(item: item, matchedDish: findDish(item)),
          ],
          if (notes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.kitchMealNoteLine(notes.trim()),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _MealDishLine extends StatelessWidget {
  const _MealDishLine({required this.item, this.matchedDish});

  final KitchenMenuMealItem item;
  final KitchenDish? matchedDish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = Row(
      children: [
        Expanded(
          child: Text(
            '• ${item.dishName}${item.notes.trim().isNotEmpty ? ' (${item.notes.trim()})' : ''}',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (matchedDish != null) Icon(Icons.chevron_right_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
      ],
    );
    if (matchedDish == null) return Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: line);
    return InkWell(
      borderRadius: AppRadius.row,
      onTap: () => showChefDishDetailSheet(context, dish: matchedDish!),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Align(alignment: Alignment.centerLeft, child: line),
      ),
    );
  }
}
