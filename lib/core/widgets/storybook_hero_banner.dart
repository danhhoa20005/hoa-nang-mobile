import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Header bầu trời – đồng cỏ – ngôi trường Hoa Nắng theo mẫu thiết kế trực quan.
///
/// Cho phép truyền `overlappingCard` nằm ở đáy để thẻ Truy cập nhanh chồng mềm
/// lên phần đồi cỏ phía sau mà vẫn giữ 100% layout động (320dp/200%) và hit-test chuẩn.
class StorybookHeroBanner extends StatelessWidget {
  const StorybookHeroBanner({
    super.key,
    required this.greeting,
    required this.displayName,
    required this.switcherPill,
    required this.unreadCount,
    required this.notificationsTooltip,
    required this.notificationsSemanticLabel,
    required this.onNotificationsTap,
    this.schoolSubtitle,
    this.onChatTap,
    this.chatTooltip,
    this.overlappingCard,
    this.isTeacher = false,
  });

  final String greeting;
  final String displayName;
  final String? schoolSubtitle;
  final Widget switcherPill;
  final int unreadCount;
  final String notificationsTooltip;
  final String notificationsSemanticLabel;
  final VoidCallback onNotificationsTap;
  final VoidCallback? onChatTap;
  final String? chatTooltip;
  final Widget? overlappingCard;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gradient = isTeacher
        ? (isDark ? AppPalette.teacherHeroGradientDark : AppPalette.teacherHeroGradientLight)
        : (isDark ? AppPalette.parentHeroGradientDark : AppPalette.parentHeroGradientLight);

    return Stack(
      children: [
        // Lớp nền bầu trời – đồng cỏ – trường học nâng cao để toàn bộ ngôi trường
        // hiển thị trọn vẹn ngay phía trên mép thẻ Truy cập nhanh chồng lên đồi cỏ.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: overlappingCard == null ? 0 : 148,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: gradient,
                      stops: const [0.0, 0.78, 1.0],
                    ),
                  ),
                ),
                IgnorePointer(
                  child: Opacity(
                    opacity: isDark ? 0.32 : 0.96,
                    child: Image.asset(
                      AppAssets.heroSchoolScene,
                      fit: BoxFit.cover,
                      alignment: Alignment.bottomRight,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          gradient[0].withValues(alpha: isDark ? 0.80 : 0.56),
                          gradient[1].withValues(alpha: isDark ? 0.48 : 0.14),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.54, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              overlappingCard == null ? AppSpacing.md : AppSpacing.xxs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroTopBar(
                  unreadCount: unreadCount,
                  notificationsTooltip: notificationsTooltip,
                  notificationsSemanticLabel: notificationsSemanticLabel,
                  onNotificationsTap: onNotificationsTap,
                  onChatTap: onChatTap,
                  chatTooltip: chatTooltip,
                ),
                const SizedBox(height: AppSpacing.md - 2),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 256),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppPalette.darkText.withValues(alpha: 0.86) : AppPalette.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (displayName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: isDark ? AppPalette.darkText : AppPalette.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (schoolSubtitle != null && schoolSubtitle!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Container(
                          constraints: const BoxConstraints(maxWidth: 214),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.55 : 0.76),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.school_rounded,
                                size: 13,
                                color: isDark ? theme.colorScheme.primary : theme.colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  schoolSubtitle!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    color: isDark ? AppPalette.darkText : theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 224),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.94 : 0.96),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
                      boxShadow: isDark
                          ? null
                          : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 16, offset: Offset(0, 6))],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs + 1),
                    child: switcherPill,
                  ),
                ),
                if (overlappingCard != null) ...[const SizedBox(height: AppSpacing.md), overlappingCard!],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroTopBar extends StatelessWidget {
  const _HeroTopBar({
    required this.unreadCount,
    required this.notificationsTooltip,
    required this.notificationsSemanticLabel,
    required this.onNotificationsTap,
    this.onChatTap,
    this.chatTooltip,
  });

  final int unreadCount;
  final String notificationsTooltip;
  final String notificationsSemanticLabel;
  final VoidCallback onNotificationsTap;
  final VoidCallback? onChatTap;
  final String? chatTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        const ExcludeSemantics(
          child: AppSvg(asset: AppAssets.mascotSun, size: 40, fallbackIcon: Icons.wb_sunny_rounded),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hoa Nắng',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  color: isDark ? AppPalette.darkText : AppPalette.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'School',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: isDark ? AppPalette.darkMuted : AppPalette.textPrimary.withValues(alpha: 0.78),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        _FloatingCircleAction(
          tooltip: notificationsTooltip,
          semanticLabel: notificationsSemanticLabel,
          onTap: onNotificationsTap,
          child: Badge.count(
            count: unreadCount,
            isLabelVisible: unreadCount > 0,
            maxCount: 99,
            backgroundColor: AppPalette.badgeRed,
            child: const Icon(Icons.notifications_none_rounded, size: 22),
          ),
        ),
        if (onChatTap != null) ...[
          const SizedBox(width: AppSpacing.xs),
          _FloatingCircleAction(
            tooltip: chatTooltip ?? '',
            semanticLabel: chatTooltip ?? '',
            onTap: onChatTap!,
            child: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
          ),
        ],
      ],
    );
  }
}

class _FloatingCircleAction extends StatelessWidget {
  const _FloatingCircleAction({
    required this.tooltip,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.92 : 0.96),
        shape: const CircleBorder(),
        elevation: isDark ? 0 : 2,
        shadowColor: AppPalette.cardShadow,
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: tooltip,
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch - 4, minHeight: AppSizes.minTouch - 4),
          onPressed: onTap,
          icon: child,
        ),
      ),
    );
  }
}
