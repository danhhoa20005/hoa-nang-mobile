import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Khối thẻ Hero Xanh Nước Biển (`Ocean Blue Gradient`) dùng chung cho đầu màn hình
/// trên điện thoại (Giáo viên, Bảo vệ, Phụ huynh).
class AppHeroCard extends StatelessWidget {
  const AppHeroCard({
    super.key,
    required this.kicker,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
    this.children = const [],
  });

  final String kicker;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.brandBlue,
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.heroShadow,
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kicker,
                  style: AppTextStyles.kicker.copyWith(
                    color: AppColors.heroTextMuted,
                  ),
                ),
              ),
              if (badgeText != null && badgeText!.trim().isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: Text(
                    badgeText!,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              subtitle!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.heroTextMuted,
              ),
            ),
          ],
          if (children.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
          if (primaryActionLabel != null && onPrimaryAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                ),
                onPressed: onPrimaryAction,
                icon: Icon(
                  primaryActionIcon ?? Icons.arrow_forward_rounded,
                  size: 20,
                ),
                label: Text(primaryActionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
