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
import '../../feedback_routes.dart';
import '../bloc/feedback_list_bloc.dart';
import '../widgets/feedback_card.dart';

/// `/parent/feedback` — lịch sử góp ý + phản hồi của nhà trường cho con đang chọn.
class FeedbackListPage extends StatelessWidget {
  const FeedbackListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      // NOTE: lazy=false để event đầu tiên dùng đúng con đang chọn; đổi con
      // sau đó được ChildScope chuyển thành event (restartable).
      lazy: false,
      create: (_) {
        final bloc = sl<FeedbackListBloc>();
        if (selectedId != null) bloc.add(FeedbackListStarted(selectedId));
        return bloc;
      },
      child: const _FeedbackListView(),
    );
  }
}

class _FeedbackListView extends StatelessWidget {
  const _FeedbackListView();

  Future<void> _create(BuildContext context) async {
    final created = await context.push<bool>(FeedbackPaths.parentNew);
    if (created != true || !context.mounted) return;
    context.read<FeedbackListBloc>().add(const FeedbackListRefreshed());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.feedbackSubmitted)));
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<FeedbackListBloc>()..add(const FeedbackListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasChild = context.select<ChildSelectorBloc, bool>((b) => b.state.selected != null);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      floatingActionButton: hasChild
          ? FloatingActionButton.extended(
              onPressed: () => _create(context),
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(l10n.feedbackNewAction),
            )
          : null,
      body: ChildScope(
        onChanged: (child) => context.read<FeedbackListBloc>().add(FeedbackListStarted(child.id)),
        builder: (context, _) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
              child: ChildSwitcher(),
            ),
            Expanded(
              child: BlocConsumer<FeedbackListBloc, FeedbackListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<FeedbackListBloc>().add(const FeedbackListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.feedbackEmptyTitle,
                  emptyMessage: l10n.feedbackEmptyMessage,
                  emptyIcon: Icons.forum_outlined,
                  builder: (_) => _FeedbackList(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackList extends StatelessWidget {
  const _FeedbackList({required this.state});

  final FeedbackListState state;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      // NOTE: chừa chỗ cho FAB để thẻ cuối không bị che.
      padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl * 3),
      itemCount: state.items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) return LastUpdatedLabel(time: state.lastUpdated);
        return FeedbackCard(item: state.items[index - 1]);
      },
    );
  }
}
