import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/principal_task.dart';
import '../bloc/staff_tasks_bloc.dart';
import '../widgets/create_task_sheet.dart';
import '../widgets/staff_task_cards.dart';
import '../widgets/staff_task_detail_sheet.dart';

/// Màn hình danh sách nhiệm vụ giao việc từ Ban Giám hiệu (`/<role>/tasks`).
class StaffTasksPage extends StatelessWidget {
  const StaffTasksPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.teacher);
    return BlocProvider(
      create: (_) => sl<StaffTasksBloc>()..add(const StaffTasksLoaded()),
      child: StaffTasksView(isExecutive: role == UserRole.principal, embedded: embedded),
    );
  }
}

class StaffTasksView extends StatefulWidget {
  const StaffTasksView({super.key, required this.isExecutive, this.embedded = false});

  final bool isExecutive;
  final bool embedded;

  @override
  State<StaffTasksView> createState() => _StaffTasksViewState();
}

enum _TaskQuickFilter { all, today, overdue }

class _StaffTasksViewState extends State<StaffTasksView> {
  PrincipalTaskStatus? _filter;
  _TaskQuickFilter _quickFilter = _TaskQuickFilter.all;

  void _selectFilter(PrincipalTaskStatus? next) {
    setState(() => _filter = next);
    context.read<StaffTasksBloc>().add(StaffTasksLoaded(statusFilter: next));
  }

  List<PrincipalTask> _applyQuickFilter(List<PrincipalTask> tasks) {
    final todayKey = SchoolTime.todayKey();
    return switch (_quickFilter) {
      _TaskQuickFilter.all => tasks,
      _TaskQuickFilter.today =>
        tasks.where((t) => t.dueDate != null && SchoolTime.dateKey(t.dueDate!) == todayKey).toList(growable: false),
      _TaskQuickFilter.overdue => tasks.where((t) => t.isOverdue).toList(growable: false),
    };
  }

  void _openTaskDetail(BuildContext context, PrincipalTask task, bool busy) {
    showStaffTaskDetailSheet(
      context,
      task: task,
      isExecutive: widget.isExecutive,
      busy: busy,
      onAccept: () => context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.inProgress),
      ),
      onComplete: () => _completeTask(context, task),
      onRequestReview: () => _requestReview(context, task),
    );
  }

  Future<void> _completeTask(BuildContext context, PrincipalTask task) async {
    final result = await showAppReasonDialog(
      context,
      title: 'Báo cáo hoàn tất nhiệm vụ',
      label: 'Kết quả thực hiện *',
      message: task.title,
      confirmLabel: 'Xác nhận hoàn tất',
    );
    if (result != null && result.trim().isNotEmpty && context.mounted) {
      context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.completed, resultNote: result.trim()),
      );
    }
  }

  Future<void> _requestReview(BuildContext context, PrincipalTask task) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Yêu cầu bộ phận xem lại',
      label: 'Ý kiến chỉ đạo',
      message: task.title,
      confirmLabel: 'Gửi yêu cầu',
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<StaffTasksBloc>().add(
        StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.needsReview, note: note.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final canPop = !widget.embedded && Navigator.of(context).canPop();

    return BlocListener<StaffTasksBloc, StaffTasksState>(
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
        floatingActionButton: widget.isExecutive
            ? FloatingActionButton.extended(
                onPressed: () => showCreatePrincipalTaskSheet(context, bloc: context.read<StaffTasksBloc>()),
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Giao việc'),
              )
            : null,
        body: Column(
          children: [
            HnManagementTopBar(
              title: widget.isExecutive ? 'Giao việc các bộ phận' : 'Nhiệm vụ Ban Giám hiệu',
              showBrandLogo: false,
              leading: canPop ? const BackButton() : null,
            ),
            Expanded(
              child: BlocBuilder<StaffTasksBloc, StaffTasksState>(
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  showLastUpdated: true,
                  emptyTitle: 'Chưa có nhiệm vụ nào',
                  emptyMessage: widget.isExecutive
                      ? 'Nhấn "Giao việc" để tạo nhiệm vụ mới cho bộ phận.'
                      : 'Hiện tại bộ phận của bạn chưa có công việc mới cần xử lý.',
                  emptyIcon: Icons.task_alt_rounded,
                  onRetry: () => context.read<StaffTasksBloc>().add(StaffTasksLoaded(statusFilter: _filter)),
                  onRefresh: () async {
                    final bloc = context.read<StaffTasksBloc>()..add(const StaffTasksRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (_) {
                    final busy = state.submitStatus == SubmitStatus.submitting;
                    final visibleTasks = _applyQuickFilter(state.tasks);
                    final todayKey = SchoolTime.todayKey();
                    final todayCount = state.tasks
                        .where((t) => t.dueDate != null && SchoolTime.dateKey(t.dueDate!) == todayKey)
                        .length;
                    final overdueCount = state.tasks.where((t) => t.isOverdue).length;
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            AppSpacing.xxs,
                            gutter,
                            widget.isExecutive ? 96 : AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              HnPageHeading(
                                eyebrow: 'CÔNG VIỆC NỘI BỘ',
                                title: widget.isExecutive ? 'Điều phối nhiệm vụ bộ phận' : 'Nhiệm vụ từ Ban Giám hiệu',
                                subtitle: widget.isExecutive
                                    ? 'Theo dõi tiến độ xử lý, giao việc mới và yêu cầu xem lại khi cần.'
                                    : 'Tiếp nhận công việc được giao và cập nhật báo cáo kết quả thực hiện.',
                              ),
                              StaffTasksSummarySection(tasks: state.tasks),
                              const SizedBox(height: AppSpacing.sm),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final (qf, label) in [
                                      (_TaskQuickFilter.all, 'Tất cả (${state.tasks.length})'),
                                      (_TaskQuickFilter.today, 'Hôm nay ($todayCount)'),
                                      (_TaskQuickFilter.overdue, 'Quá hạn ($overdueCount)'),
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                                        child: AppFilterChip(
                                          label: label,
                                          selected: _quickFilter == qf,
                                          onSelected: (_) => setState(() => _quickFilter = qf),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    AppFilterChip(
                                      label: 'Mọi trạng thái',
                                      selected: _filter == null,
                                      onSelected: (_) => _selectFilter(null),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    for (final s in PrincipalTaskStatus.values) ...[
                                      AppFilterChip(
                                        label: s.label,
                                        selected: _filter == s,
                                        onSelected: (_) => _selectFilter(s),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                    ],
                                  ],
                                ),
                              ),
                              if (visibleTasks.isEmpty) ...[
                                const SizedBox(height: AppSpacing.sm),
                                AppFilterEmptyState(
                                  title: 'Không có nhiệm vụ phù hợp bộ lọc',
                                  message: 'Thử chọn mốc thời gian khác hoặc xóa bộ lọc để xem toàn bộ nhiệm vụ.',
                                  clearLabel: 'Xóa bộ lọc',
                                  onClearFilter: () => setState(() => _quickFilter = _TaskQuickFilter.all),
                                ),
                              ] else ...[
                                const SizedBox(height: AppSpacing.sm),
                                StaffTasksChecklistCard(
                                  tasks: visibleTasks,
                                  isExecutive: widget.isExecutive,
                                  busy: busy,
                                  onOpenDetail: (t) => _openTaskDetail(context, t, busy),
                                  onAccept: (t) => context.read<StaffTasksBloc>().add(
                                    StaffTaskStatusUpdated(taskId: t.id, status: PrincipalTaskStatus.inProgress),
                                  ),
                                  onComplete: (t) => _completeTask(context, t),
                                ),
                                AppSectionHeader(
                                  title: 'Chi tiết công việc (${visibleTasks.length})',
                                  topPadding: AppSpacing.md,
                                ),
                                for (final task in visibleTasks) ...[
                                  StaffTaskDetailCard(
                                    task: task,
                                    isExecutive: widget.isExecutive,
                                    busy: busy,
                                    onTap: () => _openTaskDetail(context, task, busy),
                                    onAccept: () => context.read<StaffTasksBloc>().add(
                                      StaffTaskStatusUpdated(taskId: task.id, status: PrincipalTaskStatus.inProgress),
                                    ),
                                    onComplete: () => _completeTask(context, task),
                                    onRequestReview: () => _requestReview(context, task),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
