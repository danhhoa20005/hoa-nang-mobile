import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/parent_care_bloc.dart';
import '../widgets/parent_care_timeline.dart';

/// Tab Sổ bé (`/parent/care`): gộp sổ lớp + nhật ký riêng của con đang chọn.
class ParentCareBookPage extends StatelessWidget {
  const ParentCareBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ParentCareBloc>(), child: const ParentCareBookView());
  }
}

/// Nội dung trang Sổ bé (tách riêng để dễ kiểm thử với MockBloc).
class ParentCareBookView extends StatefulWidget {
  const ParentCareBookView({super.key});

  @override
  State<ParentCareBookView> createState() => _ParentCareBookViewState();
}

class _ParentCareBookViewState extends State<ParentCareBookView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncChild(context.read<ChildSelectorBloc>().state.selected);
    });
  }

  void _syncChild(StudentSummary? child) {
    if (child == null) return;
    context.read<ParentCareBloc>().add(ParentCareStudentChanged(studentId: child.id, classroomId: child.classroomId));
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentCareBloc>();
    bloc.add(const ParentCareRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _pickFilterDate(String? currentKey) async {
    final today = SchoolTime.now();
    final initial = SchoolTime.parseDateKey(currentKey) ?? DateTime(today.year, today.month, today.day);
    final picked = await pickAppDate(
      context,
      initial: initial,
      first: DateTime(today.year - 1),
      last: DateTime(today.year, today.month, today.day),
    );
    if (picked != null && mounted) {
      context.read<ParentCareBloc>().add(ParentCareFilterChanged(SchoolTime.dateKey(picked)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.classroomId != b.selected?.classroomId,
          listener: (_, state) => _syncChild(state.selected),
        ),
        BlocListener<ParentCareBloc, ParentCareState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, state) {
            final msg = failureMessage(ctx.l10n, state.failure!);
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg)));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.dailyCareParentTitle)),
        body: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
          builder: (context, childState) {
            final child = childState.selected;
            if (childState.status == LoadStatus.loading && child == null) {
              return const Padding(padding: AppSpacing.page, child: AppSkeleton());
            }
            if (childState.status == LoadStatus.failure && child == null && childState.failure != null) {
              return AppErrorState(
                failure: childState.failure!,
                onRetry: () => context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed()),
              );
            }
            if (child == null) {
              return AppEmptyState(title: l10n.dailyCareNoChildSelected, icon: Icons.child_care_outlined);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                  child: ChildSwitcher(),
                ),
                BlocSelector<ParentCareBloc, ParentCareState, String?>(
                  selector: (s) => s.filterDateKey,
                  builder: (ctx, filterKey) => CareDateFilterStrip(
                    selectedDateKey: filterKey,
                    onSelected: (k) => ctx.read<ParentCareBloc>().add(ParentCareFilterChanged(k)),
                    onPickDate: () => _pickFilterDate(filterKey),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: BlocBuilder<ParentCareBloc, ParentCareState>(
                    builder: (context, state) => AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
                      onRefresh: _refresh,
                      emptyTitle: l10n.dailyCareEmptyTitle,
                      emptyMessage: l10n.dailyCareEmptyMessage,
                      emptyIcon: Icons.menu_book_outlined,
                      emptyIllustrationAsset: AppAssets.illustrationEmptyCare,
                      lastUpdated: state.lastUpdated,
                      builder: (ctx) => ParentCareTimeline(child: child, state: state),
                    ),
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
