// Bespoke Facebook × Duolingo notched bar styled with Lucian UX/UI motion & tokens

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Một mục điều hướng cho thanh đáy chuẩn Facebook × Duolingo [LucianNotchedNavBar].
class LucianNotchedNavItem {
  const LucianNotchedNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Thanh điều hướng đáy gọn `54dp` chuẩn **Facebook × Duolingo** tối ưu tối đa không gian hiển thị:
/// - Bề mặt Snow/Night phẳng, viền đỉnh `1.5dp` (`#E5E5E5` / `#37464F`) không bóng mờ.
/// - Thanh chỉ báo trượt `3dp` màu **Macaw Blue** (`#1CB0F6` / `#49C0F8`) chạy mượt sát cạnh trên
///   kiểu Facebook kết hợp icon sắc nét, vầng nền dịu nhẹ và badge **Cardinal Red** (`#FF4B4B`).
/// - Hỗ trợ phím mũi tên Trái/Phải, TalkBack semantics, `320dp + 200%` và Reduced Motion.
class LucianNotchedNavBar extends StatefulWidget {
  const LucianNotchedNavBar({super.key, required this.items, required this.selectedIndex, required this.onSelected});

  final List<LucianNotchedNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<LucianNotchedNavBar> createState() => _LucianNotchedNavBarState();
}

class _LucianNotchedNavBarState extends State<LucianNotchedNavBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _pos;

  int _safeIndex(int raw, int count) => count <= 0 ? 0 : raw.clamp(0, count - 1);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    _pos = AlwaysStoppedAnimation<double>(_safeIndex(widget.selectedIndex, widget.items.length).toDouble());
  }

  @override
  void didUpdateWidget(covariant LucianNotchedNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = widget.items.length;
    if (count <= 0) return;
    final target = _safeIndex(widget.selectedIndex, count).toDouble();
    final lengthChanged = count != oldWidget.items.length;
    if (lengthChanged) {
      // HN-019: Khi số tab đổi động theo `enabledModules`, neo lại vị trí chỉ báo trong phạm vi hợp lệ.
      _pos = AlwaysStoppedAnimation<double>(target);
      _controller.value = 1.0;
      return;
    }
    if (widget.selectedIndex == oldWidget.selectedIndex) return;
    final currentPos = _pos.value.clamp(0.0, (count - 1).toDouble());
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos = AlwaysStoppedAnimation<double>(target);
      _controller.value = 1.0;
    } else {
      _pos = Tween<double>(
        begin: currentPos,
        end: target,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index < 0 || index >= widget.items.length) return;
    AppHaptics.selection();
    widget.onSelected(index);
  }

  void _step(int delta) {
    if (widget.items.isEmpty) return;
    _select((widget.selectedIndex + delta + widget.items.length) % widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final count = widget.items.length;
    final safeSelectedIndex = _safeIndex(widget.selectedIndex, count);

    final barBg = isDark ? AppPalette.darkBackground : AppPalette.surface;
    final indicatorColor = isDark ? AppPalette.darkActionStrong : AppPalette.macawBlue;
    final activeColor = isDark ? AppPalette.darkActionStrong : AppPalette.actionStrong;
    final activePillBg = context.semantic.infoContainer;
    final idleColor = scheme.onSurfaceVariant;
    final topBorder = tactile.outlineSubtle;

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): _PrevNavIntent(),
        SingleActivator(LogicalKeyboardKey.arrowRight): _NextNavIntent(),
      },
      actions: <Type, Action<Intent>>{
        _PrevNavIntent: CallbackAction<_PrevNavIntent>(onInvoke: (_) => _step(-1)),
        _NextNavIntent: CallbackAction<_NextNavIntent>(onInvoke: (_) => _step(1)),
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: barBg,
          border: Border(top: BorderSide(color: topBorder, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tabBarMinHeight),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final hPad = width < 340 ? 2.0 : 4.0;
                final slotWidth = (width - hPad * 2) / count;
                final indicatorWidth = math.min(slotWidth * 0.68, 52.0);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final clampedPos = _pos.value.clamp(0.0, (count - 1).toDouble());
                        final centerX = hPad + slotWidth * (clampedPos + 0.5);
                        final left = (centerX - indicatorWidth / 2).clamp(hPad, width - hPad - indicatorWidth);
                        return Positioned(
                          top: 0,
                          left: left,
                          width: indicatorWidth,
                          height: 3,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: indicatorColor,
                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(3)),
                            ),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(
                        children: [
                          for (var i = 0; i < count; i++)
                            Expanded(
                              child: _NavTabSlot(
                                item: widget.items[i],
                                selected: i == safeSelectedIndex,
                                reducedMotion: reducedMotion,
                                activeColor: activeColor,
                                activePillBg: activePillBg,
                                idleColor: idleColor,
                                onTap: () => _select(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabSlot extends StatefulWidget {
  const _NavTabSlot({
    required this.item,
    required this.selected,
    required this.reducedMotion,
    required this.activeColor,
    required this.activePillBg,
    required this.idleColor,
    required this.onTap,
  });

  final LucianNotchedNavItem item;
  final bool selected;
  final bool reducedMotion;
  final Color activeColor;
  final Color activePillBg;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  State<_NavTabSlot> createState() => _NavTabSlotState();
}

class _NavTabSlotState extends State<_NavTabSlot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final duration = widget.reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 200);
    final badgeText = widget.item.badgeCount > 99 ? '99+' : '${widget.item.badgeCount}';
    final semanticLabel = widget.item.badgeCount > 0
        ? (l10n?.navTabBadgeSemantic(widget.item.label, badgeText) ?? '${widget.item.label}, $badgeText mới')
        : widget.item.label;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.item.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (_pressed != v) setState(() => _pressed = v);
            },
            splashColor: widget.activeColor.withValues(alpha: 0.10),
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedScale(
              duration: widget.reducedMotion ? AppDurations.reducedMotion : AppDurations.press,
              scale: _pressed ? 0.94 : 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.tabBarMinHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 5, 2, 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            width: widget.selected ? 42 : 34,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: widget.selected ? widget.activePillBg : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              widget.selected ? widget.item.selectedIcon : widget.item.icon,
                              size: 22,
                              color: widget.selected ? widget.activeColor : widget.idleColor,
                            ),
                          ),
                          if (widget.item.badgeCount > 0)
                            Positioned(
                              right: -5,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppPalette.badgeRed,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: theme.brightness == Brightness.dark
                                        ? AppPalette.darkBackground
                                        : Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  badgeText,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  textScaler: TextScaler.noScaling,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      AnimatedDefaultTextStyle(
                        duration: duration,
                        style:
                            theme.textTheme.labelSmall?.copyWith(
                              fontSize: 11.5,
                              height: 1.18,
                              fontWeight: widget.selected ? FontWeight.w800 : FontWeight.w600,
                              color: widget.selected ? widget.activeColor : widget.idleColor,
                            ) ??
                            TextStyle(color: widget.activeColor, fontSize: 11.5),
                        child: Text(
                          widget.item.label,
                          textAlign: TextAlign.center,
                          maxLines: textScale >= 1.35 ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrevNavIntent extends Intent {
  const _PrevNavIntent();
}

class _NextNavIntent extends Intent {
  const _NextNavIntent();
}
