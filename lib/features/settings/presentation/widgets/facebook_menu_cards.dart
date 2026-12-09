import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import 'facebook_menu_catalog.dart';

/// Tiêu đề nhóm công việc trên màn hình Menu: huy hiệu icon 2D theo mảng nghiệp vụ + tên nhóm + số lượng mục.
class FacebookWorkSectionHeader extends StatelessWidget {
  const FacebookWorkSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.count,
    this.imageAsset,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final int count;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeBg = isDark ? const Color(0xFFEBF2ED) : const Color(0xFFF3F7F4);
    final badgeBorder = isDark ? const Color(0xFFC9D8CE) : const Color(0xFFDFECE3);
    final pillBg = isDark ? const Color(0xFF24363E) : const Color(0xFFEFF5F1);
    final pillFg = isDark ? const Color(0xFFD2E5D9) : const Color(0xFF284B3C);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs + 2),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: badgeBorder),
                ),
                child: imageAsset != null
                    ? AppKitImage(asset: imageAsset!, size: 19, fallbackIcon: icon)
                    : Icon(icon, size: 16, color: const Color(0xFF1D3B2F)),
              ),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: AppReadableText(
                title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.15),
              ),
            ),
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: pillFg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lưới thẻ lối tắt công việc trên [HnCardGrid]:
/// - Khi nhóm có 1 mục duy nhất (ví dụ `Tài chính -> Học phí`): tự dàn thẻ ngang toàn chiều rộng, không để khoảng trống nửa hàng.
/// - Khi nhóm có từ 2 mục trở lên: dàn lưới 2 cột đồng đều chiều cao, tự thu gọn 1 cột ở màn hẹp/chữ 200%.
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
        if (visibleItems.length == 1)
          _FacebookShortcutHorizontalCard(item: visibleItems.first)
        else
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
          const SizedBox(height: AppSpacing.xs),
          FacebookMoreButton(
            expanded: showAll,
            hiddenCount: items.length - initialVisibleCount,
            onTap: onToggleShowAll!,
          ),
        ],
      ],
    );
  }
}

class FacebookMoreButton extends StatelessWidget {
  const FacebookMoreButton({super.key, required this.expanded, required this.hiddenCount, required this.onTap});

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
                    const SizedBox(width: AppSpacing.xxs),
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

Widget _buildShortcutPod(BuildContext context, FacebookMenuShortcut item) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  const podTintBg = Color(0xFFF3F7F4);
  const podTintFg = Color(0xFF1D3B2F);

  if (item.imageAsset != null) {
    return HnIconPod(
      asset: item.imageAsset!,
      tintContainer: podTintBg,
      tintForeground: podTintFg,
      size: 40,
      iconSize: 25,
      borderRadius: 11,
      elevated: false,
      fallbackIcon: item.icon,
    );
  }
  return ExcludeSemantics(
    child: Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFFEBF2ED) : podTintBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFDFECE3)),
      ),
      child: Icon(item.icon, size: 21, color: podTintFg),
    ),
  );
}

class _FacebookShortcutCard extends StatelessWidget {
  const _FacebookShortcutCard({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sub = item.effectiveSubtitle;

    return Semantics(
      button: true,
      label: '${item.title}, $sub',
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.97,
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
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
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _buildShortcutPod(context, item),
                    const SizedBox(height: AppSpacing.xs),
                    AppReadableText(
                      item.title,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
                    ),
                    const SizedBox(height: 2),
                    AppReadableText(
                      sub,
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.25),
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

class _FacebookShortcutHorizontalCard extends StatelessWidget {
  const _FacebookShortcutHorizontalCard({required this.item});

  final FacebookMenuShortcut item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sub = item.effectiveSubtitle;

    return Semantics(
      button: true,
      label: '${item.title}, $sub',
      child: AppPressScale(
        onTap: item.onTap,
        pressedScale: 0.98,
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    _buildShortcutPod(context, item),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppReadableText(
                            item.title,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
                          ),
                          const SizedBox(height: 2),
                          AppReadableText(
                            sub,
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.25),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ExcludeSemantics(
                      child: Icon(Icons.chevron_right_rounded, size: 22, color: scheme.onSurfaceVariant),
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

/// Khối cài đặt / tài khoản / hỗ trợ đóng mở mượt bên dưới các nhóm công việc.
class FacebookExpandableSection extends StatelessWidget {
  const FacebookExpandableSection({
    super.key,
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.imageAsset,
  });

  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final String? imageAsset;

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
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxs),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: imageAsset != null
                          ? AppKitImage(asset: imageAsset!, size: 24, fallbackIcon: icon)
                          : Icon(icon, size: 22, color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppReadableText(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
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
        if (reducedMotion)
          (expanded
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: child,
                )
              : const SizedBox.shrink())
        else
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
