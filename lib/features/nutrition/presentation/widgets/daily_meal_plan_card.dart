import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/weekly_menu.dart';

/// Thẻ hiển thị thực đơn chi tiết của một ngày trong tuần (`DailyMealPlanCard`).
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class DailyMealPlanCard extends StatelessWidget {
  const DailyMealPlanCard({super.key, required this.dayPlan});

  final DailyMealPlan dayPlan;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: dayPlan.dayLabel,
      icon: Icons.restaurant_menu_rounded,
      iconColor: AppColors.primary,
      trailing: dayPlan.totalCalories > 0
          ? AppStatusBadge.fromStatus(
              status: 'published',
              label: '${dayPlan.totalCalories} kcal',
            )
          : null,
      children: [
        AppKeyValueRow(
          label: 'Bữa sáng',
          value: dayPlan.breakfastSummary,
          icon: Icons.wb_sunny_outlined,
        ),
        AppKeyValueRow(
          label: 'Phụ sáng',
          value: dayPlan.morningSnackSummary,
          icon: Icons.local_cafe_outlined,
        ),
        AppKeyValueRow(
          label: 'Bữa trưa',
          value: dayPlan.lunchSummary,
          icon: Icons.lunch_dining_outlined,
          isValueBold: true,
        ),
        AppKeyValueRow(
          label: 'Bữa xế',
          value: dayPlan.afternoonSnackSummary,
          icon: Icons.bakery_dining_outlined,
        ),
      ],
    );
  }
}
