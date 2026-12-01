import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/pastel_quick_tile.dart';
import '../../../../core/widgets/storybook_sections.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';
import 'parent_home_daily_sections.dart';

/// (d) Học phí cần đóng — CHỈ ĐỌC, tuyệt đối không có nút thanh toán.
class TuitionHomeSection extends StatelessWidget {
  const TuitionHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<TuitionDueSummary> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return HomeSectionCard<TuitionDueSummary>(
      title: l10n.parentHomeTuitionTitle,
      icon: Icons.receipt_long_rounded,
      iconTone: QuickTileTone.sky,
      section: section,
      emptyText: l10n.parentHomeTuitionEmpty,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, data) {
        if (!data.hasDue) {
          return AppStatusChip(
            label: l10n.parentHomeTuitionAllPaid,
            tone: StatusTone.success,
            icon: Icons.check_circle_outline,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Formatters.money(data.totalRemaining, locale),
              style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.parentHomeTuitionUnpaidCount(data.unpaidCount), style: theme.textTheme.bodyMedium),
            if (data.nearestDueDate != null)
              Text(
                l10n.parentHomeTuitionNearestDue(Formatters.date(data.nearestDueDate, locale)),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        );
      },
    );
  }
}

/// (e) Thông báo lớp mới nhất theo kiểu thẻ sự kiện kèm huy hiệu tờ lịch xé Hoa Nắng.
class AnnouncementsHomeSection extends StatelessWidget {
  const AnnouncementsHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<List<HomeAnnouncementItem>> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  static const _badgeColors = [AppPalette.calendarCoral, AppPalette.calendarGreen, AppPalette.calendarBlue];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    final Widget body = switch (section.status) {
      LoadStatus.initial || LoadStatus.loading => const AppCard(child: AppSkeleton(lines: 2, showAvatar: false)),
      LoadStatus.failure when section.failure != null => AppCard(
        child: AppErrorState(failure: section.failure!, onRetry: onRetry, compact: true),
      ),
      LoadStatus.empty => AppCard(
        onTap: onTap,
        child: Text(l10n.parentHomeAnnouncementsEmpty, style: muted),
      ),
      _ when section.data != null && section.data!.isNotEmpty => _AnnouncementCardsList(
        items: section.data!,
        locale: locale,
        onTap: onTap,
      ),
      _ => AppCard(
        onTap: onTap,
        child: Text(l10n.parentHomeAnnouncementsEmpty, style: muted),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StorybookSectionHeader(
          title: l10n.parentHomeAnnouncementsTitle,
          icon: Icons.campaign_rounded,
          iconColor: AppPalette.calendarCoral,
          actionLabel: l10n.commonSeeAll,
          onAction: onTap,
        ),
        body,
      ],
    );
  }
}

class _AnnouncementCardsList extends StatelessWidget {
  const _AnnouncementCardsList({required this.items, required this.locale, required this.onTap});

  final List<HomeAnnouncementItem> items;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final stackVertically = items.length == 1 || textScale >= 1.35;

    Widget buildCard(HomeAnnouncementItem item, int index) {
      final dt = item.publishedAt != null ? SchoolTime.toSchool(item.publishedAt!) : SchoolTime.now();
      final weekday = DateFormat('EEE', locale).format(dt);
      final dayMonth = DateFormat('dd/MM', locale).format(dt);
      final accent = AnnouncementsHomeSection._badgeColors[index % AnnouncementsHomeSection._badgeColors.length];
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            StorybookCalendarBadge(topLabel: weekday, dayLabel: dayMonth, accentColor: accent),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.content.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.content,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (stackVertically) {
      return Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            buildCard(items[i], i),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth * 0.78).clamp(240.0, 320.0);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs + 2),
                SizedBox(width: cardWidth, child: buildCard(items[i], i)),
              ],
            ],
          ),
        );
      },
    );
  }
}
