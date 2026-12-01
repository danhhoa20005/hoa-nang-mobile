import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Thẻ thực đơn một ngày (`monday`..`saturday`), làm nổi bật ngày hôm nay.
class DayMenuCard extends StatelessWidget {
  const DayMenuCard({super.key, required this.day, required this.isToday});

  final DayMenu day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dayLabel = _dayLabel(context, day.dayOfWeek);
    final dateText = day.date == null ? '' : Formatters.date(day.date, locale);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: isToday ? Border.all(color: theme.colorScheme.primary, width: 1.8) : null,
      ),
      child: AppCard(
        color: isToday ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dayLabel, style: theme.textTheme.titleMedium),
                      if (dateText.isNotEmpty)
                        Text(
                          dateText,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (isToday)
                  AppStatusChip(
                    label: l10n.commonToday,
                    tone: StatusTone.primary,
                    icon: Icons.today_rounded,
                    dense: true,
                  ),
                if (day.totalCalories > 0) ...[
                  if (isToday) const SizedBox(width: AppSpacing.xs),
                  AppStatusChip(
                    label: l10n.nutritionCalories(day.totalCalories),
                    tone: StatusTone.info,
                    icon: Icons.local_fire_department_outlined,
                    dense: true,
                  ),
                ],
              ],
            ),
            const Divider(height: AppSpacing.md),
            if (!day.hasAnyMeal)
              Text(
                l10n.nutritionEmptyDays,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              )
            else ...[
              if (!day.breakfast.isEmpty)
                _MealBlock(icon: Icons.wb_sunny_outlined, title: l10n.nutritionMealBreakfast, meal: day.breakfast),
              if (!day.morningSnack.isEmpty)
                _MealBlock(icon: Icons.coffee_outlined, title: l10n.nutritionMealMorningSnack, meal: day.morningSnack),
              if (!day.lunch.isEmpty) _LunchBlock(lunch: day.lunch),
              if (!day.afternoonSnack.isEmpty)
                _MealBlock(
                  icon: Icons.bakery_dining_outlined,
                  title: l10n.nutritionMealAfternoonSnack,
                  meal: day.afternoonSnack,
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String _dayLabel(BuildContext context, String dayOfWeek) {
    final l10n = context.l10n;
    return switch (dayOfWeek) {
      'monday' => l10n.nutritionDayMonday,
      'tuesday' => l10n.nutritionDayTuesday,
      'wednesday' => l10n.nutritionDayWednesday,
      'thursday' => l10n.nutritionDayThursday,
      'friday' => l10n.nutritionDayFriday,
      'saturday' => l10n.nutritionDaySaturday,
      _ => dayOfWeek,
    };
  }
}

class _MealBlock extends StatelessWidget {
  const _MealBlock({required this.icon, required this.title, required this.meal});

  final IconData icon;
  final String title;
  final MealEntry meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconSm, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.labelLarge),
                if (meal.dishes.isNotEmpty) Text(meal.dishes.join(' · '), style: theme.textTheme.bodyMedium),
                if (meal.notes.isNotEmpty)
                  Text(
                    meal.notes,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LunchBlock extends StatelessWidget {
  const _LunchBlock({required this.lunch});

  final LunchMeal lunch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final groups = <(String, List<String>)>[
      if (lunch.mainDishes.isNotEmpty) (l10n.nutritionLunchMain, lunch.mainDishes),
      if (lunch.stirFryDishes.isNotEmpty) (l10n.nutritionLunchStirFry, lunch.stirFryDishes),
      if (lunch.soupDishes.isNotEmpty) (l10n.nutritionLunchSoup, lunch.soupDishes),
      if (lunch.desserts.isNotEmpty) (l10n.nutritionLunchDessert, lunch.desserts),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.restaurant_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.nutritionMealLunch, style: theme.textTheme.labelLarge),
                for (final group in groups)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('${group.$1}: ${group.$2.join(', ')}', style: theme.textTheme.bodyMedium),
                  ),
                if (lunch.extraDishes.isNotEmpty)
                  Text(lunch.extraDishes.join(' · '), style: theme.textTheme.bodyMedium),
                if (lunch.notes.isNotEmpty)
                  Text(
                    lunch.notes,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
