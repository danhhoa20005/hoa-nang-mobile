import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';
import '../widgets/teacher_attendance_note_sheet.dart';
import '../widgets/teacher_attendance_row_card.dart';
import '../widgets/teacher_attendance_toolbar.dart';

/// `/teacher/attendance` — điểm danh lớp theo ngày cho giáo viên.
class TeacherAttendancePage extends StatelessWidget {
  const TeacherAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = context.read<ClassSelectorBloc>().state.selectedId;
    final todayKey = SchoolTime.todayKey();
    return BlocProvider(
      create: (_) {
        final bloc = sl<TeacherAttendanceBloc>();
        if (classId != null) {
          bloc.add(TeacherAttendanceScopeChanged(classroomId: classId, dateKey: todayKey));
        }
        return bloc;
      },
      child: BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId != null,
        listener: (context, classState) => _onClassChanged(context, classState.selectedId!),
        child: const TeacherAttendanceView(),
      ),
    );
  }

  Future<void> _onClassChanged(BuildContext context, String nextClassId) async {
    final teacherBloc = context.read<TeacherAttendanceBloc>();
    final currentClassId = teacherBloc.state.classroomId;
    // NOTE: bỏ qua khi ClassSelectorBloc vừa được hoàn tác về đúng lớp hiện hành.
    if (nextClassId == currentClassId) return;
    if (teacherBloc.state.isSubmitting) {
      if (currentClassId != null) context.read<ClassSelectorBloc>().add(ClassSelected(currentClassId));
      return;
    }
    if (teacherBloc.state.isDirty) {
      final discard = await _confirmDiscard(context);
      if (!context.mounted) return;
      if (!discard) {
        if (currentClassId != null) context.read<ClassSelectorBloc>().add(ClassSelected(currentClassId));
        return;
      }
    }
    final dateKey = teacherBloc.state.dateKey ?? SchoolTime.todayKey();
    teacherBloc.add(TeacherAttendanceScopeChanged(classroomId: nextClassId, dateKey: dateKey));
  }
}

class TeacherAttendanceView extends StatelessWidget {
  const TeacherAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) => a.submitSeq != b.submitSeq && b.outcome != null,
          listener: (context, state) => _showOutcome(context, state.outcome!),
        ),
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
        ),
      ],
      child: BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
        builder: (context, state) {
          return PopScope(
            canPop: !state.isDirty && !state.isSubmitting,
            onPopInvokedWithResult: (didPop, _) => _onPopInvoked(context, didPop, state),
            child: Scaffold(
              appBar: AppBar(title: Text(l10n.attendanceTeacherTitle)),
              body: _Body(state: state),
              bottomNavigationBar: state.status.hasContent ? _SaveBar(state: state) : null,
            ),
          );
        },
      ),
    );
  }

  void _showOutcome(BuildContext context, AttendanceSaveOutcome outcome) {
    final l10n = context.l10n;
    final message = outcome.allSucceeded
        ? l10n.attendanceSaveAllSuccess(outcome.savedCount)
        : outcome.hasUnknown
        ? l10n.attendanceSaveUnknown
        : l10n.attendanceSavePartial(outcome.savedCount, outcome.failedCount);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onPopInvoked(BuildContext context, bool didPop, TeacherAttendanceState state) async {
    if (didPop || state.isSubmitting) return;
    final discard = await _confirmDiscard(context);
    if (discard && context.mounted) Navigator.of(context).pop();
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final TeacherAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.classroomId == null) return const _NoClassFallback();
    final bloc = context.read<TeacherAttendanceBloc>();
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? today;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
          child: Row(
            children: [
              const Expanded(child: ClassSwitcher()),
              LastUpdatedLabel(time: state.lastUpdated),
            ],
          ),
        ),
        AppDateSelector(
          date: selectedDate,
          last: today,
          onChanged: (nextDate) => _onDateChanged(context, state, nextDate),
        ),
        if (state.status.hasContent) TeacherAttendanceToolbar(state: state),
        Expanded(
          child: AsyncContent(
            status: state.status,
            failure: state.failure,
            lastUpdated: state.lastUpdated,
            emptyTitle: l10n.attendanceEmptyClass,
            emptyIcon: Icons.groups_outlined,
            onRetry: () => bloc.add(const TeacherAttendanceRefreshed()),
            onRefresh: () => _onRefresh(context, state),
            builder: (context) => _RowsList(state: state),
          ),
        ),
      ],
    );
  }

  Future<void> _onDateChanged(BuildContext context, TeacherAttendanceState state, DateTime nextDate) async {
    if (state.isSubmitting) return;
    final nextKey = SchoolTime.dateKey(nextDate);
    if (nextKey == state.dateKey) return;
    if (state.isDirty) {
      final discard = await _confirmDiscard(context);
      if (!discard || !context.mounted) return;
    }
    context.read<TeacherAttendanceBloc>().add(
      TeacherAttendanceScopeChanged(classroomId: state.classroomId!, dateKey: nextKey),
    );
  }

  Future<void> _onRefresh(BuildContext context, TeacherAttendanceState state) async {
    if (state.isSubmitting) return;
    if (state.isDirty) {
      final discard = await _confirmDiscard(context);
      if (!discard || !context.mounted) return;
    }
    final bloc = context.read<TeacherAttendanceBloc>()..add(const TeacherAttendanceRefreshed());
    await bloc.stream.firstWhere((s) => !s.status.isBusy);
  }
}

class _NoClassFallback extends StatelessWidget {
  const _NoClassFallback();

  @override
  Widget build(BuildContext context) {
    final classBloc = _maybeClassSelector(context);
    if (classBloc == null) {
      return AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined);
    }
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, classState) {
        if (classState.status.isBusy) {
          return const SingleChildScrollView(padding: AppSpacing.page, child: AppSkeleton());
        }
        if (classState.status == LoadStatus.failure && classState.failure != null) {
          return AppErrorState(
            failure: classState.failure!,
            onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed()),
          );
        }
        return AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined);
      },
    );
  }

  ClassSelectorBloc? _maybeClassSelector(BuildContext context) {
    try {
      return context.read<ClassSelectorBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class _RowsList extends StatelessWidget {
  const _RowsList({required this.state});

  final TeacherAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TeacherAttendanceBloc>();
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      itemCount: state.rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final row = state.rows[index];
        return TeacherAttendanceRowCard(
          row: row,
          enabled: !state.isSubmitting,
          rowResult: state.rowResults[row.studentId],
          onStatusSelected: (status) => bloc.add(TeacherAttendanceStatusChanged(row.studentId, status)),
          onEditNote: () async {
            final note = await showAttendanceNoteSheet(
              context,
              studentName: row.student.fullName,
              initialNote: row.draftNote,
            );
            if (note != null && context.mounted) {
              bloc.add(TeacherAttendanceNoteChanged(row.studentId, note));
            }
          },
        );
      },
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.state});

  final TeacherAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherAttendanceBloc>();
    final label = state.isDirty ? l10n.attendanceSaveCount(state.dirtyCount) : l10n.attendanceNoChanges;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
        child: AppButton(
          label: label,
          icon: Icons.save_outlined,
          loading: state.isSubmitting,
          onPressed: state.isDirty ? () => bloc.add(const TeacherAttendanceSubmitted()) : null,
        ),
      ),
    );
  }
}

Future<bool> _confirmDiscard(BuildContext context) {
  final l10n = context.l10n;
  return showAppConfirmDialog(
    context,
    title: l10n.commonDiscardTitle,
    message: l10n.attendanceDiscardMessage,
    confirmLabel: l10n.commonDiscard,
    destructive: true,
  );
}
