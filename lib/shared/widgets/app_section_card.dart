import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Khung thẻ phân mục (`Card`) dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Tách riêng hàng `kicker + trailing` phía trên và hàng `icon + title` phía dưới
/// để tiêu đề luôn có 100% chiều ngang, không bao giờ bị ép xuống nhiều dòng hẹp.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.children,
    this.title,
    this.kicker,
    this.icon,
    this.iconColor = AppColors.primary,
    this.trailing,
    this.onTap,
    this.margin,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final String? title;
  final String? kicker;
  final IconData? icon;
  final Color iconColor;
  final Widget? trailing;
  final List<Widget> children;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final hasTitle = title != null && title!.trim().isNotEmpty;
    final hasKicker = kicker != null && kicker!.trim().isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasKicker) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    kicker!.toUpperCase(),
                    style: AppTextStyles.kicker.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.primary,
                    ),
                  ),
                ),
                if (!hasTitle && trailing != null) trailing!,
              ],
            ),
            if (hasTitle) const SizedBox(height: AppSpacing.xs),
          ],
          if (hasTitle || (trailing != null && !hasKicker)) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                if (hasTitle)
                  Expanded(
                    child: Text(title!, style: AppTextStyles.titleMedium),
                  ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  trailing!,
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ] else if (hasKicker) ...[
            const SizedBox(height: AppSpacing.sm),
          ],
          ...children,
        ],
      ),
    );

    final borderRadius = BorderRadius.circular(AppSpacing.radiusLg);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: onTap != null
            ? InkWell(borderRadius: borderRadius, onTap: onTap, child: content)
            : content,
      ),
    );
  }
}
