import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Header 3D Clay Cartoon tràn viền cho trang chủ Phụ huynh & Giáo viên Hoa Nắng.
///
/// Dựng nền bầu trời – đồi hoa cúc với nhân vật 3D ở bên phải, khoảng trời thoáng
/// bên trái cho lời chào rõ nét (WCAG AA Light/Dark) và thẻ trắng nổi (`overlappingCard`)
/// chồng mềm lên mép đồi cỏ ở đáy.
class StorybookHeroBanner extends StatelessWidget {
  const StorybookHeroBanner({
    super.key,
    required this.greeting,
    required this.displayName,
    required this.unreadCount,
    required this.notificationsTooltip,
    required this.notificationsSemanticLabel,
    required this.onNotificationsTap,
    this.heroImageAsset,
    this.schoolSubtitle,
    this.switcherPill,
    this.onChatTap,
    this.chatTooltip,
    this.overlappingCard,
    this.isTeacher = false,
  });

  final String greeting;
  final String displayName;
  final String? heroImageAsset;
  final String? schoolSubtitle;
  final Widget? switcherPill;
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
    final bgImage = heroImageAsset ?? (isTeacher ? AppAssets.heroTeacherClay : AppAssets.heroParentClay);

    return Stack(
      children: [
        // Nền cảnh 3D Clay Cartoon (cô bé/cô giáo + ông mặt trời + đồi hoa cúc) kéo đến nửa thẻ nổi.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: overlappingCard == null ? 0 : 44,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.elliptical(420, 32)),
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
                Positioned(
                  top: 30,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.34 : 0.98,
                      child: Image.asset(
                        bgImage,
                        fit: BoxFit.cover,
                        alignment: const Alignment(1.0, 0.85),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                // Lớp phủ nhẹ phía trái đảm bảo chữ lời chào đạt tương phản cao trên cả sáng & tối.
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          gradient[0].withValues(alpha: isDark ? 0.86 : 0.62),
                          gradient[1].withValues(alpha: isDark ? 0.56 : 0.18),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.50, 0.92],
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
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 224),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 22,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: isDark ? AppPalette.darkText : AppPalette.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (displayName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            height: 1.22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: theme.colorScheme.primary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (schoolSubtitle != null && schoolSubtitle!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          constraints: const BoxConstraints(maxWidth: 210),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.65 : 0.88),
                            borderRadius: AppRadius.chip,
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.7 : 0.8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isTeacher ? Icons.calendar_today_rounded : Icons.school_rounded,
                                size: 13,
                                color: isDark ? theme.colorScheme.primary : theme.colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  schoolSubtitle!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11.5,
                                    color: isDark ? AppPalette.darkText : AppPalette.textPrimary,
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
                if (switcherPill != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 224),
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
                ],
                if (overlappingCard != null) ...[const SizedBox(height: AppSpacing.lg + 6), overlappingCard!],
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
        ExcludeSemantics(
          child: Image.asset(
            AppAssets.clayBrandDaisy,
            width: 38,
            height: 38,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const AppSvg(asset: AppAssets.mascotSun, size: 38, fallbackIcon: Icons.wb_sunny_rounded),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'Hoa Nắng',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: isDark ? AppPalette.darkText : AppPalette.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
        color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.94 : 0.98),
        shape: CircleBorder(
          side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.7 : 0.6)),
        ),
        elevation: isDark ? 0 : 2,
        shadowColor: AppPalette.dockShadow,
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
