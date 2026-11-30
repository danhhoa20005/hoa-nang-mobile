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
import '../../tuition_routes.dart';
import '../bloc/tuition_list_bloc.dart';
import '../widgets/tuition_cards.dart';

/// `/parent/tuition` — danh sách hóa đơn học phí của bé đang chọn (CHỈ ĐỌC).
class TuitionListPage extends StatelessWidget {
  const TuitionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<TuitionListBloc>();
        if (selectedId != null) bloc.add(TuitionListStarted(selectedId));
        return bloc;
      },
      child: const _TuitionListView(),
    );
  }
}

class _TuitionListView extends StatelessWidget {
  const _TuitionListView();

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TuitionListBloc>()..add(const TuitionListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tuitionTitle)),
      body: ChildScope(
        onChanged: (child) => context.read<TuitionListBloc>().add(TuitionListStarted(child.id)),
        builder: (context, _) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
              child: ChildSwitcher(),
            ),
            Expanded(
              child: BlocConsumer<TuitionListBloc, TuitionListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<TuitionListBloc>().add(const TuitionListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.tuitionEmptyTitle,
                  emptyMessage: l10n.tuitionEmptyMessage,
                  emptyIcon: Icons.receipt_long_outlined,
                  builder: (_) => _InvoiceList(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceList extends StatelessWidget {
  const _InvoiceList({required this.state});

  final TuitionListState state;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: state.invoices.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return TuitionSummaryCard(totalRemaining: state.totalRemaining, unpaidCount: state.unpaidCount);
        }
        if (index == 1) return LastUpdatedLabel(time: state.lastUpdated);
        final invoice = state.invoices[index - 2];
        return TuitionInvoiceCard(
          invoice: invoice,
          onTap: () => context.push(TuitionPaths.parentDetail(invoice.id), extra: invoice),
        );
      },
    );
  }
}
