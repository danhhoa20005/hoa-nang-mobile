import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../formatting/formatters.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Thẻ nổi đáy cứng chuẩn **Duolingo × Hoa Nắng v7.0**:
/// bề mặt sạch bo góc `16dp`, viền dày `2dp` (`#E5E5E5` / `#37464F`) kết hợp đáy cứng `0-blur`
/// (`3dp` cho thẻ bấm được, `2dp` cho thẻ nhóm) thay thế hoàn toàn bóng mờ đục và nhún mượt khi chạm.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.card,
    this.color,
    this.borderColor,
    this.gradient,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final Gradient? gradient;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final resolvedBorder = borderColor ?? tactile.outlineSubtle;
    final lipColor = gradient != null
        ? tactile.brandDepth
        : (borderColor ?? (isDark ? tactile.outlineSubtle : tactile.secondaryDepth));
    final lipDepth = onTap != null ? 3.0 : 2.0;
    final content = Padding(padding: padding, child: child);

    final surfaceCard = Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? theme.colorScheme.surface) : null,
        gradient: gradient,
        borderRadius: AppRadius.card,
        border: gradient != null && borderColor == null
            ? Border.all(color: tactile.brandDepth, width: AppSizes.borderWidth)
            : Border.all(color: resolvedBorder, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: lipColor, offset: Offset(0, lipDepth))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: onTap == null ? surfaceCard : AppPressScale(onTap: onTap, pressedScale: 0.975, child: surfaceCard),
    );
  }
}

/// Avatar chữ viết tắt hoặc placeholder vector phẳng. Không tạo ảnh AI giống trẻ thật (Spec §7.4).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = AppSizes.avatarMd, this.onHeroSurface = false});

  final String name;
  final double size;
  final bool onHeroSurface;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.34),
          child: AppSvg(asset: AppAssets.avatarPlaceholder, size: size, fallbackIcon: Icons.person_outline),
        ),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.avatarDarkTones : AppPalette.avatarLightTones;
    final tone = palette[trimmed.hashCode.abs() % palette.length];
    final bg = onHeroSurface ? Colors.white.withValues(alpha: 0.2) : tone.$1;
    final fg = onHeroSurface ? Colors.white : tone.$2;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.34),
          border: onHeroSurface ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5) : null,
        ),
        child: Text(
          Formatters.initials(trimmed),
          style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: size * 0.36),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

/// Tiêu đề mục phân cấp chuẩn Facebook Feed (gọn sắc nét, gắn chặt với nhóm thẻ bên dưới).
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.topPadding = AppSpacing.md + 2,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final hasAction = actionLabel != null && onAction != null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final titleWidget = Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 17.5,
          height: 23 / 17.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.25,
        ),
      ),
    );
    final actionBtn = hasAction
        ? TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            onPressed: onAction,
            child: Text(actionLabel!),
          )
        : null;
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (actionBtn != null && (constraints.maxWidth < 320 || textScale >= 1.45)) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [titleWidget, actionBtn],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: titleWidget),
              ?actionBtn,
            ],
          );
        },
      ),
    );
  }
}

/// Tiêu đề thẻ kèm nhãn trạng thái đáp ứng (tự xếp dọc ở 320dp hoặc 200% font).
class AppCardHeader extends StatelessWidget {
  const AppCardHeader({super.key, required this.title, this.subtitle, this.trailing});

  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final titleBlock = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, ?subtitle]);
    if (trailing == null) return titleBlock;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 310 || textScale >= 1.35) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: AppSpacing.xs),
              trailing!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: AppSpacing.xs),
            trailing!,
          ],
        );
      },
    );
  }
}
