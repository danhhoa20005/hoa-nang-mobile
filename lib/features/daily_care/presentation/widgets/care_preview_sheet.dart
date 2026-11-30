import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/care_entities.dart';
import 'care_content_card.dart';

/// Mở bottom sheet xem lại sổ lớp trước khi xác nhận gửi tới phụ huynh.
///
/// Trả `true` chỉ khi giáo viên đã xem lại VÀ xác nhận hộp thoại gửi.
Future<bool> showCarePreviewSheet(
  BuildContext context, {
  required String className,
  required CareReportDraft draft,
  required List<StudentSummary> students,
}) async {
  final result = await showAppBottomSheet<bool>(
    context,
    builder: (ctx) => _CarePreviewSheet(className: className, draft: draft, students: students),
  );
  return result ?? false;
}

class _CarePreviewSheet extends StatelessWidget {
  const _CarePreviewSheet({required this.className, required this.draft, required this.students});

  final String className;
  final CareReportDraft draft;
  final List<StudentSummary> students;

  String _nameFor(String studentId) {
    for (final s in students) {
      if (s.id == studentId) return s.fullName;
    }
    return studentId;
  }

  Future<void> _confirmAndSend(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.dailyCareConfirmTitle,
      message: l10n.dailyCareConfirmMessage(className),
      confirmLabel: l10n.dailyCareSubmit,
    );
    if (ok && context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(draft.dateKey);
    final notes = draft.nonEmptyNotes;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, controller) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.dailyCarePreviewTitle, style: theme.textTheme.titleMedium),
                        Text(
                          '$className · ${Formatters.date(date)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: controller,
                padding: AppSpacing.page,
                children: [
                  CareContentCard(
                    title: l10n.dailyCareClassReport,
                    subtitle: className,
                    content: draft.content.trimmed,
                    tone: StatusTone.primary,
                    headerIcon: Icons.groups_outlined,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('${l10n.dailyCareStudentNotesTitle} (${notes.length})', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.dailyCareStudentNotesHelp,
                    style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.warning),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (notes.isEmpty)
                    Text(
                      l10n.dailyCareNotesCount(0),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    )
                  else
                    for (final item in notes)
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.semantic.warningContainer,
                          borderRadius: AppRadius.input,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_nameFor(item.studentId), style: theme.textTheme.labelLarge),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(item.note, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: AppButton(
                label: l10n.dailyCareSubmit,
                icon: Icons.send_rounded,
                onPressed: () => _confirmAndSend(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
