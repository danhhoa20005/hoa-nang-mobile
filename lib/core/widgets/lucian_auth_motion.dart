// Lucian UX/UI Prompt #062 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#062
// Lucian UX/UI Prompt #403 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#403
// Lucian UX/UI Prompt #434 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#434

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Khung lắc đầu báo lỗi theo Lucian #062 (`500ms cubic-bezier(.36,.07,.19,.97)`,
/// dịch ngang `-9 → +8 → -6 → +4 → -2 → 0` kèm nghiêng nhẹ `-0.6° → +0.5° → 0`).
/// Tăng [shakeTrigger] để phát hiệu ứng một lần; tự tắt khi bật Reduced Motion.
class LucianErrorShake extends StatefulWidget {
  const LucianErrorShake({super.key, required this.shakeTrigger, required this.child});

  final int shakeTrigger;
  final Widget child;

  @override
  State<LucianErrorShake> createState() => _LucianErrorShakeState();
}

class _LucianErrorShakeState extends State<LucianErrorShake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _dx;
  late final Animation<double> _rot;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    const curve = Cubic(0.36, 0.07, 0.19, 0.97);
    final curved = CurvedAnimation(parent: _controller, curve: curve);
    _dx = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -9.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -9.0, end: 8.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 4.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: -2.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 0.0), weight: 25),
    ]).animate(curved);
    _rot = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.0105), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -0.0105, end: 0.0087), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.0087, end: 0.0), weight: 70),
    ]).animate(curved);
  }

  @override
  void didUpdateWidget(covariant LucianErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (!_controller.isAnimating) return child!;
        return Transform.translate(
          offset: Offset(_dx.value, 0),
          child: Transform.rotate(angle: _rot.value, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Biểu tượng mắt chớp mở mượt kiểu Lucian #403 / #062 cho ô mật khẩu:
/// mí mắt mở dọc (`scaleY 0.12 → 1.0`, `420ms` spring) kèm hàng mi trượt lên khi hiện mật khẩu.
class LucianBlinkingEye extends StatefulWidget {
  const LucianBlinkingEye({super.key, required this.revealed, required this.color, this.size = 22});

  final bool revealed;
  final Color color;
  final double size;

  @override
  State<LucianBlinkingEye> createState() => _LucianBlinkingEyeState();
}

class _LucianBlinkingEyeState extends State<LucianBlinkingEye> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _open;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: widget.revealed ? 1.0 : 0.0,
    );
    _open = CurvedAnimation(parent: _controller, curve: const Cubic(0.34, 1.35, 0.5, 1.0));
  }

  @override
  void didUpdateWidget(covariant LucianBlinkingEye oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revealed == oldWidget.revealed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.revealed ? 1.0 : 0.0;
    } else if (widget.revealed) {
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

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _open,
        builder: (context, _) {
          return CustomPaint(
            size: Size.square(widget.size),
            painter: _LucianEyePainter(progress: _open.value, color: widget.color),
          );
        },
      ),
    );
  }
}

class _LucianEyePainter extends CustomPainter {
  const _LucianEyePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 20.0;
    final p = progress.clamp(0.0, 1.25);
    final openAlpha = progress.clamp(0.0, 1.0);
    final closedAlpha = (1.0 - openAlpha).clamp(0.0, 1.0);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Nhóm mí mắt & đồng tử (scaleY từ 0.12 khi nhắm lên 1.0 khi mở)
    if (openAlpha > 0.04) {
      canvas.save();
      canvas.translate(10 * s, 10 * s);
      canvas.scale(1.0, (0.12 + 0.88 * p).clamp(0.12, 1.15));
      canvas.translate(-10 * s, -10 * s);

      final eyePath = Path()
        ..moveTo(2 * s, 10 * s)
        ..cubicTo(4.2 * s, 5.4 * s, 7.2 * s, 4.8 * s, 10 * s, 4.8 * s)
        ..cubicTo(12.8 * s, 4.8 * s, 15.8 * s, 5.4 * s, 18 * s, 10 * s)
        ..cubicTo(15.8 * s, 14.6 * s, 12.8 * s, 15.2 * s, 10 * s, 15.2 * s)
        ..cubicTo(7.2 * s, 15.2 * s, 4.2 * s, 14.6 * s, 2 * s, 10 * s)
        ..close();
      canvas.drawPath(eyePath, stroke..color = color.withValues(alpha: openAlpha));
      canvas.drawCircle(Offset(10 * s, 10 * s), 2.4 * s, stroke..color = color.withValues(alpha: openAlpha));
      canvas.restore();
    }

    // Nhóm mi nhắm cong xuống + 3 lông mi nhỏ kiểu Lucian #403
    if (closedAlpha > 0.04) {
      final lashPaint = Paint()
        ..color = color.withValues(alpha: closedAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.save();
      canvas.translate(0, -3 * s * openAlpha);
      final lidArc = Path()
        ..moveTo(3 * s, 10.2 * s)
        ..quadraticBezierTo(10 * s, 15.6 * s, 17 * s, 10.2 * s);
      canvas.drawPath(lidArc, lashPaint);
      canvas.drawLine(Offset(6.2 * s, 12.6 * s), Offset(5.1 * s, 14.5 * s), lashPaint);
      canvas.drawLine(Offset(10 * s, 13.4 * s), Offset(10 * s, 15.6 * s), lashPaint);
      canvas.drawLine(Offset(13.8 * s, 12.6 * s), Offset(14.9 * s, 14.5 * s), lashPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LucianEyePainter old) => old.progress != progress || old.color != color;
}

/// Hào quang focus & trạng thái lỗi dịu kiểu Lucian #434 (`0 0 0 5px accent-soft`, `280ms`).
class LucianFocusHalo extends StatelessWidget {
  const LucianFocusHalo({super.key, required this.focused, required this.hasError, required this.child});

  final bool focused;
  final bool hasError;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final accent = theme.brightness == Brightness.dark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final haloColor = hasError
        ? theme.colorScheme.error.withValues(alpha: 0.16)
        : (focused ? accent.withValues(alpha: 0.16) : Colors.transparent);

    return AnimatedContainer(
      duration: reducedMotion ? AppDurations.reducedMotion : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: AppRadius.buttonRadius,
        boxShadow: (focused || hasError) ? [BoxShadow(color: haloColor, spreadRadius: 3.5)] : const [],
      ),
      child: child,
    );
  }
}

/// Hàm tiện ích chuyển đổi độ sang radian cho các painter góc xoay.
double lucianDegToRad(double deg) => deg * math.pi / 180.0;
