import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../formatting/formatters.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Thẻ nội dung chuẩn (bo góc 20, viền mảnh, không đổ bóng nặng).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.card,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.card,
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.cardShadow, blurRadius: 14, offset: Offset(0, 4))],
        ),
        child: Card(
          color: color,
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? content : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// Avatar chữ viết tắt. Không hiển thị ảnh trẻ khi chưa có chính sách cache an toàn.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = AppSizes.avatarMd});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.32),
          child: AppSvg(asset: AppAssets.avatarPlaceholder, size: size, fallbackIcon: Icons.person_outline),
        ),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.avatarDarkTones : AppPalette.avatarLightTones;
    final tone = palette[trimmed.hashCode.abs() % palette.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tone.$1, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Text(
          Formatters.initials(trimmed),
          style: TextStyle(color: tone.$2, fontWeight: FontWeight.w800, fontSize: size * 0.34),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

/// Tiêu đề mục kèm hành động tùy chọn (tự xuống dòng khi chữ lớn/màn hình hẹp).
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final hasAction = actionLabel != null && onAction != null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final titleWidget = Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleMedium));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (hasAction && (constraints.maxWidth < 320 || textScale >= 1.45)) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                titleWidget,
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: titleWidget),
              if (hasAction) TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          );
        },
      ),
    );
  }
}

/// Tiêu đề thẻ kèm nhãn trạng thái/badge đáp ứng (tự xếp dọc ở 320dp hoặc 200% font).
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
