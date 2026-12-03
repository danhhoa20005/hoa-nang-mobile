// Lucian UX/UI Prompt #439 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#439

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Khung xương (skeleton) quét ánh sáng chéo 100° theo Lucian #439, giữ bố cục ổn định.
///
/// PERFORMANCE: một AnimationController duy nhất cô lập trong [RepaintBoundary];
/// tắt chuyển động khi hệ điều hành bật Reduced Motion (`MediaQuery.disableAnimations`).
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.lines = 3, this.showAvatar = true, this.itemCount = 3});

  final int lines;
  final bool showAvatar;
  final int itemCount;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1250));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final base = theme.colorScheme.surfaceContainerHighest;
    final sheen = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.72);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final sweep = reducedMotion ? 0.5 : _controller.value;
            return Column(
              children: List.generate(
                widget.itemCount,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _SkeletonCard(
                    baseColor: base,
                    sheenColor: sheen,
                    sweep: sweep,
                    reducedMotion: reducedMotion,
                    lines: widget.lines,
                    showAvatar: widget.showAvatar,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({
    required this.baseColor,
    required this.sheenColor,
    required this.sweep,
    required this.reducedMotion,
    required this.lines,
    required this.showAvatar,
  });

  final Color baseColor;
  final Color sheenColor;
  final double sweep;
  final bool reducedMotion;
  final int lines;
  final bool showAvatar;

  BoxDecoration _boneDecoration(BorderRadius radius) {
    if (reducedMotion) return BoxDecoration(color: baseColor, borderRadius: radius);
    final pos = -1.2 + sweep * 2.4;
    return BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment(pos - 0.55, -0.2),
        end: Alignment(pos + 0.55, 0.2),
        colors: [baseColor, sheenColor, baseColor],
        stops: const [0.0, 0.5, 1.0],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    Widget bar(double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        decoration: _boneDecoration(BorderRadius.circular(7)),
      ),
    );

    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [BoxShadow(color: tactile.secondaryDepth, offset: const Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAvatar) ...[
            Container(
              width: AppSizes.avatarMd,
              height: AppSizes.avatarMd,
              decoration: _boneDecoration(BorderRadius.circular(14)),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(lines, (i) => bar(i == 0 ? 0.58 : (i.isEven ? 0.82 : 0.94))),
            ),
          ),
        ],
      ),
    );
  }
}
