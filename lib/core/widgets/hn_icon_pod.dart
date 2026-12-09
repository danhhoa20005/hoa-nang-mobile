import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';

/// Khung bọc icon PNG màu chuẩn **UI/UX Pro Max — Kindexa**:
/// đồng nhất bo góc, viền, đổ bóng 3D nhẹ ở Light Mode và dùng nền sáng dịu ánh trăng
/// (`>= 8:1` tương phản) ở Dark Mode để các nét mực tối trong icon minh họa (như dao/nĩa của
/// `moduleMeal`, gáy sách `stickerBook`, lịch `moduleCalendar`) không bao giờ bị chìm nền.
class HnIconPod extends StatelessWidget {
  const HnIconPod({
    super.key,
    required this.asset,
    required this.tintContainer,
    required this.tintForeground,
    this.size = 48,
    this.iconSize = 31,
    this.borderRadius = 15,
    this.elevated = true,
    this.fallbackIcon,
  });

  /// Tạo nhanh từ cặp màu [ActivityTone].
  factory HnIconPod.fromTone({
    Key? key,
    required String asset,
    required ActivityTone tone,
    double size = 48,
    double iconSize = 31,
    double borderRadius = 15,
    bool elevated = true,
    IconData? fallbackIcon,
  }) {
    return HnIconPod(
      key: key,
      asset: asset,
      tintContainer: tone.container,
      tintForeground: tone.foreground,
      size: size,
      iconSize: iconSize,
      borderRadius: borderRadius,
      elevated: elevated,
      fallbackIcon: fallbackIcon,
    );
  }

  final String asset;
  final Color tintContainer;
  final Color tintForeground;
  final double size;
  final double iconSize;
  final double borderRadius;
  final bool elevated;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Nền sứ xanh sage cực dịu (Porcelain Sage) giảm bão hòa màu nền, tôn nét icon 2D Duotone tinh tế & chuyên nghiệp.
    final bgColor = isDark
        ? Color.alphaBlend(tintContainer.withValues(alpha: 0.16), const Color(0xFFEBF2ED))
        : (elevated ? Colors.white : Color.alphaBlend(tintContainer.withValues(alpha: 0.20), const Color(0xFFF4F8F5)));
    final borderColor = isDark
        ? Color.alphaBlend(tintForeground.withValues(alpha: 0.24), const Color(0xFFC9D8CE))
        : Color.alphaBlend(tintForeground.withValues(alpha: elevated ? 0.18 : 0.12), const Color(0xFFE1EBE4));

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: elevated
              ? const [BoxShadow(color: Color(0x121D3B2F), blurRadius: 4, offset: Offset(0, 1.5))]
              : null,
        ),
        child: asset.endsWith('.svg')
            ? AppSvg(asset: asset, size: iconSize, fallbackIcon: fallbackIcon)
            : AppKitImage(asset: asset, size: iconSize, fallbackIcon: fallbackIcon),
      ),
    );
  }
}
