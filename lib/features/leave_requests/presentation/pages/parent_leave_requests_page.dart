import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../parent_home/presentation/widgets/selection_scope.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../leave_requests_routes.dart';
import '../bloc/leave_request_list_bloc.dart';
import '../widgets/leave_request_card.dart';

/// `/parent/leave-requests` — danh sách đơn xin nghỉ của con đang chọn.
class ParentLeaveRequestsPage extends StatelessWidget {
  const ParentLeaveRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<LeaveRequestListBloc>();
        if (selectedId != null) bloc.add(LeaveRequestListStarted(studentId: selectedId));
        return bloc;
      },
      child: const _ParentLeaveRequestsView(),
    );
  }
}

class _ParentLeaveRequestsView extends StatelessWidget {
  const _ParentLeaveRequestsView();

  Future<void> _create(BuildContext context) async {
    final created = await context.push<bool>(LeaveRequestsPaths.parentNew);
    if (created != true || !context.mounted) return;
    context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.leaveRequestsSubmitted)));
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<LeaveRequestListBloc>()..add(const LeaveRequestListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasChild = context.select<ChildSelectorBloc, bool>((b) => b.state.selected != null);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.leaveRequestsTitle)),
      floatingActionButton: hasChild
          ? FloatingActionButton.extended(
              onPressed: () => _create(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.leaveRequestsNewAction),
            )
          : null,
      body: ChildScope(
        onChanged: (child) => context.read<LeaveRequestListBloc>().add(LeaveRequestListStarted(studentId: child.id)),
        builder: (context, _) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
              child: ChildSwitcher(),
            ),
            Expanded(
              child: BlocConsumer<LeaveRequestListBloc, LeaveRequestListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.leaveRequestsEmptyTitle,
                  emptyMessage: l10n.leaveRequestsEmptyParentMessage,
                  emptyIcon: Icons.event_busy_outlined,
                  builder: (_) => _LeaveRequestList(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveRequestList extends StatelessWidget {
  const _LeaveRequestList({required this.state});

  final LeaveRequestListState state;

  @override
  Widget build(BuildContext context) {
    final items = state.visibleItems;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl * 3),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) return LastUpdatedLabel(time: state.lastUpdated);
        return LeaveRequestCard(item: items[index - 1]);
      },
    );
  }
}
