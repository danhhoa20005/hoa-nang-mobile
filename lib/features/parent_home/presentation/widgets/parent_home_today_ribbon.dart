import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Mục "Hôm nay của bé" dạng thẻ nhóm trắng chuẩn quản lý ([HnGroupedCard] + [HnGroupedRow]):
/// hiển thị gọn 4 đầu mục Ăn uống, Giấc ngủ, Hoạt động, Sức khỏe kèm cảnh báo lưu ý riêng (**Lucian #072**).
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
    final act = context.activityColors;
    final locale = Localizations.localeOf(context).languageCode;

    final loading =
        (!showAttendance || attendance.status == LoadStatus.loading || attendance.status == LoadStatus.initial) &&
        (!showCare || care.status == LoadStatus.loading || care.status == LoadStatus.initial);
    final attData = attendance.data;
    final careData = care.data;
    final careLoadFailed = care.status == LoadStatus.failure && careData == null;
    final attLoadFailed = attendance.status == LoadStatus.failure && attData == null;

    final mealVal = careData != null && careData.meals.isNotEmpty ? careData.meals : l10n.parentHomeNotYetShort;
    final sleepVal = careData != null && careData.sleep.isNotEmpty ? careData.sleep : l10n.parentHomeNotYetShort;
    final activityVal = careData != null && careData.activities.isNotEmpty
        ? careData.activities
        : l10n.parentHomeNotYetShort;
    final healthVal = careData != null && careData.health.isNotEmpty ? careData.health : l10n.parentHomeNotYetShort;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: l10n.parentHomeTodayTitle,
          actionLabel: l10n.parentHomeSeeDetail,
          onAction: onSeeDetail,
          topPadding: AppSpacing.md,
        ),
        LucianSectionSwitcher(
          child: loading
              ? const KeyedSubtree(
                  key: ValueKey('loading'),
                  child: AppSkeleton(lines: 3, showAvatar: true, itemCount: 1),
                )
              : KeyedSubtree(
                  key: const ValueKey('content'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showAttendance && showAttendanceBadge) ...[
                        if (attLoadFailed)
                          _UnverifiedErrorCard(
                            message: l10n.parentHomeUnverifiedAttendanceBody,
                            onRetry: onRetryAttendance,
                          )
                        else
                          _AttendanceStatusRow(data: attData, locale: locale, onTap: onAttendanceTap),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (showCare)
                        if (careLoadFailed)
                          _UnverifiedErrorCard(message: l10n.parentHomeUnverifiedCareBody, onRetry: onRetryCare)
                        else
                          HnGroupedCard(
                            children: [
                              HnGroupedRow(
                                title: l10n.parentHomeActivityShort,
                                subtitle: activityVal,
                                imageAsset: AppAssets.careActivity,
                                icon: Icons.palette_rounded,
                                tintContainer: act.learning.container,
                                tintForeground: act.learning.foreground,
                                showChevron: true,
                                onTap: onCareTap,
                              ),
                              HnGroupedRow(
                                title: l10n.parentHomeMealsShort,
                                subtitle: mealVal,
                                imageAsset: AppAssets.careMeal,
                                icon: Icons.restaurant_rounded,
                                tintContainer: act.meal.container,
                                tintForeground: act.meal.foreground,
                                showChevron: true,
                                onTap: onCareTap,
                              ),
                              HnGroupedRow(
                                title: l10n.parentHomeSleepShort,
                                subtitle: sleepVal,
                                imageAsset: AppAssets.careSleep,
                                icon: Icons.bedtime_rounded,
                                tintContainer: act.sleep.container,
                                tintForeground: act.sleep.foreground,
                                showChevron: true,
                                onTap: onCareTap,
                              ),
                              HnGroupedRow(
                                title: l10n.parentHomeCareHealth,
                                subtitle: healthVal,
                                imageAsset: AppAssets.careHealth,
                                icon: Icons.health_and_safety_rounded,
                                tintContainer: act.care.container,
                                tintForeground: act.care.foreground,
                                showChevron: true,
                                onTap: onHealthTap ?? onCareTap,
                              ),
                            ],
                          ),
                      if (showCare && careData != null && careData.privateNote.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        LucianInlineAlert(
                          key: ValueKey('hn-note-${MediaQuery.sizeOf(context).width.round()}-$locale'),
                          title: l10n.parentHomeCarePrivateNote,
                          message: careData.privateNote,
                          tone: LucianAlertTone.info,
                          icon: Icons.favorite_outline_rounded,
                        ),
                      ],
                      if (showAttendance &&
                          showAttendanceBadge &&
                          !attLoadFailed &&
                          attendance.status == LoadStatus.failure &&
                          attendance.failure != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        AppErrorState(failure: attendance.failure!, onRetry: onRetryAttendance, compact: true),
                      ],
                      if (showCare && !careLoadFailed && care.status == LoadStatus.failure && care.failure != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        AppErrorState(failure: care.failure!, onRetry: onRetryCare, compact: true),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// Thẻ báo trạng thái chưa xác minh khi tải dữ liệu hôm nay thất bại (tránh hiện nhầm "Chưa ghi").
class _UnverifiedErrorCard extends StatelessWidget {
  const _UnverifiedErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded, color: theme.colorScheme.error, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.parentHomeUnverifiedBadge,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                AppStatusChip(label: l10n.parentHomeLoadErrorBadge, tone: StatusTone.danger, dense: true),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.commonRetry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng trạng thái điểm danh khi khối dựng độc lập (không dấu kiểm xanh khi `data == null`).
class _AttendanceStatusRow extends StatelessWidget {
  const _AttendanceStatusRow({required this.data, required this.locale, required this.onTap});

  final TodayAttendance? data;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pres = StatusPresentation.attendance(context, data?.status);
    final text = data?.checkInTime != null
        ? '${pres.label} · ${Formatters.time(data!.checkInTime, locale)}'
        : pres.label;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            data == null ? Icons.schedule_outlined : pres.icon,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppReadableText(text, style: Theme.of(context).textTheme.titleSmall, minSingleLineScale: 0.78),
          ),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
