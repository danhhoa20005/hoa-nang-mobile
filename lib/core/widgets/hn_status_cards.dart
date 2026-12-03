import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';
import 'lucian_rolling_metric.dart';

/// Tông màu dịu cho thẻ tóm tắt trạng thái chính ([HnStatusHeroCard]).
enum HnHeroTone { mint, warm, danger, info }

/// Thẻ trạng thái/tóm tắt chính tông pastel dịu chuẩn bố cục quản lý (`.hero` / `.summary`):
/// tương phản cao Light & Dark, chữ rõ ràng, hỗ trợ linh vật minh họa bên phải tự ẩn ở màn nhỏ.
class HnStatusHeroCard extends StatelessWidget {
  const HnStatusHeroCard({
    super.key,
    required this.eyebrow,
    required this.headline,
    this.headlineWidget,
    this.subtitle,
    this.badge,
    this.mascotAsset,
    this.tone = HnHeroTone.mint,
    this.onTap,
    this.footer,
  });

  final String eyebrow;
  final String headline;
  final Widget? headlineWidget;
  final String? subtitle;
  final Widget? badge;
  final String? mascotAsset;
  final HnHeroTone tone;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final (bg, border, lip, eyebrowColor, titleColor, bodyColor) = _colors(context, isDark);
    final showMascot =
        mascotAsset != null &&
        MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(1) < 1.5;

    final inner = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  eyebrow.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: eyebrowColor,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    fontSize: 10.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (badge != null) ...[const SizedBox(width: AppSpacing.xs), badge!],
                            ],
                          ),
                          const SizedBox(height: 6),
                          headlineWidget ??
                              Text(
                                headline,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 22,
                                  height: 1.18,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                  letterSpacing: -0.45,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: bodyColor,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (showMascot) ...[
                      const SizedBox(width: AppSpacing.sm),
                      ExcludeSemantics(child: AppKitImage(asset: mascotAsset!, size: 74)),
                    ],
                  ],
                ),
                if (footer != null) ...[const SizedBox(height: AppSpacing.sm), footer!],
              ],
            ),
          ),
        ),
      ),
    );

    return onTap == null ? inner : AppPressScale(onTap: onTap, pressedScale: 0.985, child: inner);
  }

  (Color, Color, Color, Color, Color, Color) _colors(BuildContext context, bool isDark) {
    final sem = context.semantic;
    return switch (tone) {
      HnHeroTone.mint =>
        isDark
            ? (
                const Color(0xFF1C3A16),
                AppPalette.featherGreen,
                const Color(0xFF2D6600),
                AppPalette.sproutLime,
                Colors.white,
                const Color(0xFFD7FFB8),
              )
            : (
                const Color(0xFFD7FFB8),
                AppPalette.featherGreen,
                AppPalette.featherDepth,
                AppPalette.brandGreen,
                const Color(0xFF225200),
                const Color(0xFF2C6600),
              ),
      HnHeroTone.warm =>
        isDark
            ? (
                const Color(0xFF3B2D0E),
                AppPalette.beeGold,
                const Color(0xFF8A6800),
                AppPalette.beeGold,
                Colors.white,
                const Color(0xFFFFF3B8),
              )
            : (
                const Color(0xFFFFF3B8),
                AppPalette.beeGold,
                AppPalette.beeDepth,
                const Color(0xFF7A4D00),
                const Color(0xFF663E00),
                const Color(0xFF7A4D00),
              ),
      HnHeroTone.danger =>
        isDark
            ? (
                sem.dangerContainer,
                AppPalette.cardinalRed,
                const Color(0xFF9E1616),
                sem.danger,
                Colors.white,
                sem.danger,
              )
            : (
                sem.dangerContainer,
                AppPalette.cardinalRed,
                AppPalette.cardinalDepth,
                sem.danger,
                sem.danger,
                sem.danger,
              ),
      HnHeroTone.info =>
        isDark
            ? (sem.infoContainer, AppPalette.macawBlue, const Color(0xFF0E6894), sem.info, Colors.white, sem.info)
            : (sem.infoContainer, AppPalette.macawBlue, AppPalette.macawDepth, sem.info, sem.info, sem.info),
    };
  }
}

/// Dữ liệu một ô chỉ số trong [HnStatStrip].
class HnStatItem {
  const HnStatItem({required this.label, required this.value, this.accentColor, this.onTap});

  final String label;
  final String value;
  final Color? accentColor;
  final VoidCallback? onTap;
}

/// Dải 3 cột chỉ số bằng nhau chuẩn quản lý (`.stats`) dùng **Lucian #098** cuộn số mượt.
class HnStatStrip extends StatelessWidget {
  const HnStatStrip({super.key, required this.items});

  final List<HnStatItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 300 || MediaQuery.textScalerOf(context).scale(1) >= 1.65;
        if (compact) {
          return Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _StatTile(item: items[i], theme: theme, scheme: scheme, horizontal: true),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(item: items[i], theme: theme, scheme: scheme, horizontal: false),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item, required this.theme, required this.scheme, required this.horizontal});

  final HnStatItem item;
  final ThemeData theme;
  final ColorScheme scheme;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final valueStyle = theme.textTheme.titleLarge?.copyWith(
      fontSize: 21,
      fontWeight: FontWeight.w800,
      color: item.accentColor ?? scheme.onSurface,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final labelWidget = Text(
      item.label,
      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
    );
    final metric = FittedBox(
      fit: BoxFit.scaleDown,
      child: LucianRollingMetric(value: item.value, style: valueStyle),
    );

    return AppCard(
      onTap: item.onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: labelWidget),
                const SizedBox(width: AppSpacing.xs),
                metric,
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [metric, const SizedBox(height: 4), labelWidget],
            ),
    );
  }
}
