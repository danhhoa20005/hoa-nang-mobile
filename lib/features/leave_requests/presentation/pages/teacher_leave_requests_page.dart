import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../../parent_home/presentation/widgets/selection_scope.dart';
import '../bloc/leave_request_list_bloc.dart';
import '../widgets/leave_request_card.dart';

/// `/teacher/leave-requests` — giáo viên xem (chỉ đọc) đơn xin nghỉ của lớp đang chọn.
///
/// SECURITY: TUYỆT ĐỐI KHÔNG có nút duyệt/từ chối (quyền chỉ thuộc admin/principal).
class TeacherLeaveRequestsPage extends StatelessWidget {
  const TeacherLeaveRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedClassId = context.read<ClassSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<LeaveRequestListBloc>();
        if (selectedClassId != null) bloc.add(LeaveRequestListStarted(classroomId: selectedClassId));
        return bloc;
      },
      child: const _TeacherLeaveRequestsView(),
    );
  }
}

class _TeacherLeaveRequestsView extends StatelessWidget {
  const _TeacherLeaveRequestsView();

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<LeaveRequestListBloc>()..add(const LeaveRequestListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leaveRequestsTeacherTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.sm),
            child: ClassSwitcher(),
          ),
        ],
      ),
      body: ClassScope(
        onChanged: (classroom) =>
            context.read<LeaveRequestListBloc>().add(LeaveRequestListStarted(classroomId: classroom.id)),
        builder: (context, _) => BlocConsumer<LeaveRequestListBloc, LeaveRequestListState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatusFilterBar(state: state),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.leaveRequestsEmptyTitle,
                  emptyMessage: l10n.leaveRequestsEmptyTeacherMessage,
                  emptyIcon: Icons.event_busy_outlined,
                  builder: (_) => _TeacherLeaveList(state: state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.state});

  final LeaveRequestListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<LeaveRequestListBloc>();
    final filters = [
      (null, l10n.leaveRequestsFilterAll),
      ('pending', l10n.statusPending),
      ('approved', l10n.statusApproved),
      ('rejected', l10n.statusRejected),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          for (var i = 0; i < filters.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            AppFilterChip(
              label: filters[i].$2,
              count: state.countFor(filters[i].$1),
              selected: state.statusFilter == filters[i].$1,
              onSelected: (_) => bloc.add(LeaveRequestStatusFilterChanged(filters[i].$1)),
            ),
          ],
        ],
      ),
    );
  }
}

class _TeacherLeaveList extends StatelessWidget {
  const _TeacherLeaveList({required this.state});

  final LeaveRequestListState state;

  @override
  Widget build(BuildContext context) {
    final items = state.visibleItems;
    final theme = Theme.of(context);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LastUpdatedLabel(time: state.lastUpdated),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                context.l10n.leaveRequestsTeacherReadOnlyHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          );
        }
        return LeaveRequestCard(item: items[index - 1], showStudent: true, showRequester: true);
      },
    );
  }
}
