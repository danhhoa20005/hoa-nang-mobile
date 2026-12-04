// Lucian UX/UI Prompt #008 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#008

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Nút sao chép biến hình thành dấu tích chuẩn **Lucian #008** (`Copy button that turns into a check`):
/// bấm để chép vào clipboard, biểu tượng 2 ô xếp xoay thu gọn và nét tích vẽ mượt trong `400ms`,
/// nền chuyển xanh lá Feather Green kèm nhãn xác nhận ngắn gọn, vùng chạm tối thiểu `48×48dp` chuẩn WCAG.
class LucianCopyButton extends StatefulWidget {
  const LucianCopyButton({
    super.key,
    required this.text,
    this.tooltip,
    this.copiedTooltip,
    this.onCopied,
    this.resetDelay = const Duration(milliseconds: 1800),
  });

  final String text;
  final String? tooltip;
  final String? copiedTooltip;
  final VoidCallback? onCopied;
  final Duration resetDelay;

  @override
  State<LucianCopyButton> createState() => _LucianCopyButtonState();
}

class _LucianCopyButtonState extends State<LucianCopyButton> with SingleTickerProviderStateMixin {
  late final AnimationController _checkController;
  bool _copied = false;
  bool _pressed = false;
  Timer? _resetTimer;

  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _checkController.dispose();
    super.dispose();
  }

  void _copy() {
    if (widget.text.isEmpty) return;
    AppHaptics.selection();
    unawaited(Clipboard.setData(ClipboardData(text: widget.text)).catchError((Object _) {}));
    _resetTimer?.cancel();
    setState(() => _copied = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _checkController.value = 1.0;
    } else {
      unawaited(_checkController.forward(from: 0));
    }
    widget.onCopied?.call();
    _resetTimer = Timer(widget.resetDelay, () {
      if (!mounted) return;
      setState(() => _copied = false);
      _checkController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final reduced = MediaQuery.disableAnimationsOf(context);

    final idleBg = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final idleFg = theme.colorScheme.onSurfaceVariant;
    final copiedBg = isDark ? AppPalette.darkBrandGreen : AppPalette.brandGreen;
    final copiedFg = isDark ? AppPalette.darkOnBrand : AppPalette.onBrand;

    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final label = _copied
        ? (widget.copiedTooltip ?? l10n?.commonCopied ?? PureL10n.pCoreCopied())
        : (widget.tooltip ?? l10n?.commonCopy ?? PureL10n.pCoreCopy());

    return Semantics(
      button: true,
      liveRegion: _copied,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _copy,
          child: SizedBox(
            width: AppSizes.minTouch,
            height: AppSizes.minTouch,
            child: Center(
              child: AnimatedScale(
                scale: _pressed ? 0.88 : 1.0,
                duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
                curve: _spring,
                child: AnimatedContainer(
                  duration: reduced ? Duration.zero : const Duration(milliseconds: 350),
                  curve: _ease,
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _copied ? copiedBg : idleBg,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: _copied ? copiedBg : tactile.outlineSubtle, width: AppSizes.borderWidth),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: _copied ? 0.0 : 1.0,
                        duration: reduced ? Duration.zero : const Duration(milliseconds: 250),
                        curve: _ease,
                        child: AnimatedRotation(
                          turns: _copied ? 0.08 : 0.0,
                          duration: reduced ? Duration.zero : const Duration(milliseconds: 400),
                          curve: _spring,
                          child: AnimatedScale(
                            scale: _copied ? 0.4 : 1.0,
                            duration: reduced ? Duration.zero : const Duration(milliseconds: 400),
                            curve: _spring,
                            child: Icon(Icons.content_copy_rounded, size: 17, color: idleFg),
                          ),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: _copied ? 1.0 : 0.0,
                        duration: reduced ? Duration.zero : const Duration(milliseconds: 250),
                        curve: _ease,
                        child: AnimatedBuilder(
                          animation: _checkController,
                          builder: (_, _) => CustomPaint(
                            size: const Size.square(18),
                            painter: _AnimatedCheckPainter(
                              progress: _ease.transform(_checkController.value),
                              color: copiedFg,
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

class _AnimatedCheckPainter extends CustomPainter {
  const _AnimatedCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.74)
      ..lineTo(size.width * 0.84, size.height * 0.26);

    final metric = path.computeMetrics().first;
    final extract = metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(extract, paint);
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
