import 'package:flutter/material.dart';

/// Hiển thị ảnh PNG/WebP từ bộ tài nguyên `Hoa_Nang_App_Asset_Kit` với lọc sắc nét,
/// không nhấp nháy khung hình và fallback an toàn khi thiếu tài nguyên.
class AppKitImage extends StatelessWidget {
  const AppKitImage({
    super.key,
    required this.asset,
    this.size,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.label,
    this.fallbackIcon,
    this.borderRadius,
  });

  final String asset;
  final double? size;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final String? label;
  final IconData? fallbackIcon;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;
    Widget image = Image.asset(
      asset,
      width: w,
      height: h,
      fit: fit,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon ?? Icons.image_outlined,
        size: size ?? 24,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}

/// Lớp phủ họa tiết lặp liền mạch (`sprout_tile`, `flower_tile`, `cloud_tile`) từ `06_Patterns/`.
///
/// Tự động giảm độ đậm trong Dark mode để giữ độ tương phản chữ và tránh rối nền.
class AppPatternOverlay extends StatelessWidget {
  const AppPatternOverlay({super.key, required this.patternAsset, this.opacity = 0.28, this.scale = 2.8, this.child});

  final String patternAsset;
  final double opacity;
  final double scale;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveOpacity = isDark ? (opacity * 0.14).clamp(0.0, 0.1) : opacity;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Opacity(
                opacity: effectiveOpacity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(patternAsset),
                      repeat: ImageRepeat.repeat,
                      scale: scale,
                      filterQuality: FilterQuality.low,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}
