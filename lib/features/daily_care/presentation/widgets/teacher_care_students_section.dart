import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../students/domain/entities/student.dart';

/// Danh sách học sinh của lớp trong màn soạn sổ chăm sóc: mỗi trẻ có nút nhập
/// lưu ý riêng (gắn đúng `studentId`) và nút mở nhật ký riêng của bé.
class TeacherCareStudentsSection extends StatelessWidget {
  const TeacherCareStudentsSection({
    super.key,
    required this.students,
    required this.notes,
    required this.studentsFailure,
    required this.onRetryStudents,
    required this.onEditNote,
    required this.onOpenPersonalReport,
  });

  final List<StudentSummary> students;
  final Map<String, String> notes;
  final Failure? studentsFailure;
  final VoidCallback onRetryStudents;
  final ValueChanged<StudentSummary> onEditNote;
  final ValueChanged<StudentSummary> onOpenPersonalReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final activeCount = notes.values.where((v) => v.trim().isNotEmpty).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.dailyCareStudentNotesTitle, style: theme.textTheme.titleMedium)),
            AppStatusChip(
              label: l10n.dailyCareNotesCount(activeCount),
              tone: activeCount > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.dailyCareStudentNotesHelp,
          style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.warning),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (studentsFailure != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dailyCareStudentsError, style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                AppErrorState(failure: studentsFailure!, compact: true, onRetry: onRetryStudents),
              ],
            ),
          )
        else if (students.isEmpty)
          AppCard(
            child: Text(
              l10n.dailyCareNoStudents,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final student in students)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _StudentCareTile(
                student: student,
                note: notes[student.id] ?? '',
                onEditNote: () => onEditNote(student),
                onOpenPersonalReport: () => onOpenPersonalReport(student),
              ),
            ),
      ],
    );
  }
}

class _StudentCareTile extends StatelessWidget {
  const _StudentCareTile({
    required this.student,
    required this.note,
    required this.onEditNote,
    required this.onOpenPersonalReport,
  });

  final StudentSummary student;
  final String note;
  final VoidCallback onEditNote;
  final VoidCallback onOpenPersonalReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasNote = note.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentCard(
          name: student.fullName,
          subtitle: student.studentCode.isEmpty ? null : student.studentCode,
          badges: [
            if (hasNote)
              AppStatusChip(
                label: l10n.dailyCarePrivateNote,
                tone: StatusTone.warning,
                icon: Icons.sticky_note_2_outlined,
                dense: true,
              ),
          ],
          trailing: Wrap(
            spacing: AppSpacing.xxs,
            children: [
              IconButton(
                tooltip: hasNote ? l10n.dailyCareEditNote : l10n.dailyCareAddNote,
                onPressed: onEditNote,
                icon: Icon(
                  hasNote ? Icons.edit_note_rounded : Icons.note_add_outlined,
                  color: hasNote ? context.semantic.warning : theme.colorScheme.primary,
                ),
              ),
              IconButton(
                tooltip: l10n.dailyCarePersonalLog,
                onPressed: onOpenPersonalReport,
                icon: Icon(Icons.menu_book_outlined, color: theme.colorScheme.primary),
              ),
            ],
          ),
          onTap: onEditNote,
        ),
        if (hasNote)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xxs, AppSpacing.sm, AppSpacing.xs),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(color: context.semantic.warningContainer, borderRadius: AppRadius.input),
              child: Text(note.trim(), maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            ),
          ),
      ],
    );
  }
}
