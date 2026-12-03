import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/student_daily_report_bloc.dart';
import 'care_content_card.dart';

/// Mở bottom sheet soạn & lưu nhật ký riêng của một trẻ (`PUT /students/:id/daily-reports`).
///
/// Trả thông điệp thành công từ server nếu đã lưu, hoặc `null` nếu đóng.
Future<String?> showStudentDailyReportSheet(
  BuildContext context, {
  required String studentId,
  required String studentName,
  required String dateKey,
}) {
  return showAppBottomSheet<String>(
    context,
    builder: (_) => BlocProvider(
      create: (_) =>
          sl<StudentDailyReportBloc>()..add(StudentDailyReportStarted(studentId: studentId, dateKey: dateKey)),
      child: _StudentDailyReportSheet(studentId: studentId, studentName: studentName, dateKey: dateKey),
    ),
  );
}

class _StudentDailyReportSheet extends StatefulWidget {
  const _StudentDailyReportSheet({required this.studentId, required this.studentName, required this.dateKey});

  final String studentId;
  final String studentName;
  final String dateKey;

  @override
  State<_StudentDailyReportSheet> createState() => _StudentDailyReportSheetState();
}

class _StudentDailyReportSheetState extends State<_StudentDailyReportSheet> {
  final _activities = TextEditingController();
  final _meals = TextEditingController();
  final _sleep = TextEditingController();
  final _health = TextEditingController();
  bool _prefilled = false;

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

  void _prefill(CareContent content) {
    if (_prefilled) return;
    _prefilled = true;
    _activities.text = content.activities;
    _meals.text = content.meals;
    _sleep.text = content.sleep;
    _health.text = content.health;
  }

  CareContent _currentContent() =>
      CareContent(activities: _activities.text, meals: _meals.text, sleep: _sleep.text, health: _health.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(widget.dateKey);

    return BlocConsumer<StudentDailyReportBloc, StudentDailyReportState>(
      listenWhen: (a, b) => a.status != b.status || a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.status == LoadStatus.success && state.existing != null) {
          _prefill(state.existing!.content);
        }
        if (state.submitStatus == SubmitStatus.success) {
          Navigator.of(context).pop(state.submitMessage ?? l10n.dailyCarePersonalSaved);
        }
      },
      builder: (context, state) {
        final submitting = state.submitStatus == SubmitStatus.submitting;
        final submitError = state.submitStatus == SubmitStatus.failure && state.submitFailure != null
            ? careFailureMessage(l10n, state.submitFailure!)
            : null;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.82,
            minChildSize: 0.5,
            maxChildSize: 0.94,
            builder: (context, scrollController) => SafeArea(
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
                              Text(l10n.dailyCarePersonalTitle(widget.studentName), style: theme.textTheme.titleMedium),
                              Text(
                                Formatters.date(date),
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.commonClose,
                          onPressed: submitting ? null : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: switch (state.status) {
                      LoadStatus.initial || LoadStatus.loading => const Padding(
                        padding: AppSpacing.page,
                        child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 3),
                      ),
                      LoadStatus.failure when state.failure != null => AppErrorState(
                        failure: state.failure!,
                        onRetry: () => context.read<StudentDailyReportBloc>().add(
                          StudentDailyReportStarted(studentId: widget.studentId, dateKey: widget.dateKey),
                        ),
                      ),
                      _ => ListView(
                        controller: scrollController,
                        padding: AppSpacing.page,
                        children: [
                          if (submitError != null) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius: AppRadius.input,
                              ),
                              child: Text(
                                submitError,
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onErrorContainer),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          for (final field in CareField.values) ...[
                            Builder(
                              builder: (ctx) {
                                final (icon, label) = careFieldMeta(l10n, field);
                                return AppTextField(
                                  label: label,
                                  hint: l10n.dailyCareFieldHint,
                                  controller: _controllerOf(field),
                                  prefixIcon: icon,
                                  maxLines: 3,
                                  maxLength: kCareFieldMaxLength,
                                  enabled: !submitting,
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                    },
                  ),
                  if (state.status == LoadStatus.success)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                      child: AppButton(
                        label: l10n.commonSave,
                        icon: Icons.check_rounded,
                        loading: submitting,
                        onPressed: () =>
                            context.read<StudentDailyReportBloc>().add(StudentDailyReportSubmitted(_currentContent())),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
