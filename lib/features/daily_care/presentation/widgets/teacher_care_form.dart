import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/teacher_care_bloc.dart';
import 'care_content_card.dart';
import 'teacher_care_students_section.dart';

/// Nội dung biểu mẫu soạn sổ chăm sóc lớp của giáo viên.
class TeacherCareFormBody extends StatelessWidget {
  const TeacherCareFormBody({
    super.key,
    required this.state,
    required this.submitting,
    required this.controllerOf,
    required this.onEditNote,
    required this.onOpenPersonalReport,
  });

  final TeacherCareState state;
  final bool submitting;
  final TextEditingController Function(CareField field) controllerOf;
  final ValueChanged<StudentSummary> onEditNote;
  final ValueChanged<StudentSummary> onOpenPersonalReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        _CareFormStatusBar(state: state, submitting: submitting),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.dailyCareCommonSection, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final field in CareField.values) ...[
          Builder(
            builder: (ctx) {
              final (icon, label) = careFieldMeta(l10n, field);
              return AppTextField(
                label: label,
                hint: l10n.dailyCareFieldHint,
                controller: controllerOf(field),
                prefixIcon: icon,
                maxLines: 3,
                maxLength: kCareFieldMaxLength,
                enabled: !submitting,
                onChanged: (value) => ctx.read<TeacherCareBloc>().add(TeacherCareFieldChanged(field, value)),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.xs),
        TeacherCareStudentsSection(
          students: state.students,
          notes: state.draft?.notes ?? const {},
          studentsFailure: state.studentsFailure,
          onRetryStudents: () => context.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
          onEditNote: onEditNote,
          onOpenPersonalReport: onOpenPersonalReport,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _CareFormStatusBar extends StatelessWidget {
  const _CareFormStatusBar({required this.state, required this.submitting});

  final TeacherCareState state;
  final bool submitting;

  Future<void> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.dailyCareDiscardTitle,
      message: l10n.dailyCareDiscardBody,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<TeacherCareBloc>().add(const TeacherCareDraftDiscarded());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final existing = state.existingReport;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (state.isDirty) ...[
          AppStatusChip(label: l10n.dailyCareUnsaved, tone: StatusTone.warning, icon: Icons.edit_outlined, dense: true),
          TextButton(
            onPressed: submitting ? null : () => _confirmDiscard(context),
            child: Text(l10n.dailyCareDiscardChanges),
          ),
        ] else if (existing != null)
          AppStatusChip(
            label: l10n.dailyCareSentInfo(Formatters.time(existing.sentAt), existing.recordedByName),
            tone: StatusTone.success,
            icon: Icons.check_circle_outline,
            dense: true,
          )
        else
          AppStatusChip(label: l10n.dailyCareNotSentYet, tone: StatusTone.neutral, icon: Icons.schedule, dense: true),
        if (state.lastUpdated != null) LastUpdatedLabel(time: state.lastUpdated),
      ],
    );
  }
}

/// Phần thân màn soạn sổ chăm sóc: kiểm tra trạng thái chọn lớp + bộ chọn ngày + biểu mẫu.
class TeacherCareScaffoldBody extends StatelessWidget {
  const TeacherCareScaffoldBody({
    super.key,
    required this.controllerOf,
    required this.onDatePicked,
    required this.onRefresh,
    required this.onEditNote,
    required this.onOpenPersonalReport,
    required this.onPreviewAndSubmit,
  });

  final TextEditingController Function(CareField field) controllerOf;
  final ValueChanged<DateTime> onDatePicked;
  final Future<void> Function() onRefresh;
  final ValueChanged<StudentSummary> onEditNote;
  final ValueChanged<StudentSummary> onOpenPersonalReport;
  final void Function(String className, TeacherCareState state) onPreviewAndSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, classState) {
        final classroom = classState.selected;
        if (classState.status == LoadStatus.loading && classroom == null) {
          return const Padding(padding: AppSpacing.page, child: AppSkeleton());
        }
        if (classState.status == LoadStatus.failure && classroom == null && classState.failure != null) {
          return AppErrorState(
            failure: classState.failure!,
            onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed()),
          );
        }
        if (classroom == null) {
          return AppEmptyState(title: l10n.dailyCareNoClassAssigned, icon: Icons.groups_outlined);
        }
        return BlocBuilder<TeacherCareBloc, TeacherCareState>(
          builder: (context, state) {
            final now = SchoolTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final activeDate = SchoolTime.parseDateKey(state.dateKey) ?? today;
            final submitting = state.submitStatus == SubmitStatus.submitting;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: AppDateSelector(
                    date: activeDate,
                    first: DateTime(today.year - 1),
                    last: today,
                    onChanged: onDatePicked,
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    onRetry: () => context.read<TeacherCareBloc>().add(const TeacherCareRefreshed()),
                    onRefresh: onRefresh,
                    builder: (_) => TeacherCareFormBody(
                      state: state,
                      submitting: submitting,
                      controllerOf: controllerOf,
                      onEditNote: onEditNote,
                      onOpenPersonalReport: onOpenPersonalReport,
                    ),
                  ),
                ),
                if (state.status.hasContent)
                  TeacherCareSubmitBar(
                    submitting: submitting,
                    onPreview: () => onPreviewAndSubmit(classroom.name, state),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Thanh nút xem lại & gửi sổ chăm sóc ở đáy màn hình giáo viên.
class TeacherCareSubmitBar extends StatelessWidget {
  const TeacherCareSubmitBar({super.key, required this.submitting, required this.onPreview});

  final bool submitting;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: context.semantic.border)),
        ),
        child: AppButton(
          label: context.l10n.dailyCarePreview,
          icon: Icons.visibility_outlined,
          loading: submitting,
          onPressed: onPreview,
        ),
      ),
    );
  }
}
