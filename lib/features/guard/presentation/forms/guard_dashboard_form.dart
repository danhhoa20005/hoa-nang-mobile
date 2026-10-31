import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/guard_bloc.dart';
import '../bloc/guard_event.dart';
import '../bloc/guard_state.dart';
import '../widgets/guard_incident_card.dart';
import '../widgets/guard_summary_banner.dart';
import '../widgets/guard_visitor_card.dart';

/// Biểu mẫu trang chủ trực cổng của Bảo vệ (`GuardDashboardForm` — `P2-01`).
class GuardDashboardForm extends StatelessWidget {
  const GuardDashboardForm({super.key});

  void _reload(BuildContext context) {
    context.read<GuardBloc>().add(const GuardDashboardRequested());
  }

  Future<void> _openAndRefresh(BuildContext context, String route) async {
    final changed = await Navigator.of(context).pushNamed(route);
    if (changed == true && context.mounted) {
      _reload(context);
    }
  }

  Future<void> _confirmCheckout(
    BuildContext context,
    String visitorId,
    String fullName,
  ) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Xác nhận khách rời trường',
      message:
          'Xác nhận khách "$fullName" đã hoàn tất công việc và rời khỏi cổng trường?',
      confirmLabel: 'Xác nhận',
    );
    if (!confirmed || !context.mounted) return;
    context.read<GuardBloc>().add(GuardVisitorCheckedOut(visitorId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GuardBloc, GuardState>(
      listenWhen: (prev, curr) =>
          prev.actionMessage != curr.actionMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg != null && state.status == GuardStatus.success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        }
      },
      builder: (context, state) {
        return switch (state.status) {
          GuardStatus.initial || GuardStatus.loading => const AppLoadingView(
            message: 'Đang tải thông tin ca trực cổng...',
          ),
          GuardStatus.failure => AppErrorView(
            message:
                state.errorMessage ?? 'Không thể tải dữ liệu trực cổng trường.',
            onRetry: () => _reload(context),
          ),
          GuardStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(context),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                GuardSummaryBanner(
                  date: state.activeDate,
                  visitorsInsideCount: state.visitorsInsideCount,
                  openIncidentsCount: state.openIncidentsCount,
                  onCreateVisitor: () =>
                      _openAndRefresh(context, AppRoutes.createGuardVisitor),
                  onCreateIncident: () =>
                      _openAndRefresh(context, AppRoutes.createGuardIncident),
                  onOpenTimekeeping: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.staffTimekeeping),
                  onOpenStaffHr: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.staffHrOverview),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Khách đang trong trường (${state.visitors.length})',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                if (state.visitors.isEmpty)
                  const AppEmptyView(
                    title: 'Hiện không có khách nào đang trong trường.',
                    icon: Icons.how_to_reg_outlined,
                  )
                else
                  for (final visitor in state.visitors)
                    GuardVisitorCard(
                      visitor: visitor,
                      isSubmitting: state.isSubmitting,
                      onCheckOut: () => _confirmCheckout(
                        context,
                        visitor.id,
                        visitor.fullName,
                      ),
                    ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Sự cố an ninh đang theo dõi (${state.incidents.length})',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                if (state.incidents.isEmpty)
                  const AppEmptyView(
                    title: 'Không có sự cố an ninh nào đang mở.',
                    icon: Icons.verified_user_outlined,
                  )
                else
                  for (final inc in state.incidents)
                    GuardIncidentCard(incident: inc),
              ],
            ),
          ),
        };
      },
    );
  }
}
