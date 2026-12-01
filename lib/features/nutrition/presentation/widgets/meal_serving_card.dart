import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/nutrition_entities.dart';
import 'meal_receipt_sheet.dart';

export 'meal_receipt_sheet.dart' show showMealReceiptSheet;

/// Thẻ theo dõi và xác nhận nhận suất ăn trong ngày của lớp (chỉ hiển thị cho giáo viên).
class MealServingCard extends StatelessWidget {
  const MealServingCard({
    super.key,
    required this.servingStatus,
    this.record,
    this.failure,
    this.todayKey,
    this.onRetry,
    this.onConfirmPressed,
  });

  final LoadStatus servingStatus;
  final MealServingRecord? record;
  final Failure? failure;
  final String? todayKey;
  final VoidCallback? onRetry;
  final ValueChanged<MealServingRecord>? onConfirmPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    if (servingStatus == LoadStatus.initial && record == null && failure == null) {
      return const SizedBox.shrink();
    }
    if (servingStatus == LoadStatus.loading && record == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.nutritionServingTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
          ],
        ),
      );
    }
    if (servingStatus == LoadStatus.failure && record == null && failure != null) {
      return AppCard(
        child: AppErrorState(failure: failure!, onRetry: onRetry, compact: true),
      );
    }

    final data = record;
    final effectiveTodayKey = todayKey ?? SchoolTime.todayKey();
    final isToday = data == null || data.dateKey == effectiveTodayKey;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lunch_dining_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: Text(l10n.nutritionServingTitle, style: theme.textTheme.titleSmall)),
              ],
            ),
            trailing: _statusChip(context, data),
          ),
          if (data != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                AppStatusChip(
                  label: l10n.nutritionServingPlanned(data.plannedAtCook),
                  tone: StatusTone.neutral,
                  icon: Icons.event_note_outlined,
                  dense: true,
                ),
                AppStatusChip(
                  label: l10n.nutritionServingCooked(data.cookedCount),
                  tone: StatusTone.info,
                  icon: Icons.soup_kitchen_outlined,
                  dense: true,
                ),
                if (data.deliveredCount != null)
                  AppStatusChip(
                    label: l10n.nutritionServingDelivered(data.deliveredCount!),
                    tone: StatusTone.primary,
                    icon: Icons.local_shipping_outlined,
                    dense: true,
                  ),
                if (data.receivedCount != null)
                  AppStatusChip(
                    label: l10n.nutritionServingReceived(data.receivedCount!),
                    tone: StatusTone.success,
                    icon: Icons.check_circle_outline,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (data == null || !data.isDelivered)
            Text(
              l10n.nutritionServingWaitingKitchen,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else if (data.canConfirmReceived) ...[
            Text(
              l10n.nutritionServingReadyConfirm,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isToday)
              AppButton(
                label: l10n.nutritionServingConfirmAction,
                icon: Icons.check_circle_outline,
                onPressed: () {
                  if (onConfirmPressed != null) {
                    onConfirmPressed!(data);
                  } else {
                    showMealReceiptSheet(context, record: data);
                  }
                },
              )
            else
              Text(
                l10n.nutritionServingTodayOnly,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
          ] else if (data.receivedAt != null)
            Text(
              Formatters.time(data.receivedAt, locale),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, MealServingRecord? data) {
    final l10n = context.l10n;
    if (data != null && data.isReceived) {
      return AppStatusChip(
        label: l10n.nutritionServingConfirmedBadge,
        tone: StatusTone.success,
        icon: Icons.check_circle_outline,
        dense: true,
      );
    }
    if (data != null && data.canConfirmReceived) {
      return AppStatusChip(label: l10n.statusPending, tone: StatusTone.warning, icon: Icons.schedule, dense: true);
    }
    return AppStatusChip(label: l10n.statusNotRecorded, tone: StatusTone.neutral, dense: true);
  }
}
