import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import 'facebook_menu_catalog.dart';

/// Lưới thẻ lối tắt 2 cột đồng đều chiều cao chuẩn **Facebook Menu** (xây trên [HnCardGrid]):
/// - Mọi thẻ cùng hàng bằng phẳng tuyệt đối, tự thu gọn 1 cột ở màn hẹp/chữ 200%.
/// - Khi danh sách vượt [initialVisibleCount] (mặc định 8) và không đang lọc tìm kiếm, hiển thị
///   nút mở rộng kiểu Facebook "Xem thêm / Thu gọn" ngay bên dưới lưới thẻ.
class FacebookShortcutCardGrid extends StatelessWidget {
  const FacebookShortcutCardGrid({
    super.key,
    required this.items,
    this.initialVisibleCount = 8,
    this.showAll = true,
    this.onToggleShowAll,
  });

  final List<FacebookMenuShortcut> items;
  final int initialVisibleCount;
  final bool showAll;
  final VoidCallback? onToggleShowAll;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final hasOverflow = onToggleShowAll != null && items.length > initialVisibleCount;
    final visibleItems = (hasOverflow && !showAll) ? items.take(initialVisibleCount).toList(growable: false) : items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnCardGrid(
          columns: 2,
          compactColumns: 1,
          compactWidth: 290,
          compactTextScale: 1.75,
          spacing: 10,
          runSpacing: 10,
          children: [for (final item in visibleItems) _FacebookShortcutCard(item: item)],
        ),
        if (hasOverflow) ...[
          const SizedBox(height: 10),
          _FacebookMoreButton(
            expanded: showAll,
            hiddenCount: items.length - initialVisibleCount,
            onTap: onToggleShowAll!,
          ),
        ],
      ],
    );
  }
}

class _FacebookMoreButton extends StatelessWidget {
  const _FacebookMoreButton({required this.expanded, required this.hiddenCount, required this.onTap});

  final bool expanded;
  final int hiddenCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.buttonRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      expanded ? context.l10n.commonCollapse : context.l10n.settingsMenuSeeMore(hiddenCount),
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: tactile.linkText),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: tactile.linkText,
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

class _FacebookShortcutCard extends StatelessWidget {
  const _FacebookShortcutCard({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final tintBg = isDark
        ? Color.alphaBlend(item.accentColor.withValues(alpha: 0.22), scheme.surfaceContainerHigh)
        : Color.alphaBlend(item.accentColor.withValues(alpha: 0.12), Colors.white);
    final tintFg = isDark ? Color.lerp(item.accentColor, Colors.white, 0.35)! : item.accentColor;

    return Semantics(
      button: true,
      label: '${item.title}, ${item.group}',
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.97,
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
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
              onTap: () {
                AppHaptics.selection();
                item.onTap();
              },
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (item.imageAsset != null)
                      HnIconPod(
                        asset: item.imageAsset!,
                        tintContainer: tintBg,
                        tintForeground: tintFg,
                        size: 38,
                        iconSize: 24,
                        borderRadius: 12,
                        elevated: false,
                        fallbackIcon: item.icon,
                      )
                    else
                      ExcludeSemantics(
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: tintBg, borderRadius: BorderRadius.circular(12)),
                          child: Icon(item.icon, size: 20, color: tintFg),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.22),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.group,
                          style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

/// Khối cài đặt / hỗ trợ đóng mở mượt kiểu Facebook Menu (dưới lưới lối tắt 2 cột).
class FacebookExpandableSection extends StatelessWidget {
  const FacebookExpandableSection({
    super.key,
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion ? Duration.zero : const Duration(milliseconds: 240);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Semantics(
          button: true,
          expanded: expanded,
          label: title,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              onToggle();
            },
            borderRadius: AppRadius.input,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Row(
                  children: [
                    ExcludeSemantics(child: Icon(icon, size: 22, color: scheme.onSurfaceVariant)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0.0,
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: child,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
