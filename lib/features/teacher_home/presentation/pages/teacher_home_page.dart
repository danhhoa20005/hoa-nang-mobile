import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import '../widgets/teacher_home_alert_sections.dart';
import '../widgets/teacher_home_header.dart';
import '../widgets/teacher_home_sections.dart';
import '../widgets/teacher_today_bento_grid.dart';

/// Tab `/teacher/home` — màn hình Hôm nay giáo viên chuẩn bố cục quản lý Hoa Nắng (T01):
/// thanh đầu trang gọn -> tiêu đề -> chọn lớp -> cảnh báo dị ứng -> thẻ sĩ số pastel + thanh đo
/// Lucian #472 -> việc cần làm Lucian #014 -> lưới thao tác nhanh 3×2 -> các khối nhóm sạch.
class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = readSelectedClassroomId(context);
    return BlocProvider(
      create: (_) {
        final bloc = sl<TeacherHomeBloc>();
        if (classId != null) bloc.add(TeacherHomeStarted(classId));
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: (context, id) => context.read<TeacherHomeBloc>().add(TeacherHomeStarted(id)),
        onCleared: (context) => context.read<TeacherHomeBloc>().add(const TeacherHomeCleared()),
        child: const TeacherHomeView(),
      ),
    );
  }
}

class TeacherHomeView extends StatelessWidget {
  const TeacherHomeView({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<TeacherHomeBloc, TeacherHomeState>(
      listenWhen: (a, b) => b.refreshFailure != null && a.refreshFailure != b.refreshFailure,
      listener: (context, s) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.refreshFailure!)))),
      builder: (context, state) {
        if (state.classroomId == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.teacherHomeTitle)),
            body: const ClassScopeFallback(),
          );
        }
        final unreadCount = watchNotificationUnreadCount(context, fallback: state.unreadCount);
        return Scaffold(
          body: Column(
            children: [
              TeacherHomeTopBar(unreadCount: unreadCount),
              Expanded(
                child: _DashboardBody(state: state, unreadCount: unreadCount, now: now),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.state, required this.unreadCount, this.now});

  final TeacherHomeState state;
  final int unreadCount;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherHomeBloc>();
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final nutritionEnabled = isTenantModuleEnabled(context, TenantModules.nutrition);
    final showTopDietaryAlerts =
        nutritionEnabled &&
        ((state.dietaryAlerts.data?.count ?? 0) > 0 || state.dietaryAlerts.status == LoadStatus.failure);

    return RefreshIndicator(
      onRefresh: () async {
        try {
          context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed());
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
        refreshUnreadBadges(context);
        bloc.add(const TeacherHomeRefreshed());
        await awaitBlocIdle(bloc, (s) => s.isBusy);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeacherHomeHeader(
                  unreadCount: unreadCount,
                  lastUpdated: state.lastUpdated,
                  now: now,
                  showTopBar: false,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // SAFETY (Spec §11.3): Cảnh báo dị ứng (kể cả khi lỗi tải) luôn đặt trên cùng ngay dưới thẻ chọn lớp.
                      if (showTopDietaryAlerts) ...[
                        HnStaggerReveal(
                          index: 1,
                          child: DietaryAlertsSection(
                            slice: state.dietaryAlerts,
                            onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts)),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      HnStaggerReveal(
                        index: 2,
                        child: TeacherTodayBentoGrid(
                          state: state,
                          onRetryOverview: () =>
                              bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.classOverview)),
                        ),
                      ),
                      const HnStaggerReveal(index: 3, child: TeacherQuickActionsSection()),
                      if (isTenantModuleEnabled(context, TenantModules.pickups)) ...[
                        AppSectionHeader(
                          title: l10n.teacherHomePickupTitle,
                          actionLabel: l10n.commonSeeAll,
                          onAction: () => context.push(TeacherHomePaths.pickups),
                        ),
                        PickupOverviewSection(
                          slice: state.pickup,
                          onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup)),
                        ),
                      ],
                      if (isTenantModuleEnabled(context, TenantModules.attendance)) ...[
                        AppSectionHeader(
                          title: l10n.teacherHomePendingLeavesTitle,
                          actionLabel: l10n.commonSeeAll,
                          onAction: () => context.push(TeacherHomePaths.leaveRequests),
                        ),
                        PendingLeavesSection(
                          slice: state.pendingLeaves,
                          onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pendingLeaves)),
                        ),
                      ],
                      if (nutritionEnabled && !showTopDietaryAlerts) ...[
                        AppSectionHeader(
                          title: l10n.teacherHomeDietaryAlertsTitle,
                          actionLabel: l10n.teacherHomeOpenMenu,
                          onAction: () => context.push(TeacherHomePaths.menu),
                        ),
                        DietaryAlertsSection(
                          slice: state.dietaryAlerts,
                          onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts)),
                        ),
                      ],
                      if (isTenantModuleEnabled(context, TenantModules.reports)) ...[
                        AppSectionHeader(title: l10n.teacherHomeTasksTitle),
                        OperationalAlertsSection(
                          slice: state.operationalAlerts,
                          onRetry: () =>
                              bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.operationalAlerts)),
                        ),
                      ],
                      if (state.lastUpdated != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        LastUpdatedLabel(time: state.lastUpdated),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
