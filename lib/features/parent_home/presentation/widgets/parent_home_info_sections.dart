import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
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
      icon: Icons.receipt_long_outlined,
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

/// (e) Thông báo lớp mới nhất (tối đa 2 mục).
class AnnouncementsHomeSection extends StatelessWidget {
  const AnnouncementsHomeSection({super.key, required this.section, required this.onTap, required this.onRetry});

  final HomeSectionState<List<HomeAnnouncementItem>> section;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return HomeSectionCard<List<HomeAnnouncementItem>>(
      title: l10n.parentHomeAnnouncementsTitle,
      icon: Icons.campaign_outlined,
      section: section,
      emptyText: l10n.parentHomeAnnouncementsEmpty,
      onTap: onTap,
      onRetry: onRetry,
      builder: (context, items) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.md),
            Text(items[i].title, style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (items[i].content.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(items[i].content, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            if (items[i].publishedAt != null) ...[
              const SizedBox(height: 2),
              Text(
                Formatters.dateTime(items[i].publishedAt, locale),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
