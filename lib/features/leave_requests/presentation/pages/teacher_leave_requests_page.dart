import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../bloc/leave_request_list_bloc.dart';
import '../widgets/leave_request_card.dart';

/// `/teacher/leave-requests` — giáo viên xem (chỉ đọc) đơn xin nghỉ của lớp đang chọn
/// và đối chiếu nhanh với trạng thái điểm danh hôm nay.
///
/// SECURITY: TUYỆT ĐỐI KHÔNG có nút duyệt/từ chối (quyền chỉ thuộc admin/principal — 59.4).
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
              if (state.availableMonths.isNotEmpty) _MonthFilterBar(state: state),
              Expanded(
                child: AsyncContent(
                  status: (state.status == LoadStatus.empty && state.allItems.isNotEmpty)
                      ? LoadStatus.success
                      : state.status,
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
      ('cancelled', l10n.rdLeaveFilterCancelled),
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

class _MonthFilterBar extends StatelessWidget {
  const _MonthFilterBar({required this.state});

  final LeaveRequestListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<LeaveRequestListBloc>();
    final months = state.availableMonths;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: AppFilterChip(
              label: l10n.rdLeaveFilterAllMonths,
              selected: state.monthFilter == null,
              onSelected: (_) => bloc.add(const LeaveRequestMonthFilterChanged(null)),
            ),
          ),
          for (final month in months)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: AppFilterChip(
                label: Formatters.period(month),
                selected: state.monthFilter == month,
                onSelected: (_) => bloc.add(LeaveRequestMonthFilterChanged(month)),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeacherLeaveList extends StatelessWidget {
  const _TeacherLeaveList({required this.state});

  final LeaveRequestListState state;

  Future<void> _openAttendance(BuildContext context) async {
    if (GoRouter.maybeOf(context) == null) return;
    await context.push<Object?>(AttendancePaths.teacher);
    if (context.mounted) {
      context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = state.visibleItems;
    final theme = Theme.of(context);
    final todayKey = state.attendanceDateKey.isNotEmpty ? state.attendanceDateKey : SchoolTime.todayKey();
    final hasAttFailure = state.attendanceFailure != null;

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [
          if (hasAttFailure) ...[
            LucianInlineAlert(
              title: l10n.ptUpLeaveAttLoadFailed,
              message: failureMessage(l10n, state.attendanceFailure!),
              tone: LucianAlertTone.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppFilterEmptyState(
            title: l10n.leaveRequestsEmptyFilterTitle,
            message: l10n.leaveRequestsEmptyFilterMessage,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () {
              final bloc = context.read<LeaveRequestListBloc>()..add(const LeaveRequestStatusFilterChanged(null));
              if (state.monthFilter != null) {
                bloc.add(const LeaveRequestMonthFilterChanged(null));
              }
            },
          ),
        ],
      );
    }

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
                l10n.leaveRequestsTeacherReadOnlyHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (hasAttFailure) ...[
                const SizedBox(height: AppSpacing.xs),
                LucianInlineAlert(
                  title: l10n.ptUpLeaveAttLoadFailed,
                  message: failureMessage(l10n, state.attendanceFailure!),
                  tone: LucianAlertTone.warning,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
            ],
          );
        }
        final item = items[index - 1];
        final coversToday = item.coversDateKey(todayKey);
        final rawAtt = coversToday && !hasAttFailure ? state.attendanceByStudent[item.studentId] : null;
        String? approvedSyncWarning;
        String? attLabel;
        if (coversToday && !hasAttFailure) {
          if (item.status == 'approved' && rawAtt == null) {
            approvedSyncWarning = l10n.ptUpLeaveApprovedNeedsSync;
          } else if (item.status == 'approved' && rawAtt != 'absent_permission') {
            approvedSyncWarning = l10n.ptUpLeaveApprovedMismatch(StatusPresentation.attendance(context, rawAtt).label);
          } else {
            attLabel = StatusPresentation.attendance(context, rawAtt).label;
          }
        }
        return LeaveRequestCard(
          item: item,
          showStudent: true,
          showRequester: true,
          todayAttendanceStatusLabel: attLabel,
          approvedSyncWarning: approvedSyncWarning,
          onOpenAttendance: coversToday ? () => _openAttendance(context) : null,
        );
      },
    );
  }
}
