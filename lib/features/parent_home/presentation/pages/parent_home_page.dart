import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../bloc/parent_home_bloc.dart';
import '../widgets/parent_home_daily_sections.dart';
import '../widgets/parent_home_hero.dart';
import '../widgets/parent_home_info_sections.dart';
import '../widgets/parent_home_today_ribbon.dart';

/// Tab `/parent/home` (P01 — Management Layout Hoa Nắng):
/// thanh đầu trang gọn -> lời chào & tên trường -> thẻ chọn bé -> thẻ trạng thái pastel dịu ->
/// nhật ký hôm nay -> lưới tiện ích nhanh 3×2 -> dải thông báo cuộn (Lucian #073) -> thực đơn -> học phí chỉ đọc.
class ParentHomePage extends StatelessWidget {
  const ParentHomePage({super.key, this.clock});

  final DateTime Function()? clock;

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
      child: _ParentHomeView(clock: clock),
    );
  }
}

class _ParentHomeView extends StatelessWidget {
  const _ParentHomeView({this.clock});

  final DateTime Function()? clock;

  Future<void> _refresh(BuildContext context) async {
    context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed());
    refreshUnreadBadges(context);
    final bloc = context.read<ParentHomeBloc>()..add(const ParentHomeRefreshed());
    await awaitBlocIdle(bloc, (s) => s.isRefreshing);
  }

  Future<void> _openNotifications(BuildContext context) async {
    await context.push<void>('/parent/notifications');
    if (!context.mounted) return;
    refreshUnreadBadges(context);
    context.read<ParentHomeBloc>().add(const ParentHomeRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthBloc, ({String parentName, String schoolName})>(
      (b) => (parentName: b.state.session?.user.displayName ?? '', schoolName: b.state.session?.tenant.name ?? ''),
    );
    final blocUnread = context.select<ParentHomeBloc, int>((b) => b.state.unreadCount);
    final unreadCount = watchNotificationUnreadCount(context, fallback: blocUnread);

    return Scaffold(
      body: Column(
        children: [
          ParentHomeTopBar(
            parentName: session.parentName,
            schoolName: session.schoolName,
            unreadCount: unreadCount,
            onNotificationsTap: () => _openNotifications(context),
            onNavigate: (path) => context.push(path),
            onSwitchTab: (path) => context.go(path),
          ),
          Expanded(
            child: ChildScope(
              onChanged: (child) => context.read<ParentHomeBloc>().add(
                ParentHomeChildChanged(studentId: child.id, classroomId: child.classroomId),
              ),
              builder: (context, _) => _DashboardBody(
                parentName: session.parentName,
                schoolName: session.schoolName,
                unreadCount: unreadCount,
                onNotificationsTap: () => _openNotifications(context),
                onRefresh: () => _refresh(context),
                clock: clock,
              ),
            ),
          ),
        ],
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
    this.clock,
  });

  final String parentName;
  final String schoolName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final Future<void> Function() onRefresh;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<ParentHomeBloc, ParentHomeState>(
      listenWhen: (a, b) => b.refreshFailure != null && a.refreshFailure != b.refreshFailure && !b.isRefreshing,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.refreshFailure!)))),
      builder: (context, state) {
        final bloc = context.read<ParentHomeBloc>();
        final showAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
        final showCare = isTenantModuleEnabled(context, TenantModules.dailyCare);

        Widget padded(Widget child, {double top = 0, double bottom = 0}) =>
            Padding(padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom), child: child);

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  ParentHomeStoryHero(
                    parentName: parentName,
                    schoolName: schoolName,
                    unreadCount: unreadCount,
                    attendance: state.attendance,
                    showAttendance: showAttendance,
                    showTopBar: false,
                    onAttendanceTap: () => context.push('/parent/attendance'),
                    onRetryAttendance: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                    onNotificationsTap: onNotificationsTap,
                    onNavigate: (path) => context.push(path),
                    onSwitchTab: (path) => context.go(path),
                    clock: clock,
                  ),
                  padded(
                    HnStaggerReveal(
                      index: 1,
                      child: ParentTodayRibbonSection(
                        attendance: state.attendance,
                        care: state.care,
                        showAttendance: showAttendance,
                        showCare: showCare,
                        showAttendanceBadge: false,
                        onSeeDetail: () =>
                            showCare ? context.go(AppPaths.parentCare) : context.push('/parent/attendance'),
                        onAttendanceTap: () => context.push('/parent/attendance'),
                        onCareTap: () => context.go(AppPaths.parentCare),
                        onHealthTap: () => context.push('/parent/health'),
                        onRetryAttendance: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                        onRetryCare: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.care)),
                      ),
                    ),
                  ),
                  padded(
                    HnStaggerReveal(
                      index: 2,
                      child: ParentHomeQuickAccess(
                        onNavigate: (path) => context.push(path),
                        onSwitchTab: (path) => context.go(path),
                      ),
                    ),
                  ),
                  if (isAnyTenantModuleEnabled(context, TenantModules.announcementsAnyOf))
                    padded(
                      HnStaggerReveal(
                        index: 3,
                        child: AnnouncementsHomeSection(
                          section: state.announcements,
                          onTap: () => context.push('/parent/announcements'),
                          onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.announcements)),
                        ),
                      ),
                    ),
                  if (isTenantModuleEnabled(context, TenantModules.nutrition))
                    padded(
                      MenuHomeSection(
                        section: state.menu,
                        onTap: () => context.push('/parent/menu'),
                        onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.menu)),
                      ),
                      top: AppSpacing.sm,
                    ),
                  if (isTenantModuleEnabled(context, TenantModules.finance))
                    padded(
                      TuitionHomeSection(
                        section: state.tuition,
                        onTap: () => context.push('/parent/tuition'),
                        onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
                      ),
                      top: AppSpacing.sm,
                    ),
                  if (state.lastUpdated != null) padded(LastUpdatedLabel(time: state.lastUpdated), top: AppSpacing.sm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
