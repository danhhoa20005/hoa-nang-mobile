import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';

/// Giao diện thực đơn phụ huynh (P04): cảnh báo dị ứng **Lucian #072** + thẻ bữa ăn nhóm trắng ([HnGroupedCard]).
class ParentMenuBody extends StatelessWidget {
  const ParentMenuBody({super.key, required this.state});

  final NutritionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final menu = state.selectedMenu;
    if (menu == null) return const SizedBox.shrink();
    final hasDiet = menu.dietaryType == 'allergy_adjusted' || menu.dietaryType == 'medical_diet';
    final allergens = state.dietaryAlerts?.blockedAllergens ?? const <String>[];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null) ...[LastUpdatedLabel(time: state.lastUpdated), const SizedBox(height: 6)],
        LucianInlineAlert(
          title: allergens.isNotEmpty
              ? 'Cảnh báo dị ứng thực phẩm'
              : (hasDiet ? 'Chế độ ăn điều chỉnh riêng' : 'Lưu ý dị ứng & khẩu phần'),
          message: allergens.isNotEmpty
              ? 'Bếp đã ghi nhận loại trừ: ${allergens.join(', ')} khỏi khẩu phần của bé.'
              : (hasDiet
                    ? 'Thực đơn đã được điều chỉnh phù hợp chế độ dinh dưỡng/dị ứng của lớp.'
                    : 'Nếu bé có dị ứng món ăn mới, phụ huynh hãy cập nhật mục Sức khỏe hoặc nhắn cô giáo.'),
          tone: allergens.isNotEmpty
              ? LucianAlertTone.danger
              : (hasDiet ? LucianAlertTone.warning : LucianAlertTone.info),
          dismissible: !hasDiet && allergens.isEmpty,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.menus.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final m in state.menus)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppFilterChip(
                      label: m.weekNumber > 0
                          ? '${l10n.nutritionWeekLabel(m.weekNumber)}${m.className.isNotEmpty ? ' · ${m.className}' : ''}'
                          : m.className,
                      selected: m.id == menu.id,
                      onSelected: (_) => context.read<NutritionBloc>().add(NutritionMenuSelected(m.id)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (menu.days.isEmpty)
          AppCard(
            child: Text(
              l10n.nutritionEmptyDays,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final day in menu.days) ...[_dayCard(context, day, locale), const SizedBox(height: AppSpacing.sm)],
      ],
    );
  }

  Widget _dayCard(BuildContext context, DayMenu day, String locale) {
    final l = context.l10n;
    final act = context.activityColors;
    final label = switch (day.dayOfWeek) {
      'monday' => l.nutritionDayMonday,
      'tuesday' => l.nutritionDayTuesday,
      'wednesday' => l.nutritionDayWednesday,
      'thursday' => l.nutritionDayThursday,
      'friday' => l.nutritionDayFriday,
      'saturday' => l.nutritionDaySaturday,
      _ => day.dayOfWeek,
    };
    final lunch = [
      if (day.lunch.mainDishes.isNotEmpty) '${l.nutritionLunchMain}: ${day.lunch.mainDishes.join(', ')}',
      if (day.lunch.stirFryDishes.isNotEmpty) '${l.nutritionLunchStirFry}: ${day.lunch.stirFryDishes.join(', ')}',
      if (day.lunch.soupDishes.isNotEmpty) '${l.nutritionLunchSoup}: ${day.lunch.soupDishes.join(', ')}',
      if (day.lunch.desserts.isNotEmpty) '${l.nutritionLunchDessert}: ${day.lunch.desserts.join(', ')}',
      if (day.lunch.extraDishes.isNotEmpty) day.lunch.extraDishes.join(' · '),
    ];
    HnGroupedRow row(String t, String s, IconData i, ActivityTone tone, [String? asset]) => HnGroupedRow(
      title: t,
      subtitle: s,
      icon: i,
      imageAsset: asset,
      tintContainer: tone.container,
      tintForeground: tone.foreground,
    );

    return HnGroupedCard(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  day.date == null ? label : '$label · ${Formatters.date(day.date, locale)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (day.totalCalories > 0)
                AppStatusChip(label: l.nutritionCalories(day.totalCalories), tone: StatusTone.info, dense: true),
            ],
          ),
        ),
        if (!day.breakfast.isEmpty)
          row(l.nutritionMealBreakfast, day.breakfast.dishes.join(' · '), Icons.wb_sunny_outlined, act.meal),
        if (!day.morningSnack.isEmpty)
          row(l.nutritionMealMorningSnack, day.morningSnack.dishes.join(' · '), Icons.coffee_outlined, act.learning),
        if (lunch.isNotEmpty)
          row(l.nutritionMealLunch, lunch.join(' · '), Icons.restaurant_rounded, act.care, HoaNangKitAssets.moduleMeal),
        if (!day.afternoonSnack.isEmpty)
          row(
            l.nutritionMealAfternoonSnack,
            day.afternoonSnack.dishes.join(' · '),
            Icons.bakery_dining_outlined,
            act.sleep,
          ),
      ],
    );
  }
}
