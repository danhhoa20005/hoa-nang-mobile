// Lucian UX/UI Prompt #447 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#447

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Công tắc chuyển giao diện Ngày – Đêm vẽ bầu trời theo Lucian #447:
/// bầu trời xanh mây trắng chuyển dần sang đêm sao lấp lánh, mặt trời vàng cuộn tròn 200°
/// sang phải biến thành mặt trăng bạc có miệng hố. Hoàn toàn hữu hạn (an toàn `pumpAndSettle`)
/// và tuân thủ Reduced Motion + TalkBack switch semantics.
class LucianDayNightToggle extends StatefulWidget {
  const LucianDayNightToggle({
    super.key,
    required this.isDark,
    required this.onChanged,
    required this.semanticLabel,
    this.width = 76,
    this.height = 34,
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;
  final double width;
  final double height;

  @override
  State<LucianDayNightToggle> createState() => _LucianDayNightToggleState();
}

class _LucianDayNightToggleState extends State<LucianDayNightToggle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.morph, value: widget.isDark ? 1.0 : 0.0);
    _t = CurvedAnimation(parent: _controller, curve: const Cubic(0.34, 1.18, 0.48, 1.0));
  }

  @override
  void didUpdateWidget(covariant LucianDayNightToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDark == oldWidget.isDark) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.isDark ? 1.0 : 0.0;
    } else if (widget.isDark) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    AppHaptics.selection();
    widget.onChanged(!widget.isDark);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      toggled: widget.isDark,
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          _toggle();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: AnimatedScale(
            scale: (!reducedMotion && _pressed) ? 0.94 : 1.0,
            duration: reducedMotion ? Duration.zero : AppDurations.release,
            curve: Curves.easeOutCubic,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _t,
                builder: (context, _) {
                  return SizedBox(
                    width: widget.width,
                    height: widget.height,
                    child: CustomPaint(painter: _LucianDayNightPainter(progress: _t.value)),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LucianDayNightPainter extends CustomPainter {
  const _LucianDayNightPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final springT = progress;
    final w = size.width;
    final h = size.height;
    final r = h / 2;
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. Nền trời ngày (#3E97EC → #86C8FF) và trời đêm (#151840 → #2C3170) theo Lucian #447
    final dayPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3E97EC), Color(0xFF86C8FF)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, dayPaint);

    if (t > 0.01) {
      final nightPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF151840).withValues(alpha: t),
            const Color(0xFF2C3170).withValues(alpha: t),
          ],
        ).createShader(Offset.zero & size);
      canvas.drawRect(Offset.zero & size, nightPaint);
    }

    // 2. Tâm mặt trời / mặt trăng cuộn ngang
    final pad = h * 0.095;
    final knobR = (h - pad * 2) / 2;
    final travel = w - h;
    final cx = pad + knobR + travel * springT;
    final cy = h / 2;

    // 3. Ba vòng hào quang đồng tâm mờ nhẹ theo Lucian #447
    final haloRadii = [knobR * 1.55, knobR * 2.1, knobR * 2.7];
    final haloAlphas = [0.13, 0.09, 0.055];
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(cx, cy), haloRadii[i], Paint()..color = Colors.white.withValues(alpha: haloAlphas[i]));
    }

    // 4. Cụm mây ngày chìm dần xuống khi chuyển sang đêm
    if (t < 0.98) {
      final cloudShiftY = h * 0.85 * t;
      final cloudAlpha = (1.0 - t).clamp(0.0, 1.0);
      final backCloud = Paint()..color = const Color(0xFFCFE7FF).withValues(alpha: cloudAlpha);
      final frontCloud = Paint()..color = Colors.white.withValues(alpha: cloudAlpha);

      canvas.save();
      canvas.translate(0, cloudShiftY);
      canvas.drawCircle(Offset(w * 0.56, h * 0.88), h * 0.28, backCloud);
      canvas.drawCircle(Offset(w * 0.74, h * 0.74), h * 0.30, backCloud);
      canvas.drawCircle(Offset(w * 0.92, h * 0.80), h * 0.28, backCloud);

      canvas.drawCircle(Offset(w * 0.50, h * 1.02), h * 0.25, frontCloud);
      canvas.drawCircle(Offset(w * 0.68, h * 0.95), h * 0.28, frontCloud);
      canvas.drawCircle(Offset(w * 0.86, h * 0.92), h * 0.29, frontCloud);
      canvas.restore();
    }

    // 5. Sao đêm rơi nhẹ từ trên xuống theo Lucian #447
    if (t > 0.05) {
      final starAlpha = ((t - 0.1) / 0.9).clamp(0.0, 1.0);
      final starShiftY = -h * 0.45 * (1.0 - t);
      final starPaint = Paint()..color = Colors.white.withValues(alpha: starAlpha);
      canvas.save();
      canvas.translate(0, starShiftY);
      _drawSparkle(canvas: canvas, center: Offset(w * 0.18, h * 0.28), radius: h * 0.12, paint: starPaint);
      _drawSparkle(canvas: canvas, center: Offset(w * 0.38, h * 0.22), radius: h * 0.09, paint: starPaint);
      _drawSparkle(canvas: canvas, center: Offset(w * 0.28, h * 0.62), radius: h * 0.10, paint: starPaint);
      canvas.drawCircle(Offset(w * 0.12, h * 0.56), h * 0.032, starPaint);
      canvas.drawCircle(Offset(w * 0.46, h * 0.72), h * 0.028, starPaint);
      canvas.drawCircle(Offset(w * 0.50, h * 0.36), h * 0.03, starPaint);
      canvas.restore();
    }

    // 6. Núm mặt trời vàng → xoay 200° hóa mặt trăng bạc có miệng hố
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(200 * math.pi / 180.0 * t);

    final knobRect = Rect.fromCircle(center: Offset.zero, radius: knobR);
    final sunPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.4),
        radius: 0.95,
        colors: [Color(0xFFFFE27A), Color(0xFFFFC21F), Color(0xFFF2A900)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(knobRect);
    canvas.drawCircle(Offset.zero, knobR, sunPaint);

    if (t > 0.05) {
      final moonAlpha = ((t - 0.08) / 0.82).clamp(0.0, 1.0);
      final moonPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 0.95,
          colors: [
            const Color(0xFFF4F3FA).withValues(alpha: moonAlpha),
            const Color(0xFFD6D3E6).withValues(alpha: moonAlpha),
            const Color(0xFFB9B5CF).withValues(alpha: moonAlpha),
          ],
          stops: const [0.0, 0.65, 1.0],
        ).createShader(knobRect);
      canvas.drawCircle(Offset.zero, knobR, moonPaint);

      final craterScale = ((t - 0.25) / 0.75).clamp(0.0, 1.0);
      if (craterScale > 0.01) {
        final craterPaint = Paint()..color = const Color(0xFFA9A4C4).withValues(alpha: craterScale);
        canvas.drawCircle(Offset(-knobR * 0.28, -knobR * 0.22), knobR * 0.21 * craterScale, craterPaint);
        canvas.drawCircle(Offset(knobR * 0.29, knobR * 0.24), knobR * 0.25 * craterScale, craterPaint);
        canvas.drawCircle(Offset(knobR * 0.26, -knobR * 0.40), knobR * 0.12 * craterScale, craterPaint);
      }
    }
    canvas.restore();

    // Viền trong dịu giống Lucian #447
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.black.withValues(alpha: 0.12),
    );
    canvas.restore();
  }

  void _drawSparkle({required Canvas canvas, required Offset center, required double radius, required Paint paint}) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LucianDayNightPainter old) => old.progress != progress;
}
