import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Khung chung cho từng section độc lập trên trang chủ: skeleton/lỗi/rỗng/dữ liệu.
class HomeSectionCard<T> extends StatelessWidget {
  const HomeSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.section,
    required this.emptyText,
    required this.onRetry,
    required this.builder,
    this.iconTone = QuickTileTone.mint,
    this.onTap,
    this.emptyBuilder,
  });

  final String title;
  final IconData icon;
  final QuickTileTone iconTone;
  final HomeSectionState<T> section;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onTap;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeStyle = AppPalette.quickTile(iconTone, isDark: isDark);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    final Widget content = switch (section.status) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      LoadStatus.failure when section.failure != null => AppErrorState(
        failure: section.failure!,
        onRetry: onRetry,
        compact: true,
      ),
      LoadStatus.empty => emptyBuilder?.call(context) ?? Text(emptyText, style: muted),
      _ when section.data != null => builder(context, section.data as T),
      _ => Text(emptyText, style: muted),
    };

    return AppCard(
      onTap: section.status == LoadStatus.failure ? null : onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: badgeStyle.tileBg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: AppSizes.iconSm, color: badgeStyle.iconBg),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              if (onTap != null) Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          content,
        ],
      ),
    );
  }
}

/// (a) Điểm danh hôm nay.
class AttendanceHomeSection extends StatelessWidget {
  const AttendanceHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TodayAttendance> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return HomeSectionCard<TodayAttendance>(
      title: l10n.parentHomeAttendanceTitle,
      icon: Icons.fact_check_outlined,
      section: section,
      emptyText: l10n.parentHomeAttendanceEmpty,
      onTap: onTap,
      onRetry: onRetry,
      emptyBuilder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPresentation.attendance(context, null).chip(dense: true),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.parentHomeAttendanceEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      builder: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPresentation.attendance(context, data.status).chip(dense: true),
          if (data.checkInTime != null || data.checkOutTime != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xxs,
              children: [
                if (data.checkInTime != null)
                  Text(
                    l10n.parentHomeCheckIn(Formatters.time(data.checkInTime, locale)),
                    style: theme.textTheme.bodyMedium,
                  ),
                if (data.checkOutTime != null)
                  Text(
                    l10n.parentHomeCheckOut(Formatters.time(data.checkOutTime, locale)),
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
          ],
          if (data.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              data.note,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// (b) Sổ chăm sóc hôm nay.
class CareHomeSection extends StatelessWidget {
  const CareHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TodayCareSummary> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return HomeSectionCard<TodayCareSummary>(
      title: l10n.parentHomeCareTitle,
      icon: Icons.menu_book_outlined,
      section: section,
      emptyText: l10n.parentHomeCareEmpty,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data.activities.isNotEmpty) _SummaryLine(label: l10n.parentHomeCareActivities, value: data.activities),
          if (data.meals.isNotEmpty) _SummaryLine(label: l10n.parentHomeCareMeals, value: data.meals),
          if (data.sleep.isNotEmpty) _SummaryLine(label: l10n.parentHomeCareSleep, value: data.sleep),
          if (data.health.isNotEmpty) _SummaryLine(label: l10n.parentHomeCareHealth, value: data.health),
          if (data.privateNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: AppRadius.input,
              ),
              child: Text(
                '${l10n.parentHomeCarePrivateNote}: ${data.privateNote}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// (c) Thực đơn hôm nay.
class MenuHomeSection extends StatelessWidget {
  const MenuHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TodayMenuSummary> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HomeSectionCard<TodayMenuSummary>(
      title: l10n.parentHomeMenuTitle,
      icon: Icons.restaurant_rounded,
      iconTone: QuickTileTone.rose,
      section: section,
      emptyText: l10n.parentHomeMenuEmpty,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data.breakfast.isNotEmpty) _SummaryLine(label: l10n.parentHomeMenuBreakfast, value: data.breakfast),
          if (data.lunch.isNotEmpty) _SummaryLine(label: l10n.parentHomeMenuLunch, value: data.lunch),
          if (data.afternoonSnack.isNotEmpty) _SummaryLine(label: l10n.parentHomeMenuSnack, value: data.afternoonSnack),
          if (data.totalCalories > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            AppStatusChip(
              label: l10n.parentHomeMenuCalories(data.totalCalories),
              tone: StatusTone.info,
              icon: Icons.local_fire_department_outlined,
              dense: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Text.rich(
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        TextSpan(
          style: theme.textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
