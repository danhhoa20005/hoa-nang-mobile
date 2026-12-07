// Lucian UX/UI Prompt #093 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#093

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Hiệu ứng bùng hạt 8 tia & vòng sóng ăn mừng chuẩn **Lucian #093**
/// (`Celebration when every task is done`): kích hoạt đúng 1 nhịp hữu hạn (`520ms` / `900ms`)
/// khi `active` chuyển từ `false → true`, hoàn toàn không ảnh hưởng bố cục và tuân thủ giảm chuyển động.
class LucianCelebrationBurst extends StatefulWidget {
  const LucianCelebrationBurst({
    super.key,
    required this.active,
    required this.child,
    this.radius = 24,
    this.celebrationRing = false,
  });

  final bool active;
  final Widget child;
  final double radius;
  final bool celebrationRing;

  @override
  State<LucianCelebrationBurst> createState() => _LucianCelebrationBurstState();
}

class _LucianCelebrationBurstState extends State<LucianCelebrationBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _colors = <Color>[
    AppPalette.featherGreen,
    AppPalette.sproutLime,
    AppPalette.beeGold,
    AppPalette.macawBlue,
    AppPalette.orange,
    AppPalette.purple,
    AppPalette.cardinalRed,
    AppPalette.featherGreen,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: (widget.celebrationRing ? AppDurations.celebration : AppDurations.springSlow),
    );
  }

  @override
  void didUpdateWidget(covariant LucianCelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active && !MediaQuery.disableAnimationsOf(context)) {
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
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) {
                  if (!_controller.isAnimating) return const SizedBox.shrink();
                  return CustomPaint(
                    painter: _BurstPainter(
                      progress: _controller.value,
                      radius: widget.radius,
                      celebrationRing: widget.celebrationRing,
                      colors: _colors,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter({
    required this.progress,
    required this.radius,
    required this.celebrationRing,
    required this.colors,
  });

  final double progress;
  final double radius;
  final bool celebrationRing;
  final List<Color> colors;

  static const Curve _dotCurve = Cubic(0.2, 0.7, 0.3, 1.0);
  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final t = _dotCurve.transform(progress.clamp(0.0, 1.0));

    if (celebrationRing) {
      final ringT = _ease.transform(progress.clamp(0.0, 1.0));
      final ringPaint = Paint()
        ..color = AppPalette.featherGreen.withValues(alpha: (1.0 - ringT) * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1.0 - ringT * 0.6);
      canvas.drawCircle(center, (size.shortestSide * 0.45) + ringT * 18, ringPaint);
    }

    final dotCount = colors.length;
    final dotRadius = (3.2 * (1.0 - t)).clamp(0.0, 3.2);
    if (dotRadius <= 0.1) return;

    for (var i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * math.pi * 2 + 0.3;
      final dist = radius * t * (i.isEven ? 1.0 : 0.82);
      final pos = Offset(center.dx + math.cos(angle) * dist, center.dy + math.sin(angle) * dist);
      final paint = Paint()..color = colors[i].withValues(alpha: (1.0 - t * 0.85).clamp(0.0, 1.0));
      canvas.drawCircle(pos, dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Vòng tròn tiến độ mượt cho `LucianChecklistCard` (#014).
class LucianProgressRingPainter extends CustomPainter {
  const LucianProgressRingPainter({required this.progress, required this.trackColor, required this.fillColor});

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 6) / 2;
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, stroke(trackColor));
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        stroke(fillColor),
      );
    }
  }

  @override
  bool shouldRepaint(LucianProgressRingPainter old) =>
      old.progress != progress || old.trackColor != trackColor || old.fillColor != fillColor;
}
