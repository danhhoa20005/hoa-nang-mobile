import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';
import '../widgets/dietary_alerts_card.dart';
import '../widgets/meal_serving_card.dart';
import '../widgets/menu_content_view.dart';

/// Màn hình thực đơn cho phụ huynh (`/parent/menu`, P04).
class ParentMenuPage extends StatelessWidget {
  const ParentMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cid = context.read<ChildSelectorBloc>().state.selected?.classroomId;
    return BlocProvider(
      create: (_) => sl<NutritionBloc>()..add(NutritionRequested(classroomId: cid, isTeacher: false)),
      child: BlocListener<ChildSelectorBloc, ChildSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (c, s) =>
            c.read<NutritionBloc>().add(NutritionRequested(classroomId: s.selected?.classroomId, isTeacher: false)),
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
    final cid = context.read<ClassSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) => sl<NutritionBloc>()..add(NutritionRequested(classroomId: cid, isTeacher: true)),
      child: BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (c, s) => c.read<NutritionBloc>().add(NutritionRequested(classroomId: s.selectedId, isTeacher: true)),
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
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return MultiBlocListener(
      listeners: [
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (ctx, s) =>
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
        ),
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus && b.submitStatus == SubmitStatus.success,
          listener: (ctx, _) => ScaffoldMessenger.of(ctx)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.nutritionServingConfirmSuccess))),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isTeacher)
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                    buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                    builder: (ctx, s) => s.selected == null
                        ? const SizedBox.shrink()
                        : HnContextSelectorCard(
                            leading: AppAvatar(name: s.selected!.fullName, size: 38),
                            title: s.selected!.fullName,
                            subtitle: s.selected!.className.isNotEmpty ? s.selected!.className : null,
                            semanticLabel: s.hasMultiple ? l10n.studentsSwitchChild : s.selected!.fullName,
                            onTap: s.hasMultiple ? () => showChildPicker(ctx) : null,
                          ),
                  ),
                ),
              Expanded(
                child: BlocBuilder<NutritionBloc, NutritionState>(
                  builder: (context, state) {
                    final hasExtras =
                        state.dietaryAlerts != null ||
                        state.dietaryAlertsFailure != null ||
                        state.servingStatus != LoadStatus.initial ||
                        state.mealServing != null;
                    if (isTeacher && state.status == LoadStatus.empty && hasExtras) {
                      return _buildTeacherEmpty(context, state);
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
                      builder: (_) => isTeacher
                          ? NutritionMenuContent(
                              state: state,
                              isTeacher: true,
                              onRetryAlerts: () => _retry(context, state.classroomId),
                              onRetryServing: () => _retryServing(context),
                            )
                          : _ParentMenuBody(state: state),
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

  Widget _buildTeacherEmpty(BuildContext context, NutritionState state) => RefreshIndicator(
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
          title: context.l10n.nutritionEmptyTitle,
          message: context.l10n.nutritionEmptyMessage,
          icon: Icons.restaurant_menu_outlined,
        ),
      ],
    ),
  );

  void _retry(BuildContext c, String? cid) =>
      c.read<NutritionBloc>().add(NutritionRequested(classroomId: cid, isTeacher: isTeacher));

  void _retryServing(BuildContext c) => c.read<NutritionBloc>().add(const NutritionMealServingRefreshed());

  Future<void> _refresh(BuildContext c, String? cid) async {
    final bloc = c.read<NutritionBloc>()..add(NutritionRefreshed(classroomId: cid, isTeacher: isTeacher));
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }
}

/// Giao diện thực đơn phụ huynh (P04): cảnh báo dị ứng **Lucian #072** + thẻ bữa ăn nhóm trắng ([HnGroupedCard]).
class _ParentMenuBody extends StatelessWidget {
  const _ParentMenuBody({required this.state});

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
