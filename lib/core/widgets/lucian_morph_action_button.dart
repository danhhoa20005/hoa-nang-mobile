// Lucian UX/UI Prompt #438 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#438

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Trạng thái trực quan của nút biến hình [LucianMorphActionButton] (#438).
enum LucianActionButtonPhase { idle, busy, done }

/// Nút hành động biến hình Loading → Done chuẩn **Lucian #438**:
/// khi gửi (`busy`), nút thu gọn thành vòng tròn `48dp` quay mượt (`460ms`);
/// khi máy chủ xác nhận (`done`), bật vòng tròn xanh mint kèm dấu tích và tự bung lại (`620ms spring`).
class LucianMorphActionButton extends StatelessWidget {
  const LucianMorphActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.phase = LucianActionButtonPhase.idle,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final LucianActionButtonPhase phase;
  final IconData? icon;
  final bool expand;

  static const Curve _shrinkCurve = Cubic(0.65, 0.0, 0.35, 1.0);
  static const Curve _growCurve = Cubic(0.34, 1.32, 0.5, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final success = context.semantic.success;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final compact = phase != LucianActionButtonPhase.idle;
    final enabled = phase == LucianActionButtonPhase.idle && onPressed != null;

    final bg = switch (phase) {
      LucianActionButtonPhase.done => success,
      _ => enabled ? tactile.brandFace : tactile.disabledFace,
    };
    final fg = switch (phase) {
      LucianActionButtonPhase.done =>
        ThemeData.estimateBrightnessForColor(success) == Brightness.light ? AppPalette.darkBackground : Colors.white,
      _ => enabled ? tactile.onBrandFace : tactile.onDisabledFace,
    };
    final lip = phase == LucianActionButtonPhase.done ? AppPalette.featherDepth : tactile.brandDepth;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth = expand && constraints.hasBoundedWidth ? constraints.maxWidth : 210.0;
        final targetWidth = compact ? AppSizes.minTouch : fullWidth;
        final idleMinHeight = math.max(AppSizes.minTouch, MediaQuery.textScalerOf(context).scale(16) + 32);

        return Center(
          heightFactor: 1.0,
          child: Semantics(
            button: true,
            enabled: enabled,
            label: label,
            child: AnimatedContainer(
              duration: reducedMotion ? Duration.zero : Duration(milliseconds: compact ? 460 : 600),
              curve: compact ? _shrinkCurve : _growCurve,
              width: targetWidth,
              constraints: BoxConstraints(minHeight: compact ? AppSizes.minTouch : idleMinHeight),
              height: compact ? AppSizes.minTouch : null,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(compact ? 24 : AppRadius.button),
                boxShadow: enabled || phase == LucianActionButtonPhase.done
                    ? [BoxShadow(color: lip, offset: const Offset(0, 3))]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: enabled
                      ? () {
                          AppHaptics.light();
                          onPressed!();
                        }
                      : null,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: compact ? AppSizes.minTouch : idleMinHeight),
                    child: Center(
                      heightFactor: 1.0,
                      child: AnimatedSwitcher(
                        duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 240),
                        child: switch (phase) {
                          LucianActionButtonPhase.busy => SizedBox.square(
                            key: const ValueKey('busy'),
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(fg),
                            ),
                          ),
                          LucianActionButtonPhase.done => Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            size: 24,
                            color: fg,
                          ),
                          LucianActionButtonPhase.idle => Padding(
                            key: const ValueKey('idle'),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (icon != null) ...[
                                  Icon(icon, size: 19, color: fg),
                                  const SizedBox(width: AppSpacing.xs),
                                ],
                                Flexible(
                                  child: AppReadableText(
                                    label,
                                    style: theme.textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w800),
                                    preferSingleLine: true,
                                    minSingleLineScale: 0.78,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
