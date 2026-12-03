import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/guard_dashboard_bloc.dart';
import '../widgets/guard_emergency_banner.dart';
import '../widgets/guard_home_sections.dart';
import '../widgets/guard_support_home_view.dart';

/// Tab 1 (`/guard/home`) — **Trực cổng hôm nay**.
///
/// Tự thích ứng theo chức danh (`AuthUser.isNonSecuritySupportStaff`):
/// - Nhân viên hỗ trợ (`nurse`/`cleaner`/`maintenance`/`driver`) hiển thị
///   [GuardSupportHomeView] tinh gọn mà không gọi các API an ninh cổng không cần thiết.
/// - Bảo vệ trực cổng (`security`) hiển thị bảng điều phối trực cổng rút gọn.
class GuardHomePage extends StatelessWidget {
  const GuardHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = _readUser(context);
    final isSupportStaff = user?.isNonSecuritySupportStaff ?? false;

    return BlocProvider(
      create: (_) => sl<GuardDashboardBloc>()..add(GuardDashboardLoaded(supportStaffOnly: isSupportStaff)),
      child: GuardHomeView(user: user),
    );
  }

  static AuthUser? _readUser(BuildContext context) {
    try {
      return context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class GuardHomeView extends StatelessWidget {
  const GuardHomeView({super.key, this.user, this.now});

  final AuthUser? user;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUser = user;

    if (currentUser != null && currentUser.isNonSecuritySupportStaff) {
      return BlocBuilder<GuardDashboardBloc, GuardDashboardState>(
        builder: (context, state) => GuardSupportHomeView(
          user: currentUser,
          activeEmergency: state.activeEmergency,
          onRefresh: () async {
            final bloc = context.read<GuardDashboardBloc>()..add(const GuardDashboardRefreshed());
            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
          },
        ),
      );
    }

    return BlocListener<GuardDashboardBloc, GuardDashboardState>(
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
        body: BlocBuilder<GuardDashboardBloc, GuardDashboardState>(
          builder: (context, state) {
            final alertCount =
                state.openIncidentsCount +
                state.pendingHandoversCount +
                ((state.activeEmergency?.isActive ?? false) ? 1 : 0);

            return Column(
              children: [
                HnManagementTopBar(
                  actions: [
                    if (isTenantModuleEnabled(context, TenantModules.notifications))
                      LucianBellButton(
                        unreadCount: alertCount,
                        tooltip: 'Thông báo',
                        semanticLabel: 'Thông báo an ninh cổng',
                        onTap: () => context.push(NotificationsPaths.forRole(UserRole.guard)),
                      ),
                  ],
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    onRetry: () => context.read<GuardDashboardBloc>().add(const GuardDashboardLoaded()),
                    onRefresh: () async {
                      final bloc = context.read<GuardDashboardBloc>()..add(const GuardDashboardRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => _SecurityHomeBody(state: state, now: now),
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

class _SecurityHomeBody extends StatelessWidget {
  const _SecurityHomeBody({required this.state, this.now});

  final GuardDashboardState state;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardDashboardBloc>();
    final theme = Theme.of(context);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final busy = state.submitStatus == SubmitStatus.submitting;
    final dateDisplay = Formatters.dateKeyDisplay(state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(now));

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
                eyebrow: 'BẢO VỆ CỔNG',
                title: 'Trực cổng · $dateDisplay',
                subtitle: 'Kiểm soát khách ra vào, đón trả trẻ an toàn, giao nhận hàng và xử lý sự cố.',
              ),
              if (state.activeEmergency != null && state.activeEmergency!.isActive) ...[
                GuardEmergencyBanner(emergency: state.activeEmergency!),
                const SizedBox(height: AppSpacing.sm),
              ],
              GuardKpiGrid(state: state),
              const AppSectionHeader(title: 'Tác vụ trực cổng nhanh', topPadding: AppSpacing.md),
              const GuardQuickShortcutsStrip(),
              const SizedBox(height: AppSpacing.sm),
              GuardShiftChecklistCard(state: state),
              const AppSectionHeader(title: 'Khách đang ở trong trường'),
              GuardInsideVisitorsSection(
                visitors: state.visitorsInside,
                busy: busy,
                onCheckout: (visitor) async {
                  final ok = await showAppConfirmDialog(
                    context,
                    title: 'Xác nhận khách rời trường',
                    message: 'Ghi nhận khách ${visitor.fullName} đã rời khỏi cổng trường?',
                    confirmLabel: 'Xác nhận ra cổng',
                    icon: Icons.logout_rounded,
                  );
                  if (ok && context.mounted) {
                    bloc.add(GuardDashboardVisitorCheckedOut(visitor.id));
                  }
                },
              ),
              if (state.openIncidents.isNotEmpty) ...[
                const AppSectionHeader(title: 'Sự cố an ninh đang theo dõi'),
                for (final inc in state.openIncidents.take(3)) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: AppCardHeader(
                      title: Text(inc.location, style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        inc.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: AppStatusChip(
                        label: inc.isHighPriority ? 'Ưu tiên cao' : 'Đang mở',
                        tone: inc.isHighPriority ? StatusTone.danger : StatusTone.warning,
                        dense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
              const AppSectionHeader(title: 'Quét mặt Hikvision gần nhất'),
              GuardLiveScanStrip(events: state.liveEvents),
            ],
          ),
        ),
      ),
    );
  }
}
