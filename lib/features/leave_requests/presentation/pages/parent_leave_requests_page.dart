import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/leave_request.dart';
import '../bloc/leave_request_list_bloc.dart';

/// `/parent/leave-requests` (P12) — danh sách đơn xin nghỉ của con đang chọn:
/// [HnPageHeading], lưu ý thời gian duyệt (**Lucian #072**), dải chỉ số (**Lucian #098**) và thẻ nhóm trắng.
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
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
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
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
              child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                builder: (ctx, childState) {
                  final child = childState.selected;
                  if (child == null) return const SizedBox.shrink();
                  return HnContextSelectorCard(
                    leading: AppAvatar(name: child.fullName, size: 38),
                    title: child.fullName,
                    subtitle: child.className.isNotEmpty ? child.className : null,
                    semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                    onTap: childState.hasMultiple ? () => showChildPicker(ctx) : null,
                  );
                },
              ),
            ),
            Expanded(
              child: BlocConsumer<LeaveRequestListBloc, LeaveRequestListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: (state.status == LoadStatus.empty && state.allItems.isNotEmpty)
                      ? LoadStatus.success
                      : state.status,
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
    final l10n = context.l10n;
    final sem = context.semantic;
    final items = state.visibleItems;
    final approved = state.countFor('approved');
    final pending = state.countFor('pending');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl * 3),
      children: [
        HnPageHeading(
          eyebrow: l10n.leaveRequestsHeroEyebrow,
          title: l10n.leaveRequestsHeroTitle,
          subtitle: l10n.leaveRequestsHeroSubtitle,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        LucianInlineAlert(
          title: l10n.leaveRequestsCutoffTitle,
          message: l10n.leaveRequestsCutoffMessage,
          tone: LucianAlertTone.info,
          icon: Icons.schedule_rounded,
          dismissible: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.leaveRequestsStatTotal, value: '${state.allItems.length}'),
            HnStatItem(label: l10n.statusApproved, value: '$approved', accentColor: sem.success),
            HnStatItem(label: l10n.statusPending, value: '$pending', accentColor: sem.warning),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LastUpdatedLabel(time: state.lastUpdated),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (String? key, String label) in [
                (null, '${l10n.leaveRequestsFilterAll} (${state.allItems.length})'),
                ('pending', '${l10n.statusPending} (${state.countFor('pending')})'),
                ('approved', '${l10n.statusApproved} (${state.countFor('approved')})'),
                ('rejected', '${l10n.statusRejected} (${state.countFor('rejected')})'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: label,
                    selected: state.statusFilter == key,
                    onSelected: (_) => context.read<LeaveRequestListBloc>().add(LeaveRequestStatusFilterChanged(key)),
                  ),
                ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.leaveRequestsSubmittedHeader, topPadding: AppSpacing.sm),
        if (items.isEmpty)
          AppFilterEmptyState(
            title: l10n.leaveRequestsEmptyFilterTitle,
            message: l10n.leaveRequestsEmptyFilterMessage,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () => context.read<LeaveRequestListBloc>().add(const LeaveRequestStatusFilterChanged(null)),
          )
        else
          HnGroupedCard(children: [for (final item in items) _LeaveRequestGroupedRow(item: item)]),
      ],
    );
  }
}

class _LeaveRequestGroupedRow extends StatelessWidget {
  const _LeaveRequestGroupedRow({required this.item});

  final LeaveRequest item;

  String _dateLabel(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final start = SchoolTime.parseDateKey(item.startDate);
    final end = SchoolTime.parseDateKey(item.endDate);
    final startText = start != null ? Formatters.date(start, locale) : item.startDate;
    final endText = end != null ? Formatters.date(end, locale) : item.endDate;
    if (item.startDate == item.endDate || endText.isEmpty) return startText;
    return context.l10n.leaveRequestsDateRange(startText, endText);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final act = context.activityColors;
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnIconPod.fromTone(
            asset: HoaNangKitAssets.moduleCalendar,
            tone: act.attendance,
            size: 38,
            iconSize: 22,
            borderRadius: 12,
            elevated: false,
            fallbackIcon: Icons.calendar_today_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Text(_dateLabel(context), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    StatusPresentation.request(context, item.status).chip(dense: true),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(item.reason, style: theme.textTheme.bodyMedium),
                if (item.hasReview) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.leaveRequestsReviewSection, style: theme.textTheme.labelLarge),
                        if (item.reviewNote.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(item.reviewNote, style: theme.textTheme.bodyMedium),
                        ],
                        if (item.reviewerName.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(l10n.leaveRequestsReviewer(item.reviewerName), style: muted),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
