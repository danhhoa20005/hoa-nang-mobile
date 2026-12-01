import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../bloc/parent_home_bloc.dart';
import '../widgets/parent_home_daily_sections.dart';
import '../widgets/parent_home_hero.dart';
import '../widgets/parent_home_info_sections.dart';
import '../widgets/parent_home_today_ribbon.dart';

/// Tab `/parent/home` — trang chủ Hoa Nắng phong cách mầm non trực quan
/// với bầu trời – ngôi trường, lưới 8 ô pastel, thanh Hôm nay của bé và các khối tải độc lập.
class ParentHomePage extends StatelessWidget {
  const ParentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.read<ChildSelectorBloc>().state.selected;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<ParentHomeBloc>();
        if (selected != null) {
          bloc.add(ParentHomeStarted(studentId: selected.id, classroomId: selected.classroomId));
        }
        return bloc;
      },
      child: const _ParentHomeView(),
    );
  }
}

class _ParentHomeView extends StatelessWidget {
  const _ParentHomeView();

  Future<void> _refresh(BuildContext context) async {
    context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed());
    final bloc = context.read<ParentHomeBloc>()..add(const ParentHomeRefreshed());
    await awaitBlocIdle(bloc, (s) => s.isRefreshing);
  }

  Future<void> _openNotifications(BuildContext context) async {
    await context.push<void>('/parent/notifications');
    if (context.mounted) context.read<ParentHomeBloc>().add(const ParentHomeRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthBloc, ({String parentName, String schoolName})>(
      (b) => (parentName: b.state.session?.user.displayName ?? '', schoolName: b.state.session?.tenant.name ?? ''),
    );
    final unreadCount = context.select<ParentHomeBloc, int>((b) => b.state.unreadCount);

    return Scaffold(
      body: ChildScope(
        onChanged: (child) => context.read<ParentHomeBloc>().add(
          ParentHomeChildChanged(studentId: child.id, classroomId: child.classroomId),
        ),
        builder: (context, _) => _DashboardBody(
          parentName: session.parentName,
          schoolName: session.schoolName,
          unreadCount: unreadCount,
          onNotificationsTap: () => _openNotifications(context),
          onRefresh: () => _refresh(context),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.parentName,
    required this.schoolName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onRefresh,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ParentHomeBloc, ParentHomeState>(
      listenWhen: (a, b) => b.refreshFailure != null && a.refreshFailure != b.refreshFailure && !b.isRefreshing,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.refreshFailure!)))),
      builder: (context, state) {
        final bloc = context.read<ParentHomeBloc>();
        final showAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
        final showCare = isTenantModuleEnabled(context, TenantModules.dailyCare);

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              ParentHomeStoryHero(
                parentName: parentName,
                schoolName: schoolName,
                unreadCount: unreadCount,
                onNotificationsTap: onNotificationsTap,
                onNavigate: (path) => context.push(path),
                onSwitchTab: (path) => context.go(path),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.lastUpdated != null) LastUpdatedLabel(time: state.lastUpdated),
                    ParentTodayRibbonSection(
                      attendance: state.attendance,
                      care: state.care,
                      showAttendance: showAttendance,
                      showCare: showCare,
                      onSeeDetail: () =>
                          showCare ? context.go(AppPaths.parentCare) : context.push('/parent/attendance'),
                      onAttendanceTap: () => context.push('/parent/attendance'),
                      onCareTap: () => context.go(AppPaths.parentCare),
                      onRetryAttendance: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                      onRetryCare: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.care)),
                    ),
                    if (isAnyTenantModuleEnabled(context, TenantModules.announcementsAnyOf))
                      AnnouncementsHomeSection(
                        section: state.announcements,
                        onTap: () => context.push('/parent/announcements'),
                        onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.announcements)),
                      ),
                    if (isTenantModuleEnabled(context, TenantModules.nutrition)) ...[
                      const SizedBox(height: AppSpacing.md),
                      MenuHomeSection(
                        section: state.menu,
                        onTap: () => context.push('/parent/menu'),
                        onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.menu)),
                      ),
                    ],
                    if (isTenantModuleEnabled(context, TenantModules.finance)) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TuitionHomeSection(
                        section: state.tuition,
                        onTap: () => context.push('/parent/tuition'),
                        onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    HoaNangExploreBanner(
                      line1: l10n.parentHomeExploreBannerLine1,
                      line2: l10n.parentHomeExploreBannerLine2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
