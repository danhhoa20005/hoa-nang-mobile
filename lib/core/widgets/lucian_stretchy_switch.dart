// Lucian UX/UI Prompt #013 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#013

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Công tắc đàn hồi kéo giãn chuẩn **Lucian #013** (`Stretchy switch`):
/// nút tròn co giãn cao su khi di chuyển (`500ms spring`), hỗ trợ cả chạm và vuốt ngang,
/// vẽ chuyển đổi ký hiệu `✕` ↔ `✓` bên trong nút, đạt chuẩn chạm tối thiểu `48dp` WCAG.
class LucianStretchySwitch extends StatefulWidget {
  const LucianStretchySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final bool enabled;

  @override
  State<LucianStretchySwitch> createState() => _LucianStretchySwitchState();
}

class _LucianStretchySwitchState extends State<LucianStretchySwitch> {
  bool _stretching = false;
  Timer? _stretchTimer;
  double _dragDelta = 0.0;

  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  @override
  void didUpdateWidget(covariant LucianStretchySwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !MediaQuery.disableAnimationsOf(context)) {
      _triggerStretch();
    }
  }

  @override
  void dispose() {
    _stretchTimer?.cancel();
    super.dispose();
  }

  void _triggerStretch() {
    _stretchTimer?.cancel();
    setState(() => _stretching = true);
    _stretchTimer = Timer(const Duration(milliseconds: 170), () {
      if (mounted) setState(() => _stretching = false);
    });
  }

  void _toggle([bool? next]) {
    if (!widget.enabled || widget.onChanged == null) return;
    final target = next ?? !widget.value;
    if (target == widget.value) return;
    AppHaptics.selection();
    widget.onChanged!(target);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tactile = context.tactile;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final active = widget.value;

    const trackWidth = 58.0;
    const trackHeight = 32.0;
    const pad = 4.0;
    const baseKnob = 24.0;
    final knobWidth = _stretching ? 33.0 : baseKnob;
    final leftPos = active ? (trackWidth - pad - knobWidth) : pad;

    final trackBg = active
        ? (isDark ? AppPalette.darkBrandGreen : AppPalette.featherGreen)
        : (isDark ? AppPalette.darkSurfaceSubtle : AppPalette.outlineSubtle);
    final trackBorder = active
        ? (isDark ? AppPalette.darkButtonDepth : AppPalette.featherDepth)
        : tactile.outlineSubtle;
    final iconColor = active
        ? (isDark ? AppPalette.darkBrandGreen : AppPalette.brandGreen)
        : (isDark ? AppPalette.darkTextSecondary : AppPalette.textSecondary);

    return Semantics(
      toggled: active,
      enabled: widget.enabled && widget.onChanged != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        onHorizontalDragStart: widget.enabled ? (_) => setState(() => _stretching = true) : null,
        onHorizontalDragUpdate: widget.enabled ? (d) => _dragDelta += d.delta.dx : null,
        onHorizontalDragEnd: widget.enabled
            ? (_) {
                final moved = _dragDelta;
                _dragDelta = 0.0;
                if (mounted) setState(() => _stretching = false);
                if (moved > 8) {
                  _toggle(true);
                } else if (moved < -8) {
                  _toggle(false);
                }
              }
            : null,
        child: SizedBox(
          width: 64,
          height: AppSizes.minTouch,
          child: Center(
            child: Opacity(
              opacity: widget.enabled ? 1.0 : 0.45,
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : const Duration(milliseconds: 360),
                curve: _ease,
                width: trackWidth,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: trackBg,
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                  border: Border.all(color: trackBorder, width: AppSizes.borderWidth),
                ),
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
                      curve: _spring,
                      top: pad - 2,
                      left: leftPos,
                      child: AnimatedContainer(
                        duration: reduced ? Duration.zero : const Duration(milliseconds: 170),
                        curve: _ease,
                        width: knobWidth,
                        height: baseKnob,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(baseKnob / 2),
                          boxShadow: [
                            BoxShadow(color: trackBorder.withValues(alpha: 0.45), offset: const Offset(0, 1.5)),
                          ],
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: reduced ? Duration.zero : const Duration(milliseconds: 240),
                            child: Icon(
                              active ? Icons.check_rounded : Icons.close_rounded,
                              key: ValueKey(active),
                              size: 14,
                              color: iconColor,
                            ),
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
    );
  }
}
