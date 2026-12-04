// Lucian UX/UI Prompt #074 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#074

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/gen/pure_l10n.dart';
import '../assets/app_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Nút chuông thông báo rung lắc + huy hiệu số nảy đàn hồi theo Lucian #074:
/// chuông lắc quanh đỉnh (`transform-origin: 50% 15%`, `+18° → -16° → +12° → -8° → +4° → 0°`, `900ms`)
/// khi có thông báo chưa đọc hoặc khi số chưa đọc tăng, kèm huy hiệu đếm nảy `1.0 → 1.45 → 1.0`.
class LucianBellButton extends StatefulWidget {
  const LucianBellButton({
    super.key,
    required this.unreadCount,
    required this.tooltip,
    required this.semanticLabel,
    required this.onTap,
  });

  final int unreadCount;
  final String tooltip;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<LucianBellButton> createState() => _LucianBellButtonState();
}

class _LucianBellButtonState extends State<LucianBellButton> with TickerProviderStateMixin {
  late final AnimationController _ringController;
  late final AnimationController _badgeController;
  late final Animation<double> _ringAngle;
  late final Animation<double> _badgePop;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _ringAngle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 18.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 18.0, end: -16.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -16.0, end: 12.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -8.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 4.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOutCubic));

    _badgeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _badgePop = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.42).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 48),
      TweenSequenceItem(
        tween: Tween(begin: 1.42, end: 1.0).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 52,
      ),
    ]).animate(_badgeController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.unreadCount > 0 && !MediaQuery.disableAnimationsOf(context)) {
      _ringController.forward();
      _badgeController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant LucianBellButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unreadCount > oldWidget.unreadCount && !MediaQuery.disableAnimationsOf(context)) {
      _ringController.forward(from: 0.0);
      _badgeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final badgeText = widget.unreadCount > 99 ? '99+' : '${widget.unreadCount}';
    final effectiveSemanticLabel = widget.unreadCount > 0 && !widget.semanticLabel.contains(badgeText)
        ? PureL10n.pCoreNavTabBadge(widget.semanticLabel, badgeText)
        : widget.semanticLabel;
    final circleBg = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;

    return Semantics(
      button: true,
      label: effectiveSemanticLabel,
      child: AppPressScale(
        onTap: widget.onTap,
        pressedScale: 0.92,
        child: Tooltip(
          message: widget.tooltip,
          child: InkResponse(
            onTap: widget.onTap,
            radius: 24,
            child: SizedBox(
              width: AppSizes.minTouch,
              height: AppSizes.minTouch,
              child: Center(
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: circleBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: tactile.outlineSubtle, width: 1.5),
                        ),
                        child: AnimatedBuilder(
                          animation: _ringController,
                          builder: (context, child) {
                            final rad = _ringAngle.value * math.pi / 180.0;
                            return Transform.rotate(angle: rad, alignment: const Alignment(0, -0.7), child: child);
                          },
                          child: Icon(Icons.notifications_none_rounded, size: 21, color: scheme.onSurface),
                        ),
                      ),
                      if (widget.unreadCount > 0)
                        Positioned(
                          right: -3,
                          top: -3,
                          child: AnimatedBuilder(
                            animation: _badgeController,
                            builder: (context, child) {
                              final scale = _badgeController.isAnimating ? _badgePop.value : 1.0;
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppPalette.badgeRed,
                                borderRadius: AppRadius.chip,
                                border: Border.all(color: theme.scaffoldBackgroundColor, width: 1.8),
                              ),
                              child: ExcludeSemantics(
                                child: Text(
                                  badgeText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                  textScaler: TextScaler.noScaling,
                                ),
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
      ),
    );
  }
}
