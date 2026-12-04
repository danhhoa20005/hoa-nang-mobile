import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../bloc/chef_daily_bloc.dart';

/// Mở bảng chi tiết suất ăn theo lớp, phân tách Đã chốt ĐD vs Dự kiến, suất thường vs suất đặc biệt và lịch sử (`CH04`).
Future<void> showChefServingsBreakdownSheet(BuildContext context, {required ChefDailyState state}) {
  return showAppBottomSheet<void>(context, builder: (_) => _ChefServingsBreakdownBody(state: state));
}

class _ChefServingsBreakdownBody extends StatelessWidget {
  const _ChefServingsBreakdownBody({required this.state});

  final ChefDailyState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final plan = state.servingPlan;
    final classes = plan?.classBreakdown ?? const <ClassroomServingPlan>[];
    final closing = state.reconciliation?.closing;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.kitchBreakdownTitle(Formatters.dateKeyDisplay(state.dateKey)), style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.kitchBreakdownSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            HnStatStrip(
              items: [
                HnStatItem(
                  label: l10n.kitchStatConfirmedAtt,
                  value: '${state.confirmedServings}',
                  accentColor: sem.success,
                ),
                HnStatItem(
                  label: l10n.kitchStatProjected,
                  value: '${state.projectedServings}',
                  accentColor: sem.warning,
                ),
                HnStatItem(label: l10n.kitchStatTotalCooked, value: '${state.totalCooked}', accentColor: sem.info),
              ],
            ),
            if (closing != null) ...[
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.success,
                title: l10n.kitchClosedEndOfDayTitle,
                message:
                    '${l10n.kitchClosedBreakdownMsg(Formatters.dateTime(closing.closedAt), closing.leftoverCookedCount, closing.disposedCookedCount)}'
                    '${closing.note.isNotEmpty ? ' · ${closing.note}' : ''}',
              ),
            ],
            if (state.allergyLoadFailed) ...[
              const SizedBox(height: AppSpacing.sm),
              LucianInlineAlert(
                tone: LucianAlertTone.danger,
                title: l10n.kitchSpecialDietIncompleteTitle,
                message: l10n.kitchAllergyFailMessage(
                  state.failedAllergyClassroomNames.length,
                  state.failedAllergyClassroomNames.join(', '),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (classes.isEmpty)
              AppEmptyState(title: l10n.kitchBreakdownEmpty, icon: Icons.restaurant_menu_rounded)
            else
              for (final cls in classes) ...[
                _BreakdownClassCard(
                  plan: cls,
                  operation: state.operationsByClass[cls.classroomId],
                  allergyLoadFailed: state.isAllergyLoadFailedFor(cls.classroomId),
                  specialDietPresentCount: state.presentSpecialDietCountFor(cls),
                  enrolledAllergyCount: state.allergyByClass[cls.classroomId]?.count ?? 0,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }
}

class _BreakdownClassCard extends StatelessWidget {
  const _BreakdownClassCard({
    required this.plan,
    required this.operation,
    required this.allergyLoadFailed,
    required this.specialDietPresentCount,
    required this.enrolledAllergyCount,
  });

  final ClassroomServingPlan plan;
  final MealServingOperation? operation;
  final bool allergyLoadFailed;
  final int? specialDietPresentCount;
  final int enrolledAllergyCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final op = operation;
    final isConfirmed = plan.attendanceComplete && plan.unmarkedCount == 0;
    final specialCount = specialDietPresentCount;
    final regularCount = specialCount == null
        ? null
        : (plan.recommendedServings - specialCount).clamp(0, plan.recommendedServings);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(plan.className, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${l10n.kitchClassPresentCount(plan.actualPresentStudents, plan.totalEnrolledStudents)}'
              '${plan.absentCount > 0 ? l10n.kitchClassAbsentSuffix(plan.absentCount) : ''}'
              '${plan.unmarkedCount > 0 ? l10n.kitchClassUnmarkedSuffix(plan.unmarkedCount) : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: isConfirmed ? l10n.kitchStatConfirmedAtt : l10n.kitchStatProjected,
              tone: isConfirmed ? StatusTone.success : StatusTone.warning,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(label: l10n.kitchChipPlan(plan.recommendedServings), tone: StatusTone.primary, dense: true),
              if (allergyLoadFailed || specialCount == null)
                AppStatusChip(
                  label: l10n.kitchAllergyPortionsUnknown,
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                )
              else ...[
                AppStatusChip(label: l10n.kitchRegularPortions(regularCount!), tone: StatusTone.neutral, dense: true),
                AppStatusChip(
                  label: l10n.kitchSpecialPortions(specialCount),
                  tone: specialCount > 0 ? StatusTone.danger : StatusTone.success,
                  dense: true,
                ),
              ],
              AppStatusChip(label: l10n.kitchChipCook(op?.cookedCount ?? '—'), tone: StatusTone.info, dense: true),
              AppStatusChip(
                label: l10n.kitchChipDeliver(op?.deliveredCount ?? '—'),
                tone: StatusTone.warning,
                dense: true,
              ),
              AppStatusChip(
                label: l10n.kitchChipReceive(op?.receivedCount ?? '—'),
                tone: StatusTone.success,
                dense: true,
              ),
            ],
          ),
          if (!allergyLoadFailed &&
              enrolledAllergyCount > 0 &&
              (specialCount ?? 0) == 0 &&
              plan.presentStudentIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.kitchAllergyAbsentTodayNote(enrolledAllergyCount),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          if (op?.deliveredAt != null || op?.receivedAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                if (op?.deliveredAt != null) l10n.kitchDeliveredColonTime(Formatters.time(op!.deliveredAt)),
                if (op?.receivedAt != null) l10n.kitchClassConfirmedColonTime(Formatters.time(op!.receivedAt)),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: sem.info, fontWeight: FontWeight.w600),
            ),
          ],
          if (op != null && op.history.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.kitchRecordHistoryLabel,
              style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xxs),
            for (final item in op.history)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${l10n.kitchHistoryBulletPortions(item.actionLabel, item.count)}'
                  '${item.at != null ? ' (${Formatters.time(item.at)})' : ''}'
                  '${item.note.trim().isNotEmpty ? ' — ${item.note.trim()}' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
