import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_section_card.dart';

/// Mô tả một ô chức năng trong lưới Bento trên điện thoại ([AppActionGrid]).
class AppActionItem {
  const AppActionItem(
    this.icon,
    this.title,
    this.onTap, [
    this.subtitle,
    this.iconColor,
  ]);

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final Color? iconColor;
}

/// Lưới chức năng chuẩn Mobile Bento Grid (`2 cột` trên điện thoại, `3 cột` trên màn lớn).
class AppActionGrid extends StatelessWidget {
  const AppActionGrid({super.key, required this.items, this.kicker});

  final String? kicker;
  final List<AppActionItem> items;

  Widget _buildCard(AppActionItem item, bool isDark) {
    final tone =
        item.iconColor ?? (isDark ? AppColors.darkPrimary : AppColors.primary);
    return AppSectionCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: item.onTap,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(item.icon, color: tone, size: 20),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        if (item.subtitle != null && item.subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            item.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 560
            ? 3
            : (constraints.maxWidth < 280 ? 1 : 2);
        final rows = <Widget>[];
        for (var i = 0; i < items.length; i += cols) {
          final cells = <Widget>[];
          for (var c = 0; c < cols; c++) {
            if (c > 0) cells.add(const SizedBox(width: AppSpacing.sm));
            final idx = i + c;
            cells.add(
              Expanded(
                child: idx < items.length
                    ? _buildCard(items[idx], isDark)
                    : const SizedBox.shrink(),
              ),
            );
          }
          if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpacing.sm));
          rows.add(Row(children: cells));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (kicker != null && kicker!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xxs,
                  bottom: AppSpacing.xs,
                ),
                child: Text(kicker!, style: AppTextStyles.kicker),
              ),
            ...rows,
          ],
        );
      },
    );
  }
}
