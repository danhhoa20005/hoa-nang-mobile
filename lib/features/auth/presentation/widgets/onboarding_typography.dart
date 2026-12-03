import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

export 'onboarding_pill_button.dart';

/// Hướng chùm tia sáng trang trí xung quanh tiêu đề nhãn dán Hoa Nắng.
enum StickerSparkleStyle {
  /// 3 tia nắng tỏa hướng lên trên (Splash & phía trên chữ "chơi").
  topThree,

  /// 2 tia lấp lánh nghiêng ra bên trái tiêu đề.
  flankLeft,

  /// 2 tia lấp lánh nghiêng ra bên phải tiêu đề.
  flankRight,
}

/// Chữ tiêu đề phong cách nhãn dán hoạt hình mầm non:
/// viền trắng dày bo tròn mịn + độ mập chữ cân đối + tô chuyển sắc 2 tông tươi sáng.
class StickerText extends StatelessWidget {
  const StickerText(
    this.text, {
    super.key,
    required this.color,
    this.topColor,
    this.fontSize = 35,
    this.strokeWidth = 10.5,
    this.letterSpacing = -0.4,
    this.lineHeight = 1.06,
  });

  final String text;
  final Color color;
  final Color? topColor;
  final double fontSize;
  final double strokeWidth;
  final double letterSpacing;
  final double lineHeight;

  @override
  Widget build(BuildContext context) {
    final lightTop = topColor ?? Color.lerp(color, Colors.white, 0.20)!;
    final baseStyle = TextStyle(
      fontFamily: 'Nunito',
      fontSize: fontSize,
      height: lineHeight,
      fontWeight: FontWeight.w800,
      letterSpacing: letterSpacing,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        // Lớp viền trắng dày bo tròn + bóng mềm ngoài nhãn dán (ExcludeSemantics để đọc 1 lần).
        ExcludeSemantics(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: baseStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = strokeWidth
                ..strokeJoin = StrokeJoin.round
                ..strokeCap = StrokeCap.round
                ..color = Colors.white,
              shadows: [
                Shadow(color: AppPalette.ink.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
          ),
        ),
        // Lớp viền chữ mỏng cùng màu giúp nét chữ mập tròn đầy đặn như chữ hoạt hình.
        ExcludeSemantics(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: baseStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4
                ..strokeJoin = StrokeJoin.round
                ..strokeCap = StrokeCap.round
                ..color = color,
            ),
          ),
        ),
        // Lớp tô màu chuyển sắc dọc tươi sáng cho chữ nổi khối tự nhiên.
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [lightTop, color],
          ).createShader(bounds),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: baseStyle.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

/// Dòng tiêu đề nhãn dán phối 2 màu trên cùng một hàng (ví dụ: `"Học mà"` xanh + `"chơi"` cam).
class StickerMixedLine extends StatelessWidget {
  const StickerMixedLine({
    super.key,
    required this.firstText,
    required this.firstColor,
    required this.secondText,
    required this.secondColor,
    this.firstTopColor,
    this.secondTopColor,
    this.fontSize = 36,
  });

  final String firstText;
  final Color firstColor;
  final String secondText;
  final Color secondColor;
  final Color? firstTopColor;
  final Color? secondTopColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 11,
      children: [
        StickerText(firstText, color: firstColor, topColor: firstTopColor, fontSize: fontSize),
        StickerText(secondText, color: secondColor, topColor: secondTopColor, fontSize: fontSize),
      ],
    );
  }
}

/// Đường gạch cong mềm màu cam nắng (có viền trắng nhãn dán) đặt dưới chữ `"Hoa Nắng"`.
class StickerSmileArc extends StatelessWidget {
  const StickerSmileArc({super.key, this.width = 118, this.height = 12});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: const CustomPaint(painter: _SmileArcPainter()),
      ),
    );
  }
}

class _SmileArcPainter extends CustomPainter {
  const _SmileArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.50, size.height * 0.14, size.width * 0.92, size.height * 0.72);
    final outline = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.2
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = const Color(0xFFFF9814)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(path, outline)
      ..drawPath(path, fill);
  }

  @override
  bool shouldRepaint(covariant _SmileArcPainter oldDelegate) => false;
}

/// Cụm tia nắng vàng / tia hồng lấp lánh trang trí phía trên hoặc hai bên tiêu đề nhãn dán.
class StickerSparkleRays extends StatelessWidget {
  const StickerSparkleRays({
    super.key,
    this.color = AppPalette.sun,
    this.style = StickerSparkleStyle.topThree,
    this.width = 56,
    this.height = 20,
  });

  final Color color;
  final StickerSparkleStyle style;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparkleRaysPainter(color: color, style: style),
        ),
      ),
    );
  }
}

class _SparkleRaysPainter extends CustomPainter {
  const _SparkleRaysPainter({required this.color, required this.style});

  final Color color;
  final StickerSparkleStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = Colors.white
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = color
      ..strokeWidth = 4.4
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final lines = switch (style) {
      StickerSparkleStyle.topThree => [
        (Offset(cx - 14, size.height - 2), Offset(cx - 20, 5)),
        (Offset(cx, size.height - 4), Offset(cx, 2)),
        (Offset(cx + 14, size.height - 2), Offset(cx + 20, 5)),
      ],
      StickerSparkleStyle.flankLeft => [
        (Offset(size.width - 4, size.height * 0.44), Offset(size.width * 0.22, size.height * 0.12)),
        (Offset(size.width - 6, size.height * 0.88), Offset(size.width * 0.16, size.height * 0.80)),
      ],
      StickerSparkleStyle.flankRight => [
        (Offset(4, size.height * 0.44), Offset(size.width * 0.78, size.height * 0.12)),
        (Offset(6, size.height * 0.88), Offset(size.width * 0.84, size.height * 0.80)),
      ],
    };

    for (final (a, b) in lines) {
      canvas.drawLine(a, b, outline);
    }
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleRaysPainter old) => old.color != color || old.style != style;
}
