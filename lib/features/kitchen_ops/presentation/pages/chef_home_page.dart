import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';
import '../widgets/chef_allergy_directory_sheet.dart';
import '../widgets/chef_classroom_serving_card.dart';
import '../widgets/chef_daily_kpi_banner.dart';
import '../widgets/chef_home_sections.dart';
import '../widgets/chef_serving_action_sheets.dart';
import '../widgets/chef_servings_breakdown_sheet.dart';
import '../widgets/chef_today_menu_card.dart';

enum _ChefServingFilter { all, missingAttendance, hasAllergy, notCooked, notDelivered }

/// Tab 1 (`/chef/home`) — **Bếp hôm nay**: kế hoạch suất ăn, khay dị ứng, nấu/giao lớp & chốt đối soát.
class ChefHomePage extends StatelessWidget {
  const ChefHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isKitchenHelper = _readIsKitchenHelper(context);
    return BlocProvider(
      create: (_) => sl<ChefDailyBloc>()..add(const ChefDailyLoaded()),
      child: ChefHomeView(isKitchenHelper: isKitchenHelper),
    );
  }

  static bool _readIsKitchenHelper(BuildContext context) {
    try {
      return context.select<AuthBloc, bool>((b) => b.state.session?.user.isKitchenHelper ?? false);
    } on ProviderNotFoundException {
      return false;
    }
  }
}

class ChefHomeView extends StatelessWidget {
  const ChefHomeView({super.key, this.isKitchenHelper = false, this.now});

  final bool isKitchenHelper;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final todayKey = SchoolTime.todayKey(now);

    return BlocListener<ChefDailyBloc, ChefDailyState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      child: Scaffold(
        body: BlocBuilder<ChefDailyBloc, ChefDailyState>(
          builder: (context, state) {
            final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? SchoolTime.now(now);
            final isToday = state.dateKey == todayKey;
            final canOperateToday = isToday && !state.isClosed;

            final notificationUnread = watchNotificationUnreadCount(context);
            return Column(
              children: [
                HnManagementTopBar(
                  actions: [
                    if (isTenantModuleEnabled(context, TenantModules.notifications))
                      LucianBellButton(
                        unreadCount: notificationUnread,
                        tooltip: 'Thông báo nhà bếp',
                        semanticLabel: 'Thông báo nhà bếp',
                        onTap: () async {
                          await context.push(NotificationsPaths.forRole(UserRole.chef));
                          if (context.mounted) refreshUnreadBadges(context);
                        },
                      ),
                  ],
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    emptyTitle: 'Chưa có lớp học hoạt động',
                    emptyMessage: 'Không có kế hoạch suất ăn nào cho ngày đã chọn.',
                    emptyIcon: Icons.restaurant_menu_rounded,
                    onRetry: () => context.read<ChefDailyBloc>().add(ChefDailyLoaded(dateKey: state.dateKey)),
                    onRefresh: () async {
                      refreshUnreadBadges(context);
                      final bloc = context.read<ChefDailyBloc>()..add(const ChefDailyRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => _DailyBody(
                      state: state,
                      selectedDate: selectedDate,
                      isKitchenHelper: isKitchenHelper,
                      isToday: isToday,
                      canOperateToday: canOperateToday,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DailyBody extends StatefulWidget {
  const _DailyBody({
    required this.state,
    required this.selectedDate,
    required this.isKitchenHelper,
    required this.isToday,
    required this.canOperateToday,
  });

  final ChefDailyState state;
  final DateTime selectedDate;
  final bool isKitchenHelper;
  final bool isToday;
  final bool canOperateToday;

  @override
  State<_DailyBody> createState() => _DailyBodyState();
}

class _DailyBodyState extends State<_DailyBody> {
  _ChefServingFilter _filter = _ChefServingFilter.all;

  List<ClassroomServingPlan> _filteredClasses(List<ClassroomServingPlan> classes) {
    final state = widget.state;
    return classes
        .where((cls) {
          final op = state.operationsByClass[cls.classroomId];
          final allergyCount = state.allergyByClass[cls.classroomId]?.count ?? 0;
          return switch (_filter) {
            _ChefServingFilter.all => true,
            _ChefServingFilter.missingAttendance => !cls.attendanceComplete || cls.unmarkedCount > 0,
            _ChefServingFilter.hasAllergy => allergyCount > 0 || state.isAllergyLoadFailedFor(cls.classroomId),
            _ChefServingFilter.notCooked => op == null,
            _ChefServingFilter.notDelivered => op == null || !op.isDelivered,
          };
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<ChefDailyBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final classes = state.servingPlan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final filtered = _filteredClasses(classes);
    final rec = state.reconciliation;
    final busy = state.submitStatus == SubmitStatus.submitting;
    void retryAllergies() => bloc.add(const ChefDailyAllergiesRetried());
    void openAllergySheet() => showChefAllergyDirectorySheet(context, state: state, onRetryAllergies: retryAllergies);
    void openBreakdownSheet() => showChefServingsBreakdownSheet(context, state: state);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(
                eyebrow: 'BẾP & DINH DƯỠNG',
                title: widget.isKitchenHelper ? 'Ca phụ bếp hôm nay' : 'Điều phối nhà bếp hôm nay',
                subtitle: widget.isKitchenHelper
                    ? 'Tập trung số suất theo lớp, khay dị ứng và xác nhận nấu/giao lớp.'
                    : 'Theo dõi điểm danh, nấu & giao suất từng lớp và chốt đối soát cuối ngày.',
              ),
              AppDateSelector(
                date: widget.selectedDate,
                onChanged: (d) => bloc.add(ChefDailyLoaded(dateKey: SchoolTime.dateKey(d))),
              ),
              const SizedBox(height: AppSpacing.sm),
              ChefDailyKpiBanner(
                state: state,
                onRetryAllergies: retryAllergies,
                onOpenAllergyDirectory: openAllergySheet,
                onOpenServingsBreakdown: openBreakdownSheet,
              ),
              if (state.todayMenuDay != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ChefTodayMenuCard(
                  day: state.todayMenuDay!,
                  menu: state.activeMenu,
                  onOpenMenus: () => context.go(AppPaths.chefMenus),
                ),
              ],
              const AppSectionHeader(title: 'Tác vụ nhà bếp nhanh', topPadding: AppSpacing.md),
              ChefQuickActionsGrid(onOpenAllergyDirectory: openAllergySheet),
              const SizedBox(height: AppSpacing.sm),
              ChefHomeChecklistSection(state: state, onOpenServingsBreakdown: openBreakdownSheet),
              AppSectionHeader(title: 'Suất ăn theo lớp', actionLabel: 'Bảng chi tiết', onAction: openBreakdownSheet),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in _filterChips)
                    AppFilterChip(
                      label: entry.$2,
                      selected: _filter == entry.$1,
                      onSelected: (_) => setState(() => _filter = entry.$1),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (filtered.isEmpty && classes.isNotEmpty)
                AppFilterEmptyState(
                  title: 'Không có lớp phù hợp bộ lọc',
                  message: 'Thử chọn lại toàn bộ lớp để xem đủ danh sách suất ăn.',
                  clearLabel: 'Xóa bộ lọc',
                  onClearFilter: () => setState(() => _filter = _ChefServingFilter.all),
                )
              else
                for (final cls in filtered) ...[
                  ChefClassroomServingCard(
                    plan: cls,
                    operation: state.operationsByClass[cls.classroomId],
                    allergySummary: state.allergyByClass[cls.classroomId],
                    allergyLoadFailed: state.isAllergyLoadFailedFor(cls.classroomId),
                    canOperateToday: widget.canOperateToday,
                    busy: busy,
                    onRetryAllergies: retryAllergies,
                    onRecordCooked: () => showChefServingCountSheet(
                      context,
                      bloc: bloc,
                      plan: cls,
                      isDelivery: false,
                      expectedCount: cls.recommendedServings,
                      initialCount: state.operationsByClass[cls.classroomId]?.cookedCount ?? cls.recommendedServings,
                    ),
                    onRecordDelivered: () {
                      final op = state.operationsByClass[cls.classroomId];
                      if (op == null) return;
                      showChefServingCountSheet(
                        context,
                        bloc: bloc,
                        plan: cls,
                        isDelivery: true,
                        expectedCount: op.cookedCount,
                        initialCount: op.deliveredCount ?? op.cookedCount,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              if (rec != null)
                ChefReconciliationFooterCard(
                  report: rec,
                  isKitchenHelper: widget.isKitchenHelper,
                  isToday: widget.isToday,
                  busy: busy,
                ),
              const AppSectionHeader(title: 'Lối tắt nhanh'),
              const ChefHomeShortcutsCard(),
            ],
          ),
        ),
      ),
    );
  }

  static const _filterChips = [
    (_ChefServingFilter.all, 'Tất cả'),
    (_ChefServingFilter.missingAttendance, 'Chưa đủ ĐD'),
    (_ChefServingFilter.hasAllergy, 'Có dị ứng'),
    (_ChefServingFilter.notCooked, 'Chưa nấu'),
    (_ChefServingFilter.notDelivered, 'Chưa giao'),
  ];
}
