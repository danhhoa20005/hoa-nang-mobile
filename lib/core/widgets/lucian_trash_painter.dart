// Lucian UX/UI Prompt #436 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#436

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Huy hiệu 60×60 bo 18dp của Lucian #436 (vẽ thùng rác bật nắp & tờ giấy rơi vào khi xóa).
class LucianDialogBadge extends StatelessWidget {
  const LucianDialogBadge({
    super.key,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.surfaceColor,
    required this.destructive,
    required this.icon,
    required this.animation,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final Color surfaceColor;
  final bool destructive;
  final IconData icon;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = reducedMotion ? 1.0 : animation.value;
          // Keyframe u436-tile: 74%->80% (+2dp), 80%->90% (-1dp), 90%->100% (0dp).
          double tileDy = 0;
          if (!reducedMotion) {
            if (t > 0.74 && t <= 0.80) {
              tileDy = 2.0 * ((t - 0.74) / 0.06);
            } else if (t > 0.80 && t <= 0.90) {
              tileDy = 2.0 - 3.0 * ((t - 0.80) / 0.10);
            } else if (t > 0.90) {
              tileDy = -1.0 * (1.0 - (t - 0.90) / 0.10);
            }
          }
          return Transform.translate(
            offset: Offset(0, tileDy),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(18)),
              alignment: Alignment.center,
              child: destructive
                  ? CustomPaint(
                      size: const Size.square(38),
                      painter: _LucianTrashPainter(progress: t, color: foregroundColor, fill: surfaceColor),
                    )
                  : Icon(icon, size: 30, color: foregroundColor),
            ),
          );
        },
      ),
    );
  }
}

class _LucianTrashPainter extends CustomPainter {
  const _LucianTrashPainter({required this.progress, required this.color, required this.fill});

  final double progress;
  final Color color;
  final Color fill;

  static double _lerpStep(double t, List<(double, double)> keys) {
    if (t <= keys.first.$1) return keys.first.$2;
    for (var i = 1; i < keys.length; i++) {
      if (t <= keys[i].$1) {
        final span = keys[i].$1 - keys[i - 1].$1;
        final local = span == 0 ? 1.0 : ((t - keys[i - 1].$1) / span).clamp(0.0, 1.0);
        return keys[i - 1].$2 + (keys[i].$2 - keys[i - 1].$2) * Curves.easeInOut.transform(local);
      }
    }
    return keys.last.$2;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32.0;
    canvas.save();
    canvas.scale(s, s);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 1. Tài liệu rơi vào miệng thùng rác (keyframes u436-doc).
    if (progress > 0.14 && progress < 0.72) {
      final docOpacity = _lerpStep(progress, const [(0.14, 0), (0.26, 1), (0.60, 1), (0.72, 0)]).clamp(0.0, 1.0);
      final docDy = _lerpStep(progress, const [(0.14, -14), (0.26, -12), (0.52, 9), (0.60, 14)]);
      final docDeg = _lerpStep(progress, const [(0.14, -8), (0.26, -4), (0.52, 0)]);
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(-10, -20, 52, 30.5));
      canvas.translate(16.5, 2.5 + docDy);
      canvas.rotate(docDeg * math.pi / 180);
      canvas.translate(-16.5, -2.5);

      final docPath = Path()
        ..moveTo(12.5, -1.5)
        ..lineTo(17.5, -1.5)
        ..lineTo(20.5, 1.5)
        ..lineTo(20.5, 9.5)
        ..lineTo(12.5, 9.5)
        ..close();
      canvas.drawPath(docPath, Paint()..color = fill.withValues(alpha: docOpacity));
      canvas.drawPath(
        docPath,
        Paint()
          ..color = color.withValues(alpha: docOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      );
      final linePaint = Paint()
        ..color = color.withValues(alpha: docOpacity)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(14.5, 3.5), const Offset(18, 3.5), linePaint);
      canvas.drawLine(const Offset(14.5, 6), const Offset(18, 6), linePaint);
      canvas.restore();
    }

    // 2. Nắp thùng rác xoay quanh bản lề (6, 9.5) — keyframes u436-lid.
    final lidDeg = _lerpStep(progress, const [(0.0, 0), (0.22, -38), (0.58, -38), (0.74, 7), (0.86, 0)]);
    canvas.save();
    canvas.translate(6, 9.5);
    canvas.rotate(lidDeg * math.pi / 180);
    canvas.translate(-6, -9.5);
    canvas.drawLine(const Offset(5.5, 9.5), const Offset(26.5, 9.5), stroke);
    final handle = Path()
      ..moveTo(12.5, 9)
      ..lineTo(12.5, 7)
      ..arcToPoint(const Offset(14, 5.5), radius: const Radius.circular(1.5))
      ..lineTo(18, 5.5)
      ..arcToPoint(const Offset(19.5, 7), radius: const Radius.circular(1.5))
      ..lineTo(19.5, 9);
    canvas.drawPath(handle, stroke);
    canvas.restore();

    // 3. Thân thùng rác co giãn nhẹ khi nắp đóng sập — keyframes u436-bd.
    final sx = _lerpStep(progress, const [(0.0, 1), (0.72, 1), (0.80, 1.07), (0.90, 0.97), (1.0, 1)]);
    final sy = _lerpStep(progress, const [(0.0, 1), (0.72, 1), (0.80, 0.90), (0.90, 1.04), (1.0, 1)]);
    canvas.save();
    canvas.translate(16, 27);
    canvas.scale(sx, sy);
    canvas.translate(-16, -27);
    final body = Path()
      ..moveTo(8, 10.5)
      ..lineTo(9.3, 25.1)
      ..arcToPoint(const Offset(11.7, 27.3), radius: const Radius.circular(2.4), clockwise: false)
      ..lineTo(20.3, 27.3)
      ..arcToPoint(const Offset(22.7, 25.1), radius: const Radius.circular(2.4), clockwise: false)
      ..lineTo(24, 10.5);
    canvas.drawPath(body, stroke);
    canvas.drawLine(const Offset(13.5, 15), const Offset(13.5, 22.5), stroke);
    canvas.drawLine(const Offset(18.5, 15), const Offset(18.5, 22.5), stroke);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LucianTrashPainter old) =>
      old.progress != progress || old.color != color || old.fill != fill;
}
