import 'package:flutter/material.dart';

import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';
import 'hn_card_grid.dart';
import 'hn_icon_pod.dart';

/// Mục hành động nhanh trong lưới 3 cột ([HnQuickTileGrid]).
class HnQuickTileItem {
  const HnQuickTileItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.imageAsset,
    this.tintContainer,
    this.tintForeground,
    this.badge,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? imageAsset;
  final Color? tintContainer;
  final Color? tintForeground;
  final String? badge;
}

/// Lưới tiện ích nhanh chuẩn Facebook + Hoa Nắng (3 cột hoặc 2 cột đồng đều chiều cao qua [HnCardGrid]):
/// thẻ trắng bo tròn 16dp nổi bóng mềm, ô icon pastel 42×42 ở trên, nhãn gọn ở dưới;
/// tự chuyển 2 cột ở màn hẹp/chữ 200% mà không bao giờ lệch đáy giữa các thẻ cùng hàng.
class HnQuickTileGrid extends StatelessWidget {
  const HnQuickTileGrid({super.key, required this.items, this.columns = 3});

  final List<HnQuickTileItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return HnCardGrid(
      columns: columns,
      compactColumns: 2,
      compactWidth: 310,
      compactTextScale: 1.55,
      spacing: 10,
      runSpacing: 10,
      children: [for (final item in items) _QuickTileCard(item: item)],
    );
  }
}

class _QuickTileCard extends StatelessWidget {
  const _QuickTileCard({required this.item});

  final HnQuickTileItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final bg = item.tintContainer ?? scheme.primaryContainer;
    final fg = item.tintForeground ?? scheme.onPrimaryContainer;

    final iconWidget = item.imageAsset != null
        ? HnIconPod(
            asset: item.imageAsset!,
            tintContainer: bg,
            tintForeground: fg,
            size: 40,
            iconSize: 25,
            borderRadius: 13,
            elevated: false,
            fallbackIcon: item.icon,
          )
        : Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? Color.alphaBlend(fg.withValues(alpha: 0.22), scheme.surfaceContainerHigh) : bg,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: fg.withValues(alpha: isDark ? 0.36 : 0.22), width: 1.5),
            ),
            child: Icon(item.icon, size: 22, color: fg),
          );

    return Semantics(
      button: true,
      label: item.badge != null ? '${item.label}, ${item.badge}' : item.label,
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.96,
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
            boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 3))],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.card,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: item.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        iconWidget,
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    if (item.badge != null && item.badge!.isNotEmpty)
                      Positioned(
                        top: -4,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: scheme.error, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            item.badge!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onError,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khung nhóm danh sách dạng thẻ trắng chuẩn Facebook với đường kẻ thụt đầu dòng tinh tế.
class HnGroupedCard extends StatelessWidget {
  const HnGroupedCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    this.dividerIndent = 50,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final dividerColor = context.tactile.outlineSubtle.withValues(alpha: 0.72);
    return AppCard(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: dividerIndent, color: dividerColor),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Dòng mục chuẩn trong [HnGroupedCard] (min-height 56dp, icon/avatar trái, tiêu đề + phụ giữa, thẻ/mũi tên phải).
class HnGroupedRow extends StatelessWidget {
  const HnGroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.icon,
    this.imageAsset,
    this.tintContainer,
    this.tintForeground,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final IconData? icon;
  final String? imageAsset;
  final Color? tintContainer;
  final Color? tintForeground;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = tintContainer ?? scheme.primaryContainer;
    final fg = tintForeground ?? scheme.onPrimaryContainer;
    final isDark = theme.brightness == Brightness.dark;

    final resolvedLeading =
        leading ??
        (imageAsset != null
            ? HnIconPod(
                asset: imageAsset!,
                tintContainer: bg,
                tintForeground: fg,
                size: 38,
                iconSize: 23,
                borderRadius: 12,
                elevated: false,
                fallbackIcon: icon,
              )
            : icon != null
            ? Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? Color.alphaBlend(fg.withValues(alpha: 0.22), scheme.surfaceContainerHigh) : bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: fg),
              )
            : null);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Row(
              children: [
                if (resolvedLeading != null) ...[resolvedLeading, const SizedBox(width: 11)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.28),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: AppSpacing.xs), trailing!],
                if (showChevron) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
