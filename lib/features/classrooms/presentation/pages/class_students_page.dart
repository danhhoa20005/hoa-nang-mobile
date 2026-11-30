import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../classrooms_routes.dart';
import '../bloc/class_selector_bloc.dart';
import '../bloc/class_students_bloc.dart';
import '../widgets/class_switcher.dart';

/// Tab `/teacher/class` — danh sách học sinh lớp kèm tìm kiếm, lọc trạng thái
/// điểm danh hôm nay và phân trang.
class ClassStudentsPage extends StatelessWidget {
  const ClassStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = context.read<ClassSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ClassStudentsBloc>();
        if (classId != null) bloc.add(ClassStudentsScopeChanged(classId));
        return bloc;
      },
      child: BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId != null,
        listener: (context, s) => context.read<ClassStudentsBloc>().add(ClassStudentsScopeChanged(s.selectedId!)),
        child: const ClassStudentsView(),
      ),
    );
  }
}

class ClassStudentsView extends StatefulWidget {
  const ClassStudentsView({super.key});

  @override
  State<ClassStudentsView> createState() => _ClassStudentsViewState();
}

class _ClassStudentsViewState extends State<ClassStudentsView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      context.read<ClassStudentsBloc>().add(const ClassStudentsNextPageRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.classroomsTitle)),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ClassStudentsBloc, ClassStudentsState>(
            listenWhen: (a, b) => a.classroomId != b.classroomId,
            listener: (_, _) => _searchController.clear(),
          ),
          BlocListener<ClassStudentsBloc, ClassStudentsState>(
            listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
            listener: (context, s) =>
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
          ),
        ],
        child: BlocBuilder<ClassStudentsBloc, ClassStudentsState>(
          builder: (context, state) {
            if (state.classroomId == null) return const _NoClassState();
            return _Content(state: state, searchController: _searchController, scrollController: _scrollController);
          },
        ),
      ),
    );
  }
}

class _NoClassState extends StatelessWidget {
  const _NoClassState();

  @override
  Widget build(BuildContext context) {
    final classBloc = _maybeClassBloc(context);
    if (classBloc == null) {
      return AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined);
    }
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, s) {
        if (s.status.isBusy) {
          return const SingleChildScrollView(padding: AppSpacing.page, child: AppSkeleton());
        }
        if (s.status == LoadStatus.failure && s.failure != null) {
          return AppErrorState(
            failure: s.failure!,
            onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed()),
          );
        }
        return AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined);
      },
    );
  }

  ClassSelectorBloc? _maybeClassBloc(BuildContext context) {
    try {
      return context.read<ClassSelectorBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state, required this.searchController, required this.scrollController});

  final ClassStudentsState state;
  final TextEditingController searchController;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
          child: Row(
            children: [
              const Expanded(child: ClassSwitcher()),
              LastUpdatedLabel(time: state.lastUpdated),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppSearchBar(
            controller: searchController,
            hint: l10n.classroomsSearchHint,
            onChanged: (q) => bloc.add(ClassStudentsSearchChanged(q)),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        _FilterBar(state: state),
        if (state.attendanceFailure != null && state.status.hasContent)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: AppErrorState(
                failure: state.attendanceFailure!,
                compact: true,
                onRetry: () => bloc.add(const ClassStudentsRefreshed()),
              ),
            ),
          ),
        Expanded(
          child: AsyncContent(
            status: state.status,
            failure: state.failure,
            lastUpdated: state.lastUpdated,
            emptyTitle: state.search.isEmpty ? l10n.classroomsEmptyStudents : l10n.classroomsEmptySearch,
            emptyIcon: Icons.person_search_outlined,
            onRetry: () => bloc.add(const ClassStudentsRefreshed()),
            onRefresh: () async {
              bloc.add(const ClassStudentsRefreshed());
              await bloc.stream.firstWhere((s) => !s.status.isBusy);
            },
            builder: (context) => _StudentList(state: state, controller: scrollController),
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.state});

  final ClassStudentsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final items = [
      (AttendanceStatusFilter.all, l10n.classroomsFilterAll),
      (AttendanceStatusFilter.present, l10n.statusPresent),
      (AttendanceStatusFilter.late, l10n.statusLate),
      (AttendanceStatusFilter.absent, l10n.statusAbsent),
      (AttendanceStatusFilter.absentPermission, l10n.statusAbsentPermission),
      (AttendanceStatusFilter.notRecorded, l10n.statusNotRecorded),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          for (final (filter, label) in items) ...[
            AppFilterChip(
              label: label,
              selected: state.filter == filter,
              count: state.status.hasContent ? state.countFor(filter) : null,
              onSelected: (_) => bloc.add(ClassStudentsFilterChanged(filter)),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _StudentList extends StatelessWidget {
  const _StudentList({required this.state, required this.controller});

  final ClassStudentsState state;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ClassStudentsBloc>();
    final visible = state.visibleStudents;
    if (visible.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        child: AppEmptyState(
          title: l10n.classroomsEmptyFilter,
          icon: Icons.filter_list_off_rounded,
          action: state.hasMore
              ? AppButton(
                  label: l10n.classroomsLoadMore,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  loading: state.isLoadingMore,
                  onPressed: () => bloc.add(const ClassStudentsNextPageRequested()),
                )
              : AppButton(
                  label: l10n.classroomsClearFilter,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () => bloc.add(const ClassStudentsFilterChanged(AttendanceStatusFilter.all)),
                ),
        ),
      );
    }
    final showFooter = state.hasMore || state.isLoadingMore || state.loadMoreFailure != null;
    return ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: visible.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        if (index >= visible.length) return _LoadMoreFooter(state: state);
        final student = visible[index];
        final record = state.attendanceFor(student.id);
        final presentation = StatusPresentation.attendance(context, record?.rawStatus);
        final subtitleParts = [
          if (student.studentCode.isNotEmpty) student.studentCode,
          if (student.birthDate != null) Formatters.date(student.birthDate),
        ];
        return StudentCard(
          name: student.fullName,
          subtitle: subtitleParts.isEmpty ? null : subtitleParts.join(' · '),
          badges: [presentation.chip(dense: true)],
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(ClassroomsPaths.studentDetail(student.id)),
        );
      },
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state});

  final ClassStudentsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ClassStudentsBloc>();
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreFailure != null) {
      return AppErrorState(
        failure: state.loadMoreFailure!,
        compact: true,
        onRetry: () => bloc.add(const ClassStudentsNextPageRequested()),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: AppButton(
        label: context.l10n.classroomsLoadMore,
        variant: AppButtonVariant.outlined,
        onPressed: () => bloc.add(const ClassStudentsNextPageRequested()),
      ),
    );
  }
}
