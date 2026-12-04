import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_row.dart';
import '../bloc/teacher_attendance_bloc.dart';
import '../widgets/attendance_review_sheet.dart';
import '../widgets/teacher_attendance_note_sheet.dart';
import '../widgets/teacher_attendance_overview.dart';
import '../widgets/teacher_attendance_row_card.dart';

/// `/teacher/attendance` (T03) — điểm danh lớp theo ngày chuẩn bố cục quản lý Hoa Nắng:
/// [TeacherAttendanceOverview] + [AppUnknownWriteState] + [LucianUnsavedBar] (#250)
/// + thẻ điểm danh sắc nét + [AttendanceReviewSheet] + [LucianMorphActionButton] (#438).
class TeacherAttendancePage extends StatelessWidget {
  const TeacherAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final classId = readSelectedClassroomId(context);
    final todayKey = SchoolTime.todayKey();
    return BlocProvider(
      create: (_) {
        final bloc = sl<TeacherAttendanceBloc>();
        if (classId != null) bloc.add(TeacherAttendanceScopeChanged(classroomId: classId, dateKey: todayKey));
        return bloc;
      },
      child: ClassSelectionListener(
        onSelected: _onClassChanged,
        onCleared: (context) => context.read<TeacherAttendanceBloc>().add(const TeacherAttendanceScopeCleared()),
        child: const TeacherAttendanceView(),
      ),
    );
  }

  Future<void> _onClassChanged(BuildContext context, String nextClassId) async {
    final teacherBloc = context.read<TeacherAttendanceBloc>();
    final currentClassId = teacherBloc.state.classroomId;
    if (nextClassId == currentClassId) return;
    if (teacherBloc.state.isSubmitting) {
      if (currentClassId != null) selectClassroom(context, currentClassId);
      return;
    }
    if (teacherBloc.state.isDirty) {
      final discard = await _confirmDiscard(context);
      if (!context.mounted) return;
      if (!discard) {
        if (currentClassId != null) selectClassroom(context, currentClassId);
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
          listener: (context, state) {
            final o = state.outcome!;
            // SECURITY: Khi có unknown-write, biểu ngữ AppUnknownWriteState cố định ở đầu danh sách
            // thay vì chỉ hiện SnackBar thoáng qua.
            if (o.hasUnknown) return;
            final msg = o.allSucceeded
                ? l10n.attendanceSaveAllSuccess(o.savedCount)
                : l10n.attendanceSavePartial(o.savedCount, o.failedCount);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          },
        ),
        BlocListener<TeacherAttendanceBloc, TeacherAttendanceState>(
          listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
        ),
      ],
      child: BlocBuilder<TeacherAttendanceBloc, TeacherAttendanceState>(
        builder: (context, state) => PopScope(
          canPop: !state.isDirty && !state.isSubmitting,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || state.isSubmitting) return;
            if (await _confirmDiscard(context) && context.mounted) Navigator.of(context).pop();
          },
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.attendanceTeacherTitle), actions: const [ClassSwitcher()]),
            body: _buildBody(context, state),
            bottomNavigationBar: state.status.hasContent ? _buildSaveBar(context, state) : null,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TeacherAttendanceState state) {
    final l10n = context.l10n;
    if (state.classroomId == null) return const ClassScopeFallback();
    final bloc = context.read<TeacherAttendanceBloc>();
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? today;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    final headingAndDate = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, 0),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        AppDateSelector(date: selectedDate, last: today, onChanged: (d) => _onDateChanged(context, state, d)),
      ],
    );

    if (!state.status.hasContent) {
      return Column(
        children: [
          headingAndDate,
          Expanded(
            child: AsyncContent(
              status: state.status,
              failure: state.failure,
              lastUpdated: state.lastUpdated,
              emptyTitle: l10n.attendanceEmptyClass,
              emptyIcon: Icons.groups_outlined,
              onRetry: () => bloc.add(const TeacherAttendanceRefreshed()),
              onRefresh: () => _onRefresh(context, state),
              builder: (_) => const SizedBox.shrink(),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _onRefresh(context, state),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headingAndDate,
                if (state.lastOutcome?.hasUnknown ?? false)
                  AppUnknownWriteState(
                    title: l10n.attendanceUnknownSaveTitle,
                    message: l10n.attendanceSaveUnknown,
                    reconcileLabel: l10n.attendanceReloadStatus,
                    onReconcile: () => bloc.add(const TeacherAttendanceRefreshed()),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: TeacherAttendanceOverview(
                    state: state,
                    onMarkAllPresent: () => _onMarkAllPresent(context, bloc, state),
                  ),
                ),
                if (state.isDirty)
                  LucianUnsavedBar(
                    visible: true,
                    label: l10n.attendanceUnsavedCount(state.dirtyCount),
                    saveLabel: l10n.commonSave,
                    saving: state.isSubmitting,
                    onSave: () => _confirmAndSubmit(context, bloc, state),
                  ),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.lg),
            sliver: SliverList.builder(
              itemCount: state.rows.length,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(top: index > 0 ? AppSpacing.xs : 0),
                child: RepaintBoundary(child: _buildRowCard(context, bloc, state, state.rows[index])),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onMarkAllPresent(BuildContext context, TeacherAttendanceBloc bloc, TeacherAttendanceState state) {
    final snapshot = <String, AttendanceStatus?>{
      for (final row in state.rows)
        if (row.draftStatus == null) row.studentId: row.draftStatus,
    };
    if (snapshot.isEmpty) return;
    final l10n = context.l10n;
    bloc.add(const TeacherAttendanceAllPresentMarked());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.attendanceBulkMarkedPresent(snapshot.length)),
          action: SnackBarAction(
            label: l10n.commonUndo,
            onPressed: () => bloc.add(TeacherAttendanceBulkMarkUndone(snapshot)),
          ),
        ),
      );
  }

  Future<void> _confirmAndSubmit(BuildContext context, TeacherAttendanceBloc bloc, TeacherAttendanceState state) async {
    if (!state.isDirty || state.isSubmitting) return;
    final confirmed = await showAttendanceReviewSheet(
      context,
      rows: state.rows,
      dirtyCount: state.dirtyCount,
      dateDisplay: state.dateKey != null ? Formatters.dateKeyDisplay(state.dateKey) : null,
    );
    if (confirmed && context.mounted) {
      bloc.add(const TeacherAttendanceSubmitted());
    }
  }

  Widget _buildRowCard(
    BuildContext context,
    TeacherAttendanceBloc bloc,
    TeacherAttendanceState state,
    AttendanceRow row,
  ) {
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
        if (note != null && context.mounted) bloc.add(TeacherAttendanceNoteChanged(row.studentId, note));
      },
    );
  }

  Widget _buildSaveBar(BuildContext context, TeacherAttendanceState state) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherAttendanceBloc>();
    final label = state.isDirty ? l10n.attendanceSaveCount(state.dirtyCount) : l10n.attendanceNoChanges;
    final phase = state.isSubmitting
        ? LucianActionButtonPhase.busy
        : (!state.isDirty && state.submitStatus == SubmitStatus.success && (state.outcome?.allSucceeded ?? false))
        ? LucianActionButtonPhase.done
        : LucianActionButtonPhase.idle;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
        child: SizedBox(
          height: 48,
          child: LucianMorphActionButton(
            label: label,
            icon: Icons.save_outlined,
            phase: phase,
            onPressed: state.isDirty ? () => _confirmAndSubmit(context, bloc, state) : null,
          ),
        ),
      ),
    );
  }

  Future<void> _onDateChanged(BuildContext context, TeacherAttendanceState state, DateTime nextDate) async {
    if (state.isSubmitting) return;
    final nextKey = SchoolTime.dateKey(nextDate);
    if (nextKey == state.dateKey) return;
    if (state.isDirty && (!(await _confirmDiscard(context)) || !context.mounted)) return;
    context.read<TeacherAttendanceBloc>().add(
      TeacherAttendanceScopeChanged(classroomId: state.classroomId!, dateKey: nextKey),
    );
  }

  Future<void> _onRefresh(BuildContext context, TeacherAttendanceState state) async {
    if (state.isSubmitting) return;
    if (state.isDirty && (!(await _confirmDiscard(context)) || !context.mounted)) return;
    final bloc = context.read<TeacherAttendanceBloc>()..add(const TeacherAttendanceRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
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
