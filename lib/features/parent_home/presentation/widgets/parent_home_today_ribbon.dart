import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Mục "Hôm nay của bé" dạng thanh tóm tắt 4 chỉ số (Đến trường / Ăn uống / Giấc ngủ / Hoạt động)
/// kèm hình minh họa bé mầm non và lưu ý riêng (nếu có).
class ParentTodayRibbonSection extends StatelessWidget {
  const ParentTodayRibbonSection({
    super.key,
    required this.attendance,
    required this.care,
    required this.showAttendance,
    required this.showCare,
    required this.onSeeDetail,
    required this.onAttendanceTap,
    required this.onCareTap,
    required this.onRetryAttendance,
    required this.onRetryCare,
  });

  final HomeSectionState<TodayAttendance> attendance;
  final HomeSectionState<TodayCareSummary> care;
  final bool showAttendance;
  final bool showCare;
  final VoidCallback onSeeDetail;
  final VoidCallback onAttendanceTap;
  final VoidCallback onCareTap;
  final VoidCallback onRetryAttendance;
  final VoidCallback onRetryCare;

  @override
  Widget build(BuildContext context) {
    if (!showAttendance && !showCare) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;

    final loading =
        (!showAttendance || attendance.status == LoadStatus.loading || attendance.status == LoadStatus.initial) &&
        (!showCare || care.status == LoadStatus.loading || care.status == LoadStatus.initial);
    final attData = attendance.data;
    final careData = care.data;

    final checkInValue = attData?.checkInTime != null
        ? Formatters.time(attData!.checkInTime, locale)
        : (attData != null ? StatusPresentation.attendance(context, attData.status).label : l10n.parentHomeNotYetShort);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookSectionHeader(
          title: l10n.parentHomeTodayTitle,
          icon: Icons.event_available_rounded,
          iconColor: AppPalette.calendarGreen,
          actionLabel: l10n.parentHomeSeeDetail,
          onAction: onSeeDetail,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark ? AppPalette.todayRibbonDark : AppPalette.todayRibbonLight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg + 2),
            border: Border.all(color: isDark ? AppPalette.todayRibbonBorderDark : AppPalette.todayRibbonBorderLight),
            boxShadow: isDark
                ? null
                : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 16, offset: Offset(0, 6))],
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm - 2, vertical: AppSpacing.sm + 2),
          child: loading
              ? const AppSkeleton(lines: 2, showAvatar: true, itemCount: 1)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final textScale = MediaQuery.textScalerOf(context).scale(1);
                        final compact = constraints.maxWidth < 330 || textScale >= 1.35;
                        final metrics = [
                          if (showAttendance)
                            _RibbonMetric(
                              icon: Icons.check_rounded,
                              tone: QuickTileTone.mint,
                              label: l10n.parentHomeArrivedLabel,
                              value: checkInValue,
                              onTap: onAttendanceTap,
                            ),
                          if (showCare) ...[
                            _RibbonMetric(
                              icon: Icons.restaurant_rounded,
                              svgAsset: AppAssets.careMeal,
                              tone: QuickTileTone.peach,
                              label: l10n.parentHomeMealsShort,
                              value: careData != null && careData.meals.isNotEmpty
                                  ? careData.meals
                                  : l10n.parentHomeNotYetShort,
                              onTap: onCareTap,
                            ),
                            _RibbonMetric(
                              icon: Icons.bedtime_rounded,
                              svgAsset: AppAssets.careSleep,
                              tone: QuickTileTone.lavender,
                              label: l10n.parentHomeSleepShort,
                              value: careData != null && careData.sleep.isNotEmpty
                                  ? careData.sleep
                                  : l10n.parentHomeNotYetShort,
                              onTap: onCareTap,
                            ),
                            _RibbonMetric(
                              icon: Icons.favorite_rounded,
                              svgAsset: AppAssets.careActivity,
                              tone: QuickTileTone.rose,
                              label: l10n.parentHomeActivityShort,
                              value: careData != null && careData.activities.isNotEmpty
                                  ? careData.activities
                                  : l10n.parentHomeNotYetShort,
                              onTap: onCareTap,
                            ),
                          ],
                        ];

                        if (compact) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const _ChildMascotBadge(),
                                  const SizedBox(width: AppSpacing.sm),
                                  if (showAttendance)
                                    Flexible(
                                      child: StatusPresentation.attendance(context, attData?.status).chip(dense: true),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  for (final m in metrics)
                                    SizedBox(width: (constraints.maxWidth - AppSpacing.sm) / 2, child: m),
                                ],
                              ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const _ChildMascotBadge(),
                                const SizedBox(width: 4),
                                for (final m in metrics) Expanded(child: m),
                              ],
                            ),
                            if (showAttendance && attData != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  StatusPresentation.attendance(context, attData.status).chip(dense: true),
                                  if (attData.note.isNotEmpty) ...[
                                    const SizedBox(width: AppSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        attData.note,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    if (showCare && careData != null && careData.privateNote.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs + 2),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withValues(alpha: isDark ? 0.55 : 0.72),
                          borderRadius: AppRadius.input,
                        ),
                        child: Text(
                          '${l10n.parentHomeCarePrivateNote}: ${careData.privateNote}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    if (showAttendance && attendance.status == LoadStatus.failure && attendance.failure != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppErrorState(failure: attendance.failure!, onRetry: onRetryAttendance, compact: true),
                    ],
                    if (showCare && care.status == LoadStatus.failure && care.failure != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppErrorState(failure: care.failure!, onRetry: onRetryCare, compact: true),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _ChildMascotBadge extends StatelessWidget {
  const _ChildMascotBadge();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: isDark ? AppPalette.darkBorder : Colors.white, width: 2.5),
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 8, offset: Offset(0, 3))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          AppAssets.childDayMascot,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => ColoredBox(
            color: AppPalette.quickTile(QuickTileTone.peach, isDark: isDark).tileBg,
            child: const Icon(Icons.child_care_rounded, color: AppPalette.brandSun, size: 30),
          ),
        ),
      ),
    );
  }
}

class _RibbonMetric extends StatelessWidget {
  const _RibbonMetric({
    required this.icon,
    this.svgAsset,
    required this.tone,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String? svgAsset;
  final QuickTileTone tone;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final style = AppPalette.quickTile(tone, isDark: isDark);
    return InkWell(
      borderRadius: AppRadius.input,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: style.iconBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: svgAsset != null
                  ? AppSvg(asset: svgAsset!, size: 22, fallbackIcon: icon)
                  : Icon(icon, color: style.iconFg, size: 18),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
                letterSpacing: -0.25,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 1),
            Text(
              value,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11.5,
                letterSpacing: -0.2,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
