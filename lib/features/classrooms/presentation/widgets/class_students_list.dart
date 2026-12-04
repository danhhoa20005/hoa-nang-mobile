import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../bloc/class_students_bloc.dart';

/// Thanh lọc trạng thái điểm danh hôm nay cho màn hình lớp học.
class ClassStudentsFilterBar extends StatelessWidget {
  const ClassStudentsFilterBar({super.key, required this.state});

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

/// Danh sách học sinh của lớp kèm nút tải trang tiếp theo.
class ClassStudentsList extends StatelessWidget {
  const ClassStudentsList({super.key, required this.state, required this.controller});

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
          photoUrl: student.avatarUrl,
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
