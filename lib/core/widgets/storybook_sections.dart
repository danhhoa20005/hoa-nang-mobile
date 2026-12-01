import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Tiêu đề mục có biểu tượng màu nhỏ (hoặc SVG) + nút "Xem chi tiết >" giống mẫu Hoa Nắng.
class StorybookSectionHeader extends StatelessWidget {
  const StorybookSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    this.svgAsset,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String? svgAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasAction = actionLabel != null && onAction != null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    final titleGroup = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (svgAsset != null)
          AppSvg(asset: svgAsset!, size: 22, fallbackIcon: icon)
        else
          Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );

    final actionWidget = hasAction
        ? InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.xxs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      actionLabel!,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isDark ? theme.colorScheme.primary : AppPalette.linkBlue,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: isDark ? theme.colorScheme.primary : AppPalette.linkBlue,
                  ),
                ],
              ),
            ),
          )
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md + 2, bottom: AppSpacing.xs + 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (hasAction && (constraints.maxWidth < 310 || textScale >= 1.45)) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [titleGroup, actionWidget!],
            );
          }
          return Row(
            children: [
              Expanded(child: titleGroup),
              if (actionWidget != null) ...[const SizedBox(width: AppSpacing.xs), actionWidget],
            ],
          );
        },
      ),
    );
  }
}

/// Banner minh họa đồng cỏ Hoa Nắng ở cuối trang chủ phụ huynh.
class HoaNangExploreBanner extends StatelessWidget {
  const HoaNangExploreBanner({super.key, required this.line1, required this.line2});

  final String line1;
  final String line2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppPalette.exploreBannerTextDark : AppPalette.exploreBannerTextLight;
    final scrimColor = isDark ? AppPalette.exploreBannerScrimDark : AppPalette.exploreBannerScrimLight;

    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        boxShadow: isDark
            ? null
            : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 14, offset: Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: isDark ? 0.45 : 1.0,
              child: Image.asset(
                AppAssets.exploreBannerBg,
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => ColoredBox(color: theme.colorScheme.primaryContainer),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [scrimColor, scrimColor.withValues(alpha: 0.52), Colors.transparent],
                  stops: const [0.0, 0.52, 0.78],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, 134, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  line1,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        line2,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.favorite_rounded, size: 18, color: AppPalette.heartRose),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
