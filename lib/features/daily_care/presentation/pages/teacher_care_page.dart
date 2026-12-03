import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../classrooms/domain/entities/classroom.dart';
import '../../../students/domain/entities/student.dart';
import '../../daily_care_routes.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/teacher_care_bloc.dart';
import '../widgets/care_content_card.dart';
import '../widgets/care_preview_sheet.dart';
import '../widgets/student_daily_report_sheet.dart';
import '../widgets/student_note_sheet.dart';
import '../widgets/teacher_care_students_section.dart';

/// Tab Sổ chăm sóc lớp (`/teacher/care`, T04):
/// [LucianSegmentedMeter] (#472) + [LucianInlineAlert] (#072) + [LucianMorphActionButton] (#438).
class TeacherCarePage extends StatelessWidget {
  const TeacherCarePage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => sl<TeacherCareBloc>(), child: const TeacherCareView());
}

/// Nội dung màn soạn sổ lớp (tách riêng để kiểm thử độc lập).
class TeacherCareView extends StatefulWidget {
  const TeacherCareView({super.key});

  @override
  State<TeacherCareView> createState() => _TeacherCareViewState();
}

class _TeacherCareViewState extends State<TeacherCareView> {
  final _ctrls = {for (final f in CareField.values) f: TextEditingController()};
  bool _confirmingClassSwitch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = mounted ? readSelectedClassroomId(context) : null;
      if (id != null) context.read<TeacherCareBloc>().add(TeacherCareClassChanged(id));
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _sync(CareReportDraft? draft) {
    final content = draft?.content ?? const CareContent();
    for (final f in CareField.values) {
      final v = content.valueOf(f);
      if (_ctrls[f]!.text != v) _ctrls[f]!.text = v;
    }
  }

  Future<bool> _confirm(String title, String msg, {String? ok, bool danger = false}) =>
      showAppConfirmDialog(context, title: title, message: msg, confirmLabel: ok, destructive: danger);

  void _snack(BuildContext ctx, String msg, {bool error = false}) => ScaffoldMessenger.of(
    ctx,
  ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: error ? Theme.of(ctx).colorScheme.error : null));

  Future<void> _onClassSelected(Classroom room) async {
    if (_confirmingClassSwitch) return;
    final bloc = context.read<TeacherCareBloc>();
    final cur = bloc.state.classroomId;
    if (cur == room.id) return;
    if (cur != null && bloc.state.isDirty) {
      _confirmingClassSwitch = true;
      final ok = await _confirm(context.l10n.dailyCareChangeClassTitle, context.l10n.dailyCareChangeClassMessage);
      _confirmingClassSwitch = false;
      if (!mounted) return;
      if (!ok) return selectClassroom(context, cur);
    }
    bloc.add(TeacherCareClassChanged(room.id));
  }

  Future<void> _onDatePicked(DateTime date) async {
    final key = SchoolTime.dateKey(date);
    final bloc = context.read<TeacherCareBloc>();
    if (key == bloc.state.dateKey) return;
    if (bloc.state.isDirty) {
      final ok = await _confirm(context.l10n.dailyCareChangeDateTitle, context.l10n.dailyCareChangeDateMessage);
      if (!ok || !mounted) return;
    }
    bloc.add(TeacherCareDateChanged(key));
  }

  Future<void> _openHistory() async {
    final picked = await context.push<String>(DailyCarePaths.teacherHistory);
    final date = picked == null ? null : SchoolTime.parseDateKey(picked);
    if (date != null && mounted) await _onDatePicked(date);
  }

  Future<void> _editNote(StudentSummary s) async {
    final bloc = context.read<TeacherCareBloc>();
    final note = bloc.state.draft?.notes[s.id] ?? '';
    final text = await showStudentNoteSheet(context, studentName: s.fullName, initialNote: note);
    if (text != null && mounted) bloc.add(TeacherCareNoteChanged(s.id, text));
  }

  Future<void> _openPersonal(StudentSummary s) async {
    final key = context.read<TeacherCareBloc>().state.dateKey ?? SchoolTime.todayKey();
    final msg = await showStudentDailyReportSheet(context, studentId: s.id, studentName: s.fullName, dateKey: key);
    if (msg != null && mounted) _snack(context, msg);
  }

  Future<void> _previewAndSubmit(String className, TeacherCareState state) async {
    final draft = state.draft;
    if (draft == null) return;
    final l10n = context.l10n;
    if (!draft.hasContent) return _snack(context, l10n.dailyCareErrorEmpty);
    if (draft.exceedsLimit) return _snack(context, l10n.dailyCareErrorTooLong);
    if (await showCarePreviewSheet(context, className: className, draft: draft, students: state.students) && mounted) {
      context.read<TeacherCareBloc>().add(const TeacherCareSubmitted());
    }
  }

  Future<void> _confirmDiscard({required bool popAfter}) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      popAfter ? l10n.commonDiscardTitle : l10n.dailyCareDiscardTitle,
      popAfter ? l10n.commonDiscardMessage : l10n.dailyCareDiscardBody,
      ok: l10n.commonDiscard,
      danger: true,
    );
    if (!ok || !mounted) return;
    context.read<TeacherCareBloc>().add(const TeacherCareDraftDiscarded());
    if (popAfter && Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              a.classroomId != b.classroomId ||
              a.dateKey != b.dateKey ||
              (a.status == LoadStatus.loading && b.status == LoadStatus.success) ||
              (a.isDirty && !b.isDirty),
          listener: (_, s) => _sync(s.draft),
        ),
        BlocListener<TeacherCareBloc, TeacherCareState>(
          listenWhen: (a, b) =>
              (a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null) ||
              a.submitStatus != b.submitStatus,
          listener: (ctx, s) {
            if (s.failure != null && s.status == LoadStatus.success) {
              _snack(ctx, careFailureMessage(ctx.l10n, s.failure!), error: true);
            } else if (s.submitStatus == SubmitStatus.success) {
              _snack(ctx, s.submitMessage ?? ctx.l10n.dailyCareSubmitSuccess);
            } else if (s.submitStatus == SubmitStatus.failure && s.submitFailure != null) {
              _snack(ctx, careFailureMessage(ctx.l10n, s.submitFailure!), error: true);
            }
          },
        ),
      ],
      child: BlocSelector<TeacherCareBloc, TeacherCareState, ({bool dirty, bool submitting})>(
        selector: (s) => (dirty: s.isDirty, submitting: s.submitStatus == SubmitStatus.submitting),
        builder: (context, guard) => PopScope(
          canPop: !guard.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !guard.submitting) _confirmDiscard(popAfter: true);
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
            body: ClassScope(
              onChanged: _onClassSelected,
              builder: (context, room) => BlocBuilder<TeacherCareBloc, TeacherCareState>(
                builder: (context, state) => _buildCareContent(context, room, state),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareContent(BuildContext context, Classroom room, TeacherCareState state) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherCareBloc>();
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final busy = state.submitStatus == SubmitStatus.submitting;
    final phase = busy
        ? LucianActionButtonPhase.busy
        : (!state.isDirty && state.submitStatus == SubmitStatus.success)
        ? LucianActionButtonPhase.done
        : LucianActionButtonPhase.idle;
    return Column(
      children: [
        Expanded(
          child: AsyncContent(
            status: state.status,
            failure: state.failure,
            onRetry: () => bloc.add(const TeacherCareRefreshed()),
            onRefresh: () async {
              bloc.add(const TeacherCareRefreshed());
              await awaitBlocIdle(bloc, (s) => s.status.isBusy);
            },
            builder: (_) => _buildScroll(context, state, today, busy),
          ),
        ),
        if (state.status.hasContent)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: SizedBox(
                height: 48,
                child: LucianMorphActionButton(
                  label: l10n.dailyCarePreview,
                  icon: Icons.visibility_outlined,
                  phase: phase,
                  onPressed: () => _previewAndSubmit(room.name, state),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildScroll(BuildContext ctx, TeacherCareState state, DateTime today, bool submitting) {
    final l10n = ctx.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(ctx).width);
    final content = state.draft?.content ?? const CareContent();
    final filled = CareField.values.where((f) => content.valueOf(f).trim().isNotEmpty).length;
    final rem = CareField.values.length - filled;
    final existing = state.existingReport;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.lg),
      children: [
        if (state.lastUpdated != null) LastUpdatedLabel(time: state.lastUpdated),
        AppDateSelector(
          date: SchoolTime.parseDateKey(state.dateKey) ?? today,
          first: DateTime(today.year - 1),
          last: today,
          onChanged: _onDatePicked,
        ),
        const SizedBox(height: AppSpacing.xs),
        LucianSegmentedMeter(
          title: 'Tiến độ hôm nay',
          summaryText: '$filled/4 mục · ${state.draft?.nonEmptyNotes.length ?? 0} lưu ý',
          segments: [
            LucianMeterSegment(
              label: 'Đã ghi',
              value: filled.toDouble(),
              valueText: '$filled',
              color: ctx.semantic.success,
            ),
            LucianMeterSegment(
              label: 'Chưa ghi',
              value: rem.toDouble(),
              valueText: '$rem',
              color: Theme.of(ctx).colorScheme.outlineVariant,
              isRemainder: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LucianInlineAlert(
          tone: state.isDirty
              ? LucianAlertTone.warning
              : (existing != null ? LucianAlertTone.success : LucianAlertTone.info),
          icon: state.isDirty ? Icons.edit_outlined : Icons.medical_information_outlined,
          title: state.isDirty
              ? l10n.dailyCareUnsaved
              : existing != null
              ? l10n.dailyCareSentInfo(Formatters.time(existing.sentAt), existing.recordedByName)
              : l10n.dailyCareNotSentYet,
          message: 'Lưu ý dị ứng thực phẩm và tình trạng sức khỏe từng bé trước khi gửi sổ.',
          action: state.isDirty
              ? TextButton(
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: submitting ? null : () => _confirmDiscard(popAfter: false),
                  child: Text(l10n.dailyCareDiscardChanges),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.dailyCareCommonSection, style: Theme.of(ctx).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final f in CareField.values) ...[
          AppTextField(
            label: careFieldMeta(l10n, f).$2,
            hint: l10n.dailyCareFieldHint,
            controller: _ctrls[f],
            prefixIcon: careFieldMeta(l10n, f).$1,
            maxLines: 3,
            maxLength: kCareFieldMaxLength,
            enabled: !submitting,
            onChanged: (v) => ctx.read<TeacherCareBloc>().add(TeacherCareFieldChanged(f, v)),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.xs),
        TeacherCareStudentsSection(
          students: state.students,
          notes: state.draft?.notes ?? const {},
          studentsFailure: state.studentsFailure,
          onRetryStudents: () => ctx.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
          onEditNote: _editNote,
          onOpenPersonalReport: _openPersonal,
        ),
      ],
    );
  }
}
