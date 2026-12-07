// Lucian UX/UI Prompt #440 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#440
// Lucian UX/UI Prompt #090 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#090

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Chuyển động trạng thái rỗng nổi nhẹ & lấp lánh 3 ngôi sao chuẩn **Lucian #440**
/// (`First-run empty state`): hữu hạn (`900ms`) để không treo `pumpAndSettle`, tự tắt khi bật giảm chuyển động.
class LucianEmptyFloatMotion extends StatefulWidget {
  const LucianEmptyFloatMotion({super.key, required this.child});

  final Widget child;

  @override
  State<LucianEmptyFloatMotion> createState() => _LucianEmptyFloatMotionState();
}

class _LucianEmptyFloatMotionState extends State<LucianEmptyFloatMotion> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _float;
  late final Animation<double> _sparkle;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.celebration);
    _float = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 10, end: -6).chain(CurveTween(curve: const Cubic(0.3, 1.4, 0.5, 1.0))),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -6, end: 0).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
    ]).animate(_controller);
    _sparkle = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.9, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final s = _sparkle.value;
        final opacity = (_controller.value * 1.4).clamp(0.0, 1.0);
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 4,
              right: 2,
              child: _SparkleDot(progress: s, color: AppPalette.beeGold, size: 8),
            ),
            Positioned(
              top: 22,
              left: 0,
              child: _SparkleDot(progress: (s * 1.15 - 0.1).clamp(0.0, 1.0), color: AppPalette.featherGreen, size: 6),
            ),
            Positioned(
              bottom: 14,
              right: 6,
              child: _SparkleDot(progress: (s * 1.2 - 0.2).clamp(0.0, 1.0), color: AppPalette.macawBlue, size: 5),
            ),
            if (_controller.isCompleted)
              child!
            else
              FadeTransition(
                opacity: AlwaysStoppedAnimation<double>(opacity),
                child: Transform.translate(offset: Offset(0, _float.value), child: child),
              ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _SparkleDot extends StatelessWidget {
  const _SparkleDot({required this.progress, required this.color, required this.size});

  final double progress;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = 0.55 + 0.45 * math.sin(progress * math.pi);
    final opacity = (0.35 + 0.65 * progress).clamp(0.0, 1.0);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color.withValues(alpha: opacity),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chuyển động trạng thái lỗi kèm nhịp rung kết nối lại chuẩn **Lucian #090**
/// (`Error widget that plugs back in`): nảy nhẹ khi xuất hiện (`550ms spring`) và rung hồi đáp khi bấm Thử lại.
class LucianErrorPlugMotion extends StatefulWidget {
  const LucianErrorPlugMotion({super.key, required this.child, this.pulseCount = 0});

  final Widget child;
  final int pulseCount;

  @override
  State<LucianErrorPlugMotion> createState() => _LucianErrorPlugMotionState();
}

class _LucianErrorPlugMotionState extends State<LucianErrorPlugMotion> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.morph);
    _scale = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: const Cubic(0.34, 1.45, 0.64, 1.0)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant LucianErrorPlugMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulseCount != widget.pulseCount && !MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || _controller.isCompleted) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isCompleted) return child!;
        final t = _controller.value;
        final wobble = widget.pulseCount > 0 ? math.sin(t * math.pi * 4) * (1 - t) * 5.0 : 0.0;
        final matrix = Matrix4.translationValues(wobble, 0, 0)
          ..multiply(Matrix4.diagonal3Values(_scale.value, _scale.value, 1.0));
        return FadeTransition(
          opacity: AlwaysStoppedAnimation<double>((t * 1.5).clamp(0.0, 1.0)),
          child: Transform(transform: matrix, alignment: Alignment.center, child: child),
        );
      },
      child: widget.child,
    );
  }
}
