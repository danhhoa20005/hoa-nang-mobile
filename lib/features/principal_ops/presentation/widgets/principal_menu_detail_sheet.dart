import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../bloc/principal_menu_detail_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet xem đầy đủ thực đơn tuần (`GET /nutrition/menus/:id`) trước khi duyệt (`PR03`).
Future<void> showPrincipalMenuDetailSheet(
  BuildContext context, {
  required WeeklyMenuApprovalItem item,
  required bool isSelf,
  required bool busy,
  required VoidCallback onApprove,
  required VoidCallback onReturn,
  PrincipalMenuDetailBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalMenuDetailBloc>();
  activeBloc.add(MenuDetailLoaded(item.id));
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalMenuDetailBloc>.value(
      value: activeBloc,
      child: _MenuDetailBody(item: item, isSelf: isSelf, busy: busy, onApprove: onApprove, onReturn: onReturn),
    ),
  );
  if (owned) await activeBloc.close();
}

class _MenuDetailBody extends StatelessWidget {
  const _MenuDetailBody({
    required this.item,
    required this.isSelf,
    required this.busy,
    required this.onApprove,
    required this.onReturn,
  });

  final WeeklyMenuApprovalItem item;
  final bool isSelf;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalMenuDetailBloc, PrincipalMenuDetailState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalMenuDetailBloc>();
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.prinMenuDetailTitle(item.weekNumber, item.className),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${Formatters.date(item.startDate)} → ${Formatters.date(item.endDate)} · ${item.createdByName}',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(MenuDetailLoaded(item.id)),
                  builder: (context) => _MenuDetailLoadedView(detail: state.detail!),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isSelf) ...[
                      Text(
                        l10n.prinNoSelfApproveMenu,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l10n.prinReturnForEdit,
                            variant: AppButtonVariant.outlined,
                            onPressed: busy
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    onReturn();
                                  },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: AppButton(
                            label: l10n.prinApproveAndPublish,
                            onPressed: (busy || isSelf)
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    onApprove();
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuDetailLoadedView extends StatelessWidget {
  const _MenuDetailLoadedView({required this.detail});

  final WeeklyMenuDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrincipalKeyValueRow(label: l10n.prinFieldSchoolYear, value: detail.schoolYear),
                PrincipalKeyValueRow(label: l10n.prinFieldCreatedBy, value: detail.createdByName),
                PrincipalKeyValueRow(
                  label: l10n.prinFieldEffectiveRange,
                  value: '${Formatters.date(detail.startDate)} → ${Formatters.date(detail.endDate)}',
                ),
                if (detail.allergensExcluded.isNotEmpty)
                  PrincipalKeyValueRow(
                    label: l10n.prinFieldAllergensExcluded,
                    value: detail.allergensExcluded.join(', '),
                  ),
                if (detail.medicalNotes.isNotEmpty)
                  PrincipalKeyValueRow(label: l10n.prinFieldMedicalNotes, value: detail.medicalNotes),
              ],
            ),
          ),
          if (detail.allergyWarnings.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.danger,
              icon: Icons.warning_amber_rounded,
              title: l10n.prinAllergyMedicalWarningsTitle(detail.allergyWarnings.length),
              message: detail.allergyWarnings
                  .map(
                    (w) =>
                        '• ${w.studentName}: ${w.dishName} (${w.allergenMatched.isNotEmpty ? w.allergenMatched : w.diseaseMatched})',
                  )
                  .join('\n'),
            ),
          ],
          AppSectionHeader(title: l10n.prinDailyMenuBreakdownHeader(detail.days.length), topPadding: AppSpacing.md),
          if (detail.days.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinNoDailyMenuItems)
          else
            for (final day in detail.days) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            PrincipalApprovalLabels.dayOfWeek(day.dayOfWeek),
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (day.totalCalories > 0)
                          AppStatusChip(label: '${day.totalCalories} kcal', tone: StatusTone.info, dense: true),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (day.breakfast.isNotEmpty)
                      PrincipalKeyValueRow(label: l10n.prinMealBreakfast, value: day.breakfast.join(', ')),
                    if (day.morningSnack.isNotEmpty)
                      PrincipalKeyValueRow(label: l10n.prinMealMorningSnack, value: day.morningSnack.join(', ')),
                    if (day.lunch.isNotEmpty)
                      PrincipalKeyValueRow(label: l10n.prinMealLunch, value: day.lunch.join(', ')),
                    if (day.afternoonSnack.isNotEmpty)
                      PrincipalKeyValueRow(label: l10n.prinMealAfternoonSnack, value: day.afternoonSnack.join(', ')),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ),
    );
  }
}
