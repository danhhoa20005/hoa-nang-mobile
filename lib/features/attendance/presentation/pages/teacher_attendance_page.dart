import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_row.dart';
import '../bloc/teacher_attendance_bloc.dart';
import '../widgets/teacher_attendance_note_sheet.dart';
import '../widgets/teacher_attendance_row_card.dart';

/// `/teacher/attendance` (T03) — điểm danh lớp theo ngày chuẩn bố cục quản lý Hoa Nắng:
/// [HnPageHeading] + [HnStatStrip] (#098) + [LucianSegmentedMeter] (#472) + [LucianUnsavedBar] (#250)
/// + thẻ điểm danh sắc nét + [LucianMorphActionButton] (#438).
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
      child: ClassSelectionListener(onSelected: _onClassChanged, child: const TeacherAttendanceView()),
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
            final msg = o.allSucceeded
                ? l10n.attendanceSaveAllSuccess(o.savedCount)
                : o.hasUnknown
                ? l10n.attendanceSaveUnknown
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
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          headingAndDate,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: _buildOverview(context, state),
          ),
          if (state.isDirty)
            LucianUnsavedBar(
              visible: true,
              label: 'Có ${state.dirtyCount} thay đổi chưa lưu',
              saveLabel: l10n.commonSave,
              saving: state.isSubmitting,
              onSave: () => bloc.add(const TeacherAttendanceSubmitted()),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < state.rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.xs),
                  _buildRowCard(context, bloc, state, state.rows[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(BuildContext context, TeacherAttendanceState state) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final bloc = context.read<TeacherAttendanceBloc>();
    var present = 0, late = 0, absent = 0, permission = 0;
    for (final r in state.rows) {
      switch (r.draftStatus) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.absentPermission:
          permission++;
        case null:
          break;
      }
    }
    final total = state.rows.length;
    final absentAll = absent + permission;
    final recorded = total - state.unmarkedCount;
    LucianMeterSegment seg(String label, int v, Color c, {bool rem = false}) =>
        LucianMeterSegment(label: label, value: v.toDouble(), valueText: '$v', color: c, isRemainder: rem);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Sĩ số', value: '$total'),
            HnStatItem(label: l10n.statusPresent, value: '${present + late}', accentColor: semantic.success),
            HnStatItem(label: l10n.statusAbsent, value: '$absentAll', accentColor: semantic.danger),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LucianSegmentedMeter(
          title: 'Tiến độ điểm danh',
          summaryText: '$recorded/$total bé',
          segments: [
            seg(l10n.statusPresent, present, semantic.success),
            if (late > 0) seg(l10n.statusLate, late, semantic.warning),
            seg(l10n.statusAbsent, absentAll, semantic.danger),
            seg(l10n.statusNotRecorded, state.unmarkedCount, Theme.of(context).colorScheme.outlineVariant, rem: true),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.attendanceMarkAllPresent,
            icon: Icons.done_all_rounded,
            variant: AppButtonVariant.tonal,
            expand: false,
            onPressed: state.unmarkedCount > 0 && !state.isSubmitting
                ? () => bloc.add(const TeacherAttendanceAllPresentMarked())
                : null,
          ),
        ),
      ],
    );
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
            onPressed: state.isDirty ? () => bloc.add(const TeacherAttendanceSubmitted()) : null,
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
