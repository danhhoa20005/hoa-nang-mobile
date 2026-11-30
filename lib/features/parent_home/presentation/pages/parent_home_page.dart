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
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../bloc/parent_home_bloc.dart';
import '../widgets/parent_home_daily_sections.dart';
import '../widgets/parent_home_hero.dart';
import '../widgets/parent_home_info_sections.dart';

/// Tab `/parent/home` — tổng quan hằng ngày cho phụ huynh với các section tải độc lập.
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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
              child: ParentHomeTopBar(
                parentName: session.parentName,
                unreadCount: unreadCount,
                onNotificationsTap: () => _openNotifications(context),
              ),
            ),
            Expanded(
              child: ChildScope(
                onChanged: (child) => context.read<ParentHomeBloc>().add(
                  ParentHomeChildChanged(studentId: child.id, classroomId: child.classroomId),
                ),
                builder: (context, child) =>
                    _DashboardBody(child: child, schoolName: session.schoolName, onRefresh: () => _refresh(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.child, required this.schoolName, required this.onRefresh});

  final StudentSummary child;
  final String schoolName;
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
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.page,
            children: [
              ParentHomeHeroCard(schoolName: schoolName, child: child, todayAttendance: state.attendance.data),
              if (state.lastUpdated != null) ...[
                const SizedBox(height: AppSpacing.xs),
                LastUpdatedLabel(time: state.lastUpdated),
              ],
              if (isTenantModuleEnabled(context, TenantModules.attendance)) ...[
                const SizedBox(height: AppSpacing.sm),
                AttendanceHomeSection(
                  section: state.attendance,
                  onTap: () => context.push('/parent/attendance'),
                  onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.attendance)),
                ),
              ],
              if (isTenantModuleEnabled(context, TenantModules.chat)) ...[
                const SizedBox(height: AppSpacing.sm),
                CareHomeSection(
                  section: state.care,
                  onTap: () => context.go(AppPaths.parentCare),
                  onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.care)),
                ),
              ],
              if (isTenantModuleEnabled(context, TenantModules.nutrition)) ...[
                const SizedBox(height: AppSpacing.sm),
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
              if (isTenantModuleEnabled(context, TenantModules.chat)) ...[
                const SizedBox(height: AppSpacing.sm),
                AnnouncementsHomeSection(
                  section: state.announcements,
                  onTap: () => context.push('/parent/announcements'),
                  onRetry: () => bloc.add(const ParentHomeSectionRetried(ParentHomeSection.announcements)),
                ),
              ],
              ParentHomeQuickAccess(onNavigate: (path) => context.push(path)),
            ],
          ),
        );
      },
    );
  }
}
