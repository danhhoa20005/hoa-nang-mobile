// Lucian UX/UI Prompt #435 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#435

import 'package:flutter/material.dart';

/// Huy hiệu tròn 24×24 chuẩn Lucian #435: pop lò xo 500ms + dấu kiểm tự vẽ nét 400ms.
class LucianToastBadge extends StatelessWidget {
  const LucianToastBadge({
    super.key,
    required this.accentColor,
    required this.surfaceColor,
    required this.staticIcon,
    required this.animation,
    required this.reducedMotion,
  });

  final Color accentColor;
  final Color surfaceColor;
  final IconData? staticIcon;
  final Animation<double> animation;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final effectiveReduced = reducedMotion || MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final popT = effectiveReduced
              ? 1.0
              : const Interval(0.12, 0.92, curve: Curves.easeOutBack).transform(animation.value);
          final drawT = effectiveReduced
              ? 1.0
              : const Interval(0.35, 1.0, curve: Curves.easeOut).transform(animation.value);
          return Transform.scale(
            scale: effectiveReduced ? 1.0 : (0.3 + 0.7 * popT).clamp(0.3, 1.15),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: staticIcon != null
                  ? Icon(staticIcon, size: 14, color: surfaceColor)
                  : CustomPaint(
                      size: const Size.square(14),
                      painter: _LucianCheckPainter(progress: drawT, color: surfaceColor),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _LucianCheckPainter extends CustomPainter {
  const _LucianCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final path = Path()
      ..moveTo(6 * s, 12.5 * s)
      ..lineTo(10 * s, 16.5 * s)
      ..lineTo(18 * s, 7.5 * s);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final extract = metrics.first.extractPath(0, metrics.first.length * progress.clamp(0.0, 1.0));
    canvas.drawPath(
      extract,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LucianCheckPainter old) => old.progress != progress || old.color != color;
}
