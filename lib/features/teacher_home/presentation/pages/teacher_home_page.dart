import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import '../widgets/teacher_home_alert_sections.dart';
import '../widgets/teacher_home_header.dart';
import '../widgets/teacher_home_sections.dart';
import '../widgets/teacher_today_bento_grid.dart';

/// Tab `/teacher/home` — màn hình Hôm nay của giáo viên phong cách 3D Clay Cartoon × Web Khoa:
/// Hero cô giáo 3D + thẻ chọn lớp nổi, lưới 2×2 Bento trạng thái, Tác vụ nhanh 3D và chi tiết lớp.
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
        return Scaffold(
          body: _DashboardBody(state: state, now: now),
        );
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.state, this.now});

  final TeacherHomeState state;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherHomeBloc>();
    return RefreshIndicator(
      onRefresh: () async {
        try {
          context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed());
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
        bloc.add(const TeacherHomeRefreshed());
        await awaitBlocIdle(bloc, (s) => s.isBusy);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          TeacherHomeHeader(unreadCount: state.unreadCount, lastUpdated: state.lastUpdated, now: now),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeacherTodayBentoGrid(state: state),
                const TeacherQuickActionsSection(),
                if (isTenantModuleEnabled(context, TenantModules.reports)) ...[
                  StorybookSectionHeader(
                    title: l10n.teacherHomeClassOverviewTitle,
                    icon: Icons.groups_rounded,
                    iconColor: AppPalette.teacherPrimary,
                    actionLabel: l10n.teacherHomeOpenAttendance,
                    onAction: () => context.push(TeacherHomePaths.attendance),
                  ),
                  ClassOverviewSection(
                    slice: state.classOverview,
                    onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.classOverview)),
                  ),
                ],
                if (isTenantModuleEnabled(context, TenantModules.pickups)) ...[
                  StorybookSectionHeader(
                    title: l10n.teacherHomePickupTitle,
                    icon: Icons.directions_walk_rounded,
                    iconColor: AppPalette.calendarGreen,
                    actionLabel: l10n.commonSeeAll,
                    onAction: () => context.push(TeacherHomePaths.pickups),
                  ),
                  PickupOverviewSection(
                    slice: state.pickup,
                    onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup)),
                  ),
                ],
                if (isTenantModuleEnabled(context, TenantModules.attendance)) ...[
                  StorybookSectionHeader(
                    title: l10n.teacherHomePendingLeavesTitle,
                    icon: Icons.event_note_rounded,
                    iconColor: AppPalette.calendarAmber,
                    actionLabel: l10n.commonSeeAll,
                    onAction: () => context.push(TeacherHomePaths.leaveRequests),
                  ),
                  PendingLeavesSection(
                    slice: state.pendingLeaves,
                    onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pendingLeaves)),
                  ),
                ],
                if (isTenantModuleEnabled(context, TenantModules.nutrition)) ...[
                  StorybookSectionHeader(
                    title: l10n.teacherHomeDietaryAlertsTitle,
                    icon: Icons.health_and_safety_rounded,
                    iconColor: AppPalette.calendarCoral,
                    actionLabel: l10n.teacherHomeOpenMenu,
                    onAction: () => context.push(TeacherHomePaths.menu),
                  ),
                  DietaryAlertsSection(
                    slice: state.dietaryAlerts,
                    onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts)),
                  ),
                ],
                if (isTenantModuleEnabled(context, TenantModules.reports)) ...[
                  StorybookSectionHeader(
                    title: l10n.teacherHomeTasksTitle,
                    icon: Icons.checklist_rounded,
                    iconColor: AppPalette.calendarBlue,
                  ),
                  OperationalAlertsSection(
                    slice: state.operationalAlerts,
                    onRetry: () => bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.operationalAlerts)),
                  ),
                ],
                if (state.lastUpdated != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  LastUpdatedLabel(time: state.lastUpdated),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
