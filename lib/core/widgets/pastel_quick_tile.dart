import 'package:flutter/material.dart';

import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Mô tả một ô truy cập nhanh trong lưới pastel Hoa Nắng.
class PastelQuickAction {
  const PastelQuickAction({
    required this.icon,
    required this.label,
    required this.tone,
    required this.onTap,
    this.svgAsset,
  });

  final IconData icon;
  final String label;
  final QuickTileTone tone;
  final VoidCallback onTap;
  final String? svgAsset;
}

/// Khối thẻ trắng bo tròn chứa lưới ô truy cập nhanh pastel (4 cột chuẩn,
/// tự rút về 3 hoặc 2 cột trên màn 320dp hoặc phóng chữ 200%).
class PastelQuickGridCard extends StatelessWidget {
  const PastelQuickGridCard({
    super.key,
    required this.items,
    this.semanticLabel,
    this.maxColumns = 4,
    this.compact = false,
  });

  final List<PastelQuickAction> items;
  final String? semanticLabel;
  final int maxColumns;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl + 2),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.8 : 0.65)),
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 20, offset: Offset(0, 8))],
        ),
        padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.md - 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final int cols;
            if (textScale >= 1.5 || constraints.maxWidth < 290) {
              cols = 2;
            } else if (textScale >= 1.2 || constraints.maxWidth < 340) {
              cols = maxColumns >= 3 ? 3 : maxColumns;
            } else {
              cols = maxColumns;
            }
            const spacing = AppSpacing.xs + 2;
            final tileWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in items)
                  SizedBox(
                    width: tileWidth,
                    child: PastelQuickTile(item: item),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Một ô pastel bo tròn kèm huy hiệu icon nổi (glossy soft-3D feel).
class PastelQuickTile extends StatelessWidget {
  const PastelQuickTile({super.key, required this.item});

  final PastelQuickAction item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final style = AppPalette.quickTile(item.tone, isDark: isDark);

    return Semantics(
      button: true,
      label: item.label,
      child: AppPressScale(
        onTap: item.onTap,
        child: Material(
          color: style.tileBg,
          borderRadius: BorderRadius.circular(AppRadius.md + 2),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: item.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 96),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.sm - 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.svgAsset != null)
                      AppSvg(asset: item.svgAsset!, size: 42, fallbackIcon: item.icon)
                    else
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [style.iconBg.withValues(alpha: 0.86), style.iconBg],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: style.iconBg.withValues(alpha: 0.34),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Icon(item.icon, color: style.iconFg, size: 22),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        letterSpacing: -0.2,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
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

/// Huy hiệu tờ lịch xé nhỏ cho thẻ thông báo / sự kiện (giống mẫu Hoa Nắng).
class StorybookCalendarBadge extends StatelessWidget {
  const StorybookCalendarBadge({super.key, required this.topLabel, required this.dayLabel, required this.accentColor});

  final String topLabel;
  final String dayLabel;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: 56,
        decoration: BoxDecoration(
          color: isDark ? AppPalette.darkSurfaceHigh : AppPalette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.colorScheme.outlineVariant),
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 8, offset: Offset(0, 3))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 11, color: accentColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              child: Column(
                children: [
                  Text(
                    topLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    dayLabel,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
