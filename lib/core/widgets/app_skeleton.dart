// Lucian UX/UI Prompt #439 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#439
// Lucian UX/UI Prompt #079 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#079

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Khung xương (skeleton) quét ánh sáng chéo 100° đồng pha toàn trang theo Lucian #439 & #079:
/// - Mọi [AppSkeleton] cùng hiển thị trên màn hình tự đồng bộ pha theo đồng hồ `1250ms`
///   (`Curves.easeInOut`), tạo một nhịp sáng thống nhất thay vì nhiều sóng lệch pha xung đột nhau.
/// - PERFORMANCE: dùng một [AnimationController] cục bộ gắn `TickerMode` (tự tạm dừng ở tab ẩn
///   trong `IndexedStack`), cô lập trong [RepaintBoundary] và tắt hoàn toàn khi bật Reduced Motion.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.lines = 3, this.showAvatar = true, this.itemCount = 3});

  static const Duration shimmerDuration = Duration(milliseconds: 1250);

  final int lines;
  final bool showAvatar;
  final int itemCount;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Khởi tạo pha theo chu kỳ chung `1250ms` để nhiều skeleton trên cùng trang quét đồng bộ 1 nhịp.
  static double _syncedInitialPhase() {
    final periodMs = AppSkeleton.shimmerDuration.inMilliseconds;
    return (DateTime.now().millisecondsSinceEpoch % periodMs) / periodMs;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppSkeleton.shimmerDuration, value: _syncedInitialPhase());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller
        ..value = _syncedInitialPhase()
        ..repeat();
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
    // Lucian #439 sheen tokens: light rgba(255,255,255,.75), dark rgba(255,255,255,.07).
    final sheen = isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.75);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final sweep = reducedMotion ? 0.5 : Curves.easeInOut.transform(_controller.value);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                widget.itemCount,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: index == widget.itemCount - 1 ? 0 : AppSpacing.sm),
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

  static final BorderRadius _boneRadius = BorderRadius.circular(7);
  static final BorderRadius _avatarRadius = BorderRadius.circular(14);

  final Color baseColor;
  final Color sheenColor;
  final double sweep;
  final bool reducedMotion;
  final int lines;
  final bool showAvatar;

  BoxDecoration _boneDecoration(BorderRadius radius) {
    if (reducedMotion) return BoxDecoration(color: baseColor, borderRadius: radius);
    final pos = -1.25 + sweep * 2.5;
    return BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment(pos - 0.55, -0.18),
        end: Alignment(pos + 0.55, 0.18),
        colors: [baseColor, sheenColor, baseColor],
        stops: const [0.0, 0.5, 1.0],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    final boneDeco = _boneDecoration(_boneRadius);
    Widget bar(double widthFactor, {required bool isLast}) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        margin: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xs),
        decoration: boneDeco,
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
            Container(width: AppSizes.avatarMd, height: AppSizes.avatarMd, decoration: _boneDecoration(_avatarRadius)),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                lines,
                (i) => bar(i == 0 ? 0.58 : (i.isEven ? 0.82 : 0.94), isLast: i == lines - 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
