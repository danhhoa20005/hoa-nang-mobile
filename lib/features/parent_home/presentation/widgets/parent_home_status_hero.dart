import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Thẻ trạng thái điểm danh hôm nay trên Hero phụ huynh (P01).
class ParentTodayStatusHero extends StatelessWidget {
  const ParentTodayStatusHero({super.key, required this.attendance, required this.onTap, this.onRetry});

  final HomeSectionState<TodayAttendance>? attendance;
  final VoidCallback onTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final status = attendance?.status ?? LoadStatus.initial;

    final Widget child;
    if (status == LoadStatus.loading || status == LoadStatus.initial) {
      child = const KeyedSubtree(
        key: ValueKey('loading'),
        child: AppCard(child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1)),
      );
    } else if (status == LoadStatus.failure && attendance?.data == null) {
      final failure = attendance?.failure;
      child = KeyedSubtree(
        key: const ValueKey('error'),
        child: Semantics(
          liveRegion: true,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.parentHomeAttendanceTitle,
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    AppStatusChip(
                      label: l10n.parentHomeUnverifiedBadge,
                      tone: StatusTone.danger,
                      icon: Icons.error_outline_rounded,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.parentHomeUnverifiedAttendanceTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (failure != null)
                  AppErrorState(failure: failure, onRetry: onRetry ?? onTap, compact: true)
                else ...[
                  Text(
                    l10n.parentHomeUnverifiedAttendanceBody,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: l10n.commonRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.tonal,
                    expand: false,
                    onPressed: onRetry ?? onTap,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    } else {
      final data = attendance?.data;
      final pres = StatusPresentation.attendance(context, data?.status);
      final checkIn = data?.checkInTime != null ? Formatters.time(data!.checkInTime, locale) : null;
      final checkOut = data?.checkOutTime != null ? Formatters.time(data!.checkOutTime, locale) : null;

      final subtitle = switch ((checkIn, checkOut)) {
        (final String ci, final String co) => '${l10n.parentHomeCheckIn(ci)} · ${l10n.parentHomeCheckOut(co)}',
        (final String ci, null) => l10n.parentHomeCheckIn(ci),
        (null, final String co) => l10n.parentHomeCheckOut(co),
        (null, null) => data != null && data.note.isNotEmpty ? data.note : l10n.parentHomeAttendanceEmpty,
      };

      // HN-024: Chỉ 'present' dùng màu xanh tích cực; null/rỗng/lạ fallback về thông tin trung tính.
      final heroTone = switch (data?.status) {
        'present' => HnHeroTone.mint,
        'absent' => HnHeroTone.danger,
        'late' || 'absent_permission' => HnHeroTone.warm,
        _ => HnHeroTone.info,
      };

      child = KeyedSubtree(
        key: const ValueKey('content'),
        child: HnStatusHeroCard(
          eyebrow: l10n.parentHomeAttendanceTitle,
          badge: AppSvg(asset: AppAssets.featureAttendance, size: 16, fallbackIcon: pres.icon),
          headline: pres.label,
          subtitle: subtitle,
          tone: heroTone,
          mascotAsset: HoaNangKitAssets.glassFullBody,
          onTap: onTap,
          footer: (data != null && data.note.isNotEmpty && (checkIn != null || checkOut != null))
              ? AppReadableText(
                  data.note,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  preferSingleLine: false,
                )
              : null,
        ),
      );
    }
    return LucianSectionSwitcher(child: child);
  }
}
