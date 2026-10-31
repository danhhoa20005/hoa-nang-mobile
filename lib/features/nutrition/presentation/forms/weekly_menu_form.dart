import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/nutrition_bloc.dart';
import '../bloc/nutrition_event.dart';
import '../bloc/nutrition_state.dart';
import '../widgets/daily_meal_plan_card.dart';
import '../widgets/dietary_alert_banner.dart';

/// Biểu mẫu hiển thị Thực đơn tuần & Cảnh báo dị ứng lớp học (`WeeklyMenuForm`).
///
/// Tái sử dụng [AppLoadingView], [AppErrorView], [AppEmptyView], [AppSectionCard]
/// từ `lib/shared/widgets/`.
class WeeklyMenuForm extends StatelessWidget {
  const WeeklyMenuForm({
    super.key,
    this.classroomId,
    this.includeDietaryAlerts = false,
  });

  final String? classroomId;
  final bool includeDietaryAlerts;

  void _reload(BuildContext context) {
    context.read<NutritionBloc>().add(
      WeeklyMenusRequested(
        classroomId: classroomId,
        includeDietaryAlerts: includeDietaryAlerts,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NutritionBloc, NutritionState>(
      builder: (context, state) {
        return switch (state.status) {
          NutritionStatus.initial || NutritionStatus.loading =>
            const AppLoadingView(message: 'Đang tải thực đơn dinh dưỡng...'),
          NutritionStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Không thể tải thực đơn tuần.',
            onRetry: () => _reload(context),
          ),
          NutritionStatus.empty => AppEmptyView(
            title: 'Chưa có thực đơn tuần công bố.',
            subtitle:
                'Nhà bếp sẽ công bố thực đơn dinh dưỡng hàng tuần sau khi được Ban giám hiệu phê duyệt.',
            actionLabel: 'Tải lại',
            onAction: () => _reload(context),
          ),
          NutritionStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(context),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (state.dietaryAlert != null) ...[
                  DietaryAlertBanner(alert: state.dietaryAlert!),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.menus.length > 1) ...[
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final menu in state.menus)
                        ChoiceChip(
                          label: Text(
                            'Tuần ${menu.weekNumber} (${menu.className})',
                          ),
                          selected: state.selectedMenu?.id == menu.id,
                          onSelected: (_) => context.read<NutritionBloc>().add(
                            ActiveWeeklyMenuSelected(menu),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.selectedMenu != null) ...[
                  AppSectionCard(
                    title:
                        'Thực đơn Tuần ${state.selectedMenu!.weekNumber} — ${state.selectedMenu!.className}',
                    icon: Icons.calendar_view_week_rounded,
                    trailing: AppStatusBadge.fromStatus(
                      status: state.selectedMenu!.status,
                      label: state.selectedMenu!.statusLabel,
                    ),
                    children: [
                      AppKeyValueRow(
                        label: 'Năm học',
                        value: state.selectedMenu!.schoolYear,
                      ),
                      AppKeyValueRow(
                        label: 'Chế độ dinh dưỡng',
                        value: state.selectedMenu!.dietaryTypeLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final day in state.selectedMenu!.days) ...[
                    DailyMealPlanCard(dayPlan: day),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ],
            ),
          ),
        };
      },
    );
  }
}
