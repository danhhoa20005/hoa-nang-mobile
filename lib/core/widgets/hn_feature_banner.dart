import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'hn_icon_pod.dart';

/// Thẻ tiêu đề minh họa Hoa Nắng nhỏ gọn dùng cho các màn nghiệp vụ hằng ngày
/// (Sổ bé, Đón trẻ, Thực đơn, Tin nhắn, Thông báo).
///
/// Tự động ẩn linh vật ở bên phải khi màn hình quá hẹp (`< 340dp`) hoặc bật phóng chữ lớn
/// (`>= 1.55x`) để bảo đảm reflow sạch ở mốc `320dp + 200%` và tương phản chữ WCAG AA Light/Dark.
class HnFeatureBanner extends StatelessWidget {
  const HnFeatureBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.mascotAsset,
    this.patternAsset = HoaNangKitAssets.patternFlower,
    this.accentColor = AppPalette.brandGreen,
    this.padding = const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final String mascotAsset;
  final String patternAsset;
  final Color accentColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final outline = theme.extension<TactileTheme>()?.outlineSubtle ?? scheme.outlineVariant;
    final showMascot = MediaQuery.sizeOf(context).width >= 340 && MediaQuery.textScalerOf(context).scale(1) < 1.55;

    final startColor = isDark
        ? Color.alphaBlend(accentColor.withValues(alpha: 0.18), scheme.surfaceContainerLow)
        : Color.alphaBlend(accentColor.withValues(alpha: 0.12), Colors.white);
    final endColor = isDark
        ? Color.alphaBlend(accentColor.withValues(alpha: 0.08), scheme.surfaceContainer)
        : Color.alphaBlend(AppPalette.sun.withValues(alpha: 0.10), const Color(0xFFFFFEF8));
    final podTint = Color.alphaBlend(accentColor.withValues(alpha: 0.18), Colors.white);

    final tactile = context.tactile;
    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: outline, width: AppSizes.borderWidth),
          boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg - 1),
          child: AppPatternOverlay(
            patternAsset: patternAsset,
            opacity: 0.18,
            scale: 3.4,
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  bottom: -14,
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: isDark ? 0.14 : 0.24,
                      child: const AppKitImage(
                        asset: HoaNangKitAssets.stickerHills,
                        width: 124,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 2),
                  child: Row(
                    children: [
                      HnIconPod(
                        asset: iconAsset,
                        tintContainer: podTint,
                        tintForeground: accentColor,
                        size: 40,
                        iconSize: 26,
                        borderRadius: 13,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.25),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (showMascot) ...[
                        const SizedBox(width: AppSpacing.xs),
                        ExcludeSemantics(child: AppKitImage(asset: mascotAsset, size: 48)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
