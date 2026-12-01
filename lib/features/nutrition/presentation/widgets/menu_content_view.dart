import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';
import 'day_menu_card.dart';
import 'dietary_alerts_card.dart';
import 'meal_serving_card.dart';

/// Nội dung danh sách thực đơn tuần, nhận suất ăn và cảnh báo dị ứng của lớp.
class NutritionMenuContent extends StatelessWidget {
  const NutritionMenuContent({
    super.key,
    required this.state,
    required this.isTeacher,
    required this.onRetryAlerts,
    required this.onRetryServing,
  });

  final NutritionState state;
  final bool isTeacher;
  final VoidCallback onRetryAlerts;
  final VoidCallback onRetryServing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final menu = state.selectedMenu;
    if (menu == null) return const SizedBox.shrink();

    final todayKey = SchoolTime.todayKey();
    final todayWeekdayKey = _weekdayKey(SchoolTime.now().weekday);
    final showServing = isTeacher && (state.servingStatus != LoadStatus.initial || state.mealServing != null);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        if (showServing) ...[
          MealServingCard(
            servingStatus: state.servingStatus,
            record: state.mealServing,
            failure: state.servingFailure,
            todayKey: state.servingDateKey ?? todayKey,
            onRetry: onRetryServing,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (isTeacher && (state.dietaryAlerts != null || state.dietaryAlertsFailure != null)) ...[
          DietaryAlertsCard(alerts: state.dietaryAlerts, failure: state.dietaryAlertsFailure, onRetry: onRetryAlerts),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.menus.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in state.menus)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppFilterChip(
                      label: item.weekNumber > 0
                          ? '${l10n.nutritionWeekLabel(item.weekNumber)}${item.className.isNotEmpty ? ' · ${item.className}' : ''}'
                          : item.className,
                      selected: item.id == menu.id,
                      onSelected: (_) => context.read<NutritionBloc>().add(NutritionMenuSelected(item.id)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _MenuHeaderCard(menu: menu, isTeacher: isTeacher, locale: locale),
        const SizedBox(height: AppSpacing.sm),
        if (menu.days.isEmpty)
          AppCard(
            child: Text(
              l10n.nutritionEmptyDays,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final day in menu.days)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DayMenuCard(day: day, isToday: _isToday(menu, day, todayKey, todayWeekdayKey)),
            ),
      ],
    );
  }

  static bool _isToday(WeeklyMenu menu, DayMenu day, String todayKey, String todayWeekdayKey) {
    if (day.date != null) return SchoolTime.dateKey(day.date!) == todayKey;
    if (menu.startDate != null && menu.endDate != null) {
      final start = SchoolTime.dateKey(menu.startDate!);
      final end = SchoolTime.dateKey(menu.endDate!);
      return todayKey.compareTo(start) >= 0 && todayKey.compareTo(end) <= 0 && day.dayOfWeek == todayWeekdayKey;
    }
    return false;
  }

  static String _weekdayKey(int weekday) => switch (weekday) {
    DateTime.monday => 'monday',
    DateTime.tuesday => 'tuesday',
    DateTime.wednesday => 'wednesday',
    DateTime.thursday => 'thursday',
    DateTime.friday => 'friday',
    DateTime.saturday => 'saturday',
    _ => '',
  };
}

class _MenuHeaderCard extends StatelessWidget {
  const _MenuHeaderCard({required this.menu, required this.isTeacher, required this.locale});

  final WeeklyMenu menu;
  final bool isTeacher;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dietLabel = switch (menu.dietaryType) {
      'allergy_adjusted' => l10n.nutritionDietAllergyAdjusted,
      'medical_diet' => l10n.nutritionDietMedical,
      'custom' => l10n.nutritionDietCustom,
      _ => l10n.nutritionDietStandard,
    };
    final statusLabel = switch (menu.status) {
      'published' => (l10n.nutritionStatusPublished, StatusTone.success),
      'pending_approval' => (l10n.nutritionStatusPendingApproval, StatusTone.warning),
      'archived' => (l10n.nutritionStatusArchived, StatusTone.neutral),
      _ => (l10n.nutritionStatusDraft, StatusTone.info),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  menu.weekNumber > 0
                      ? '${l10n.nutritionWeekLabel(menu.weekNumber)} · ${menu.className}'
                      : menu.className,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (isTeacher) AppStatusChip(label: statusLabel.$1, tone: statusLabel.$2, dense: true),
            ],
          ),
          if (menu.startDate != null && menu.endDate != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.nutritionDateRange(Formatters.date(menu.startDate, locale), Formatters.date(menu.endDate, locale)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: dietLabel, tone: StatusTone.primary, icon: Icons.eco_outlined, dense: true),
              if (menu.schoolYear.isNotEmpty)
                AppStatusChip(label: menu.schoolYear, tone: StatusTone.neutral, dense: true),
            ],
          ),
          if (menu.approvalNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(menu.approvalNote, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
