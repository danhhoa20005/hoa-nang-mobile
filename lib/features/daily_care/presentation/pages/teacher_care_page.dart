import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../../students/domain/entities/student.dart';
import '../../daily_care_routes.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/teacher_care_bloc.dart';
import '../widgets/care_content_card.dart';
import '../widgets/care_preview_sheet.dart';
import '../widgets/student_daily_report_sheet.dart';
import '../widgets/student_note_sheet.dart';
import '../widgets/teacher_care_form.dart';

/// Tab Sổ chăm sóc lớp (`/teacher/care`) cho giáo viên.
class TeacherCarePage extends StatelessWidget {
  const TeacherCarePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<TeacherCareBloc>(), child: const TeacherCareView());
  }
}

/// Nội dung màn soạn sổ lớp (tách riêng để kiểm thử độc lập).
class TeacherCareView extends StatefulWidget {
  const TeacherCareView({super.key});

  @override
  State<TeacherCareView> createState() => _TeacherCareViewState();
}

class _TeacherCareViewState extends State<TeacherCareView> {
  final _activities = TextEditingController();
  final _meals = TextEditingController();
  final _sleep = TextEditingController();
  final _health = TextEditingController();
  bool _confirmingClassSwitch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = context.read<ClassSelectorBloc>().state.selectedId;
      if (selected != null) context.read<TeacherCareBloc>().add(TeacherCareClassChanged(selected));
    });
  }

  @override
  void dispose() {
    _activities.dispose();
    _meals.dispose();
    _sleep.dispose();
    _health.dispose();
    super.dispose();
  }

  TextEditingController _controllerOf(CareField field) => switch (field) {
    CareField.activities => _activities,
    CareField.meals => _meals,
    CareField.sleep => _sleep,
    CareField.health => _health,
  };

  void _syncControllers(CareReportDraft? draft) {
    final content = draft?.content ?? const CareContent();
    for (final field in CareField.values) {
      final ctrl = _controllerOf(field);
      final value = content.valueOf(field);
      if (ctrl.text != value) ctrl.text = value;
    }
  }

  Future<void> _handleClassSelected(String? newClassId) async {
    if (newClassId == null || _confirmingClassSwitch) return;
    final careBloc = context.read<TeacherCareBloc>();
    final currentId = careBloc.state.classroomId;
    if (currentId == newClassId) return;
    if (currentId != null && careBloc.state.isDirty) {
      _confirmingClassSwitch = true;
      final ok = await showAppConfirmDialog(
        context,
        title: context.l10n.dailyCareChangeClassTitle,
        message: context.l10n.dailyCareChangeClassMessage,
      );
      _confirmingClassSwitch = false;
      if (!mounted) return;
      if (!ok) {
        // NOTE: giữ giáo viên ở lại lớp đang soạn dở khi bấm hủy.
        context.read<ClassSelectorBloc>().add(ClassSelected(currentId));
        return;
      }
    }
    careBloc.add(TeacherCareClassChanged(newClassId));
  }

  Future<void> _handleDatePicked(DateTime date) async {
    final key = SchoolTime.dateKey(date);
    final careBloc = context.read<TeacherCareBloc>();
    if (key == careBloc.state.dateKey) return;
    if (careBloc.state.isDirty) {
      final ok = await showAppConfirmDialog(
        context,
        title: context.l10n.dailyCareChangeDateTitle,
        message: context.l10n.dailyCareChangeDateMessage,
      );
      if (!ok || !mounted) return;
    }
    careBloc.add(TeacherCareDateChanged(key));
  }

  Future<void> _openHistory() async {
    final pickedDateKey = await context.push<String>(DailyCarePaths.teacherHistory);
    if (pickedDateKey == null || !mounted) return;
    final date = SchoolTime.parseDateKey(pickedDateKey);
    if (date != null) await _handleDatePicked(date);
  }

  Future<void> _editStudentNote(StudentSummary student) async {
    final careBloc = context.read<TeacherCareBloc>();
    final initial = careBloc.state.draft?.notes[student.id] ?? '';
    final updated = await showStudentNoteSheet(context, studentName: student.fullName, initialNote: initial);
    if (updated != null && mounted) careBloc.add(TeacherCareNoteChanged(student.id, updated));
  }

  Future<void> _openPersonalReport(StudentSummary student) async {
    final dateKey = context.read<TeacherCareBloc>().state.dateKey ?? SchoolTime.todayKey();
    final savedMsg = await showStudentDailyReportSheet(
      context,
      studentId: student.id,
      studentName: student.fullName,
      dateKey: dateKey,
    );
    if (savedMsg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(savedMsg)));
    }
  }

  Future<void> _previewAndSubmit(String className, TeacherCareState state) async {
    final draft = state.draft;
    if (draft == null) return;
    final l10n = context.l10n;
    if (!draft.hasContent) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.dailyCareErrorEmpty)));
      return;
    }
    if (draft.exceedsLimit) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.dailyCareErrorTooLong)));
      return;
    }
    final confirmed = await showCarePreviewSheet(context, className: className, draft: draft, students: state.students);
    if (confirmed && mounted) context.read<TeacherCareBloc>().add(const TeacherCareSubmitted());
  }

  Future<void> _refresh() async {
    final bloc = context.read<TeacherCareBloc>();
    bloc.add(const TeacherCareRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _confirmDiscardOnLeave() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (discard && mounted) {
      context.read<TeacherCareBloc>().add(const TeacherCareDraftDiscarded());
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ClassSelectorBloc, ClassSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId,
          listener: (_, state) => _handleClassSelected(state.selectedId),
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              a.classroomId != b.classroomId ||
              a.dateKey != b.dateKey ||
              (a.status == LoadStatus.loading && b.status == LoadStatus.success) ||
              (a.isDirty && !b.isDirty),
          listener: (_, state) => _syncControllers(state.draft),
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, state) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(careFailureMessage(ctx.l10n, state.failure!)),
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
            );
          },
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (ctx, state) {
            if (state.submitStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(
                ctx,
              ).showSnackBar(SnackBar(content: Text(state.submitMessage ?? ctx.l10n.dailyCareSubmitSuccess)));
            } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(careFailureMessage(ctx.l10n, state.submitFailure!)),
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
              );
            }
          },
        ),
      ],
      child: BlocSelector<TeacherCareBloc, TeacherCareState, ({bool dirty, bool submitting})>(
        selector: (s) => (dirty: s.isDirty, submitting: s.submitStatus == SubmitStatus.submitting),
        builder: (context, guard) => PopScope(
          canPop: !guard.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !guard.submitting) _confirmDiscardOnLeave();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.dailyCareTeacherTitle),
              actions: [
                const ClassSwitcher(),
                IconButton(
                  tooltip: l10n.dailyCareHistoryTitle,
                  onPressed: _openHistory,
                  icon: const Icon(Icons.history_rounded),
                ),
              ],
            ),
            body: TeacherCareScaffoldBody(
              controllerOf: _controllerOf,
              onDatePicked: _handleDatePicked,
              onRefresh: _refresh,
              onEditNote: _editStudentNote,
              onOpenPersonalReport: _openPersonalReport,
              onPreviewAndSubmit: _previewAndSubmit,
            ),
          ),
        ),
      ),
    );
  }
}
