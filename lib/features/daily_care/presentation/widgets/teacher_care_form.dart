import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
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
        _CareFormStatusBar(state: state),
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
  const _CareFormStatusBar({required this.state});

  final TeacherCareState state;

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
            onPressed: () => context.read<TeacherCareBloc>().add(const TeacherCareDraftDiscarded()),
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
