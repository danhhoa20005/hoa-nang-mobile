import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/nutrition_bloc.dart';
import '../widgets/dietary_alerts_card.dart';
import '../widgets/meal_serving_card.dart';
import '../widgets/menu_content_view.dart';

/// Màn hình thực đơn cho phụ huynh (`/parent/menu`).
class ParentMenuPage extends StatelessWidget {
  const ParentMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final classroomId = context.read<ChildSelectorBloc>().state.selected?.classroomId;
    return BlocProvider(
      create: (_) => sl<NutritionBloc>()..add(NutritionRequested(classroomId: classroomId, isTeacher: false)),
      child: BlocListener<ChildSelectorBloc, ChildSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (context, state) {
          context.read<NutritionBloc>().add(
            NutritionRequested(classroomId: state.selected?.classroomId, isTeacher: false),
          );
        },
        child: const NutritionMenuView(isTeacher: false),
      ),
    );
  }
}

/// Màn hình thực đơn, nhận suất ăn và cảnh báo dị ứng lớp cho giáo viên (`/teacher/menu`).
class TeacherMenuPage extends StatelessWidget {
  const TeacherMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final classroomId = context.read<ClassSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) => sl<NutritionBloc>()..add(NutritionRequested(classroomId: classroomId, isTeacher: true)),
      child: BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (context, state) {
          context.read<NutritionBloc>().add(NutritionRequested(classroomId: state.selectedId, isTeacher: true));
        },
        child: const NutritionMenuView(isTeacher: true),
      ),
    );
  }
}

/// Nội dung màn hình thực đơn (tách riêng để widget test inject MockBloc).
class NutritionMenuView extends StatelessWidget {
  const NutritionMenuView({super.key, required this.isTeacher});

  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus && b.submitStatus == SubmitStatus.success,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.nutritionServingConfirmSuccess)));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.nutritionTitle),
          actions: [
            if (isTeacher)
              const Padding(
                padding: EdgeInsets.only(right: AppSpacing.sm),
                child: ClassSwitcher(),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (!isTeacher)
                const Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                  child: ChildSwitcher(),
                ),
              Expanded(
                child: BlocBuilder<NutritionBloc, NutritionState>(
                  builder: (context, state) {
                    final showTeacherExtrasWhenEmpty =
                        isTeacher &&
                        state.status == LoadStatus.empty &&
                        (state.dietaryAlerts != null ||
                            state.dietaryAlertsFailure != null ||
                            state.servingStatus != LoadStatus.initial ||
                            state.mealServing != null);
                    if (showTeacherExtrasWhenEmpty) {
                      return RefreshIndicator(
                        onRefresh: () => _refresh(context, state.classroomId),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: AppSpacing.page,
                          children: [
                            if (state.servingStatus != LoadStatus.initial || state.mealServing != null) ...[
                              MealServingCard(
                                servingStatus: state.servingStatus,
                                record: state.mealServing,
                                failure: state.servingFailure,
                                todayKey: state.servingDateKey,
                                onRetry: () => _retryServing(context),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (state.dietaryAlerts != null || state.dietaryAlertsFailure != null) ...[
                              DietaryAlertsCard(
                                alerts: state.dietaryAlerts,
                                failure: state.dietaryAlertsFailure,
                                onRetry: () => _retry(context, state.classroomId),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            AppEmptyState(
                              title: l10n.nutritionEmptyTitle,
                              message: l10n.nutritionEmptyMessage,
                              icon: Icons.restaurant_menu_outlined,
                            ),
                          ],
                        ),
                      );
                    }
                    return AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: l10n.nutritionEmptyTitle,
                      emptyMessage: l10n.nutritionEmptyMessage,
                      emptyIcon: Icons.restaurant_menu_outlined,
                      onRetry: () => _retry(context, state.classroomId),
                      onRefresh: () => _refresh(context, state.classroomId),
                      builder: (_) => NutritionMenuContent(
                        state: state,
                        isTeacher: isTeacher,
                        onRetryAlerts: () => _retry(context, state.classroomId),
                        onRetryServing: () => _retryServing(context),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _retry(BuildContext context, String? classroomId) {
    context.read<NutritionBloc>().add(NutritionRequested(classroomId: classroomId, isTeacher: isTeacher));
  }

  void _retryServing(BuildContext context) {
    context.read<NutritionBloc>().add(const NutritionMealServingRefreshed());
  }

  Future<void> _refresh(BuildContext context, String? classroomId) async {
    final bloc = context.read<NutritionBloc>()..add(NutritionRefreshed(classroomId: classroomId, isTeacher: isTeacher));
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }
}
