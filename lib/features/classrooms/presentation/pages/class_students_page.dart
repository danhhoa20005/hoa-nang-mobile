import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../bloc/class_students_bloc.dart';
import '../widgets/class_students_list.dart';

/// Tab `/teacher/class` — danh sách học sinh lớp kèm tìm kiếm, lọc trạng thái
/// điểm danh hôm nay và phân trang.
class ClassStudentsPage extends StatelessWidget {
  const ClassStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = readSelectedClassroomId(context);
    return BlocProvider(
      create: (_) {
        final bloc = sl<ClassStudentsBloc>();
        if (classId != null) bloc.add(ClassStudentsScopeChanged(classId));
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: (context, id) => context.read<ClassStudentsBloc>().add(ClassStudentsScopeChanged(id)),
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
            if (state.classroomId == null) return const ClassScopeFallback();
            return _Content(state: state, searchController: _searchController, scrollController: _scrollController);
          },
        ),
      ),
    );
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
        ClassStudentsFilterBar(state: state),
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
              await awaitBlocIdle(bloc, (s) => s.status.isBusy);
            },
            builder: (context) => ClassStudentsList(state: state, controller: scrollController),
          ),
        ),
      ],
    );
  }
}
