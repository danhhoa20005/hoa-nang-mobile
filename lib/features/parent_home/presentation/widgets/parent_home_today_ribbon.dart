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

/// Mục "Hôm nay của bé" dạng lưới 2×2 thẻ Bento Pastel 3D Clay (Bữa ăn / Giấc ngủ /
/// Sức khỏe / Học & chơi) đồng bộ bảng màu Web Khoa, kèm ghi chú riêng và khôi phục lỗi.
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
    this.onHealthTap,
    this.showAttendanceBadge = true,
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
  final VoidCallback? onHealthTap;
  final bool showAttendanceBadge;

  @override
  Widget build(BuildContext context) {
    if (!showAttendance && !showCare) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final act = context.activityColors;
    final locale = Localizations.localeOf(context).languageCode;

    final loading =
        (!showAttendance || attendance.status == LoadStatus.loading || attendance.status == LoadStatus.initial) &&
        (!showCare || care.status == LoadStatus.loading || care.status == LoadStatus.initial);
    final attData = attendance.data;
    final careData = care.data;

    final mealVal = careData != null && careData.meals.isNotEmpty ? careData.meals : l10n.parentHomeNotYetShort;
    final sleepVal = careData != null && careData.sleep.isNotEmpty ? careData.sleep : l10n.parentHomeNotYetShort;
    final healthVal = careData != null && careData.health.isNotEmpty ? careData.health : l10n.parentHomeNotYetShort;
    final activityVal = careData != null && careData.activities.isNotEmpty
        ? careData.activities
        : l10n.parentHomeNotYetShort;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookSectionHeader(
          title: l10n.parentHomeTodayTitle,
          icon: Icons.event_available_rounded,
          iconColor: AppPalette.calendarGreen,
          svgAsset: AppAssets.featureAttendance,
          actionLabel: l10n.parentHomeSeeDetail,
          onAction: onSeeDetail,
        ),
        if (loading)
          const AppSkeleton(lines: 3, showAvatar: true, itemCount: 1)
        else ...[
          if (showAttendance && showAttendanceBadge) ...[
            _AttendanceStatusStrip(data: attData, locale: locale, onTap: onAttendanceTap),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (showCare)
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final singleCol = constraints.maxWidth < 260 || textScale >= 1.85;
                const gap = AppSpacing.sm;

                final cards = [
                  _ClayBentoCard(
                    tone: act.meal,
                    rasterAsset: AppAssets.clayBentoMeal,
                    svgFallback: AppAssets.careMeal,
                    fallbackIcon: Icons.restaurant_rounded,
                    label: '${l10n.parentHomeMealsShort}:',
                    value: mealVal,
                    onTap: onCareTap,
                  ),
                  _ClayBentoCard(
                    tone: act.sleep,
                    rasterAsset: AppAssets.clayBentoSleep,
                    svgFallback: AppAssets.careSleep,
                    fallbackIcon: Icons.bedtime_rounded,
                    label: '${l10n.parentHomeSleepShort}:',
                    value: sleepVal,
                    onTap: onCareTap,
                  ),
                  _ClayBentoCard(
                    tone: act.care,
                    rasterAsset: AppAssets.clayBentoHealth,
                    svgFallback: AppAssets.careHealth,
                    fallbackIcon: Icons.health_and_safety_rounded,
                    label: '${l10n.parentHomeCareHealth}:',
                    value: healthVal,
                    onTap: onHealthTap ?? onCareTap,
                  ),
                  _ClayBentoCard(
                    tone: act.learning,
                    rasterAsset: AppAssets.clayBentoActivity,
                    svgFallback: AppAssets.careActivity,
                    fallbackIcon: Icons.palette_rounded,
                    label: '${l10n.parentHomeActivityShort}:',
                    value: activityVal,
                    onTap: onCareTap,
                  ),
                ];

                return Column(
                  children: [
                    if (singleCol)
                      for (var i = 0; i < cards.length; i++) ...[if (i > 0) const SizedBox(height: gap), cards[i]]
                    else
                      for (var i = 0; i < cards.length; i += 2) ...[
                        if (i > 0) const SizedBox(height: gap),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: cards[i]),
                              const SizedBox(width: gap),
                              Expanded(child: i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
                            ],
                          ),
                        ),
                      ],
                  ],
                );
              },
            ),
          if (showAttendance && attData != null && attData.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs + 2),
            Text(
              attData.note,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (showCare && careData != null && careData.privateNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: isDark ? 0.65 : 0.85),
                borderRadius: AppRadius.card,
              ),
              child: Text(
                '${l10n.parentHomeCarePrivateNote}: ${careData.privateNote}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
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
      ],
    );
  }
}

/// Thanh trạng thái điểm danh gọn dùng khi khối dựng độc lập (UX-05 / UX-06: không dấu kiểm xanh khi `data == null`).
class _AttendanceStatusStrip extends StatelessWidget {
  const _AttendanceStatusStrip({required this.data, required this.locale, required this.onTap});

  final TodayAttendance? data;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (IconData icon, Color bg, Color fg) = switch (data?.status) {
      'present' => (Icons.check_rounded, semantic.successContainer, semantic.success),
      'late' => (Icons.schedule_rounded, semantic.warningContainer, semantic.warning),
      'absent' || 'absent_permission' => (Icons.event_busy_rounded, semantic.dangerContainer, semantic.danger),
      _ => (Icons.schedule_outlined, semantic.neutralContainer, semantic.neutral),
    };
    final label = StatusPresentation.attendance(context, data?.status).label;
    final text = data?.checkInTime != null ? '$label · ${Formatters.time(data!.checkInTime, locale)}' : label;

    return InkWell(
      borderRadius: AppRadius.card,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.card),
        child: Row(
          children: [
            Icon(icon, color: fg, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: fg, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Một ô Bento Pastel lớn có hình 3D Clay mềm nổi phía trên, nhãn phụ và giá trị đậm rõ.
class _ClayBentoCard extends StatelessWidget {
  const _ClayBentoCard({
    required this.tone,
    required this.rasterAsset,
    required this.svgFallback,
    required this.fallbackIcon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final ActivityTone tone;
  final String rasterAsset;
  final String svgFallback;
  final IconData fallbackIcon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: '$label $value',
      child: AppPressScale(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          decoration: BoxDecoration(
            color: tone.container,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: tone.foreground.withValues(alpha: isDark ? 0.24 : 0.10)),
            boxShadow: isDark
                ? null
                : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 14, offset: Offset(0, 5))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm + 2,
                  AppSpacing.sm,
                  AppSpacing.sm + 2,
                  AppSpacing.sm + 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: ExcludeSemantics(
                        child: Image.asset(
                          rasterAsset,
                          width: 68,
                          height: 68,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => AppSvg(asset: svgFallback, size: 52, fallbackIcon: fallbackIcon),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(color: tone.foreground, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
