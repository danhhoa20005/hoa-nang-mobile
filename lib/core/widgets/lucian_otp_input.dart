// Lucian UX/UI Prompt #026 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#026

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Ô nhập mã OTP 6 chữ số có hiệu ứng bật số từng ô, sóng xác minh & rung lỗi chuẩn **Lucian #026**
/// (`6-digit code input`): giữ 1 `TextField` chuẩn ẩn phía trên để hỗ trợ dán mã, bàn phím,
/// autofill OTP (`AutofillHints.oneTimeCode`) và trình đọc màn hình đầy đủ.
class LucianOtpInput extends StatefulWidget {
  const LucianOtpInput({
    super.key,
    required this.controller,
    required this.label,
    this.enabled = true,
    this.verifying = false,
    this.hasError = false,
    this.onCompleted,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final bool verifying;
  final bool hasError;
  final ValueChanged<String>? onCompleted;

  @override
  State<LucianOtpInput> createState() => _LucianOtpInputState();
}

class _LucianOtpInputState extends State<LucianOtpInput> with TickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _waveController;
  late final AnimationController _shakeController;
  String _lastValue = '';

  static const Curve _ease = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve _spring = Cubic(0.34, 1.45, 0.64, 1.0);

  @override
  void initState() {
    super.initState();
    _lastValue = _digits(widget.controller.text);
    _waveController = AnimationController(vsync: this, duration: const Duration(milliseconds: 640));
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant LucianOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
      _lastValue = _digits(widget.controller.text);
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!oldWidget.verifying && widget.verifying && !reduced) {
      _waveController
        ..reset()
        ..forward();
    }
    if (!oldWidget.hasError && widget.hasError && !reduced) {
      _shakeController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _waveController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  static final RegExp _nonDigits = RegExp(r'\D');

  String _digits(String raw) => raw.replaceAll(_nonDigits, '');

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _onTextChanged() {
    final cleaned = _digits(widget.controller.text);
    final truncated = cleaned.length > 6 ? cleaned.substring(0, 6) : cleaned;
    if (truncated != widget.controller.text) {
      widget.controller.value = TextEditingValue(
        text: truncated,
        selection: TextSelection.collapsed(offset: truncated.length),
      );
      return;
    }
    if (truncated != _lastValue) {
      final completedNow = truncated.length == 6 && _lastValue.length < 6;
      _lastValue = truncated;
      if (completedNow) {
        if (!MediaQuery.disableAnimationsOf(context)) {
          _waveController
            ..reset()
            ..forward();
        }
        widget.onCompleted?.call(truncated);
      }
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final sem = context.semantic;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final value = _digits(widget.controller.text);
    final activeIdx = value.length.clamp(0, 5);
    final accent = isDark ? AppPalette.darkActionStrong : AppPalette.macawBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.xs),
        AnimatedBuilder(
          animation: Listenable.merge([_waveController, _shakeController]),
          builder: (context, child) {
            final shakeT = _shakeController.isAnimating ? _shakeController.value : 0.0;
            final shakeX = shakeT == 0.0 ? 0.0 : math.sin(shakeT * math.pi * 4) * (1.0 - shakeT) * 8.0;
            return Transform.translate(offset: Offset(shakeX, 0), child: child);
          },
          child: Semantics(
            textField: true,
            label: widget.label,
            hint:
                Localizations.of<AppLocalizations>(context, AppLocalizations)?.commonOtpHint ?? PureL10n.pCoreOtpHint(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                GestureDetector(
                  onTap: widget.enabled ? _focusNode.requestFocus : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i == 3)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            child: Container(
                              width: 10,
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: tactile.outlineSubtle,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          )
                        else if (i > 0)
                          const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _OtpCell(
                            index: i,
                            digit: i < value.length ? value[i] : '',
                            focused: _focusNode.hasFocus && widget.enabled && i == activeIdx,
                            hasError: widget.hasError,
                            enabled: widget.enabled,
                            accent: accent,
                            danger: sem.danger,
                            waveAnimation: _waveController,
                            reduced: reduced,
                            spring: _spring,
                            ease: _ease,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.01,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                      decoration: InputDecoration(
                        labelText: widget.label,
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.index,
    required this.digit,
    required this.focused,
    required this.hasError,
    required this.enabled,
    required this.accent,
    required this.danger,
    required this.waveAnimation,
    required this.reduced,
    required this.spring,
    required this.ease,
  });

  final int index;
  final String digit;
  final bool focused;
  final bool hasError;
  final bool enabled;
  final Color accent;
  final Color danger;
  final Animation<double> waveAnimation;
  final bool reduced;
  final Curve spring;
  final Curve ease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final borderColor = hasError
        ? danger
        : focused
        ? accent
        : (digit.isNotEmpty ? accent.withValues(alpha: 0.65) : tactile.outlineSubtle);
    final fillColor = !enabled ? tactile.disabledFace : (isDark ? AppPalette.darkSurface : AppPalette.surface);
    final cellHeight = math.max(54.0, MediaQuery.textScalerOf(context).scale(24) + 30);

    return AnimatedBuilder(
      animation: waveAnimation,
      builder: (context, child) {
        double waveY = 0.0;
        if (waveAnimation.isAnimating && !reduced) {
          final start = index * 0.08;
          final local = ((waveAnimation.value - start) / 0.45).clamp(0.0, 1.0);
          waveY = -8.0 * math.sin(local * math.pi);
        }
        return Transform.translate(offset: Offset(0, waveY), child: child);
      },
      child: AnimatedContainer(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 250),
        curve: ease,
        height: cellHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: AppSizes.borderWidth),
          boxShadow: [
            BoxShadow(
              color: hasError
                  ? danger.withValues(alpha: 0.35)
                  : focused
                  ? accent.withValues(alpha: 0.35)
                  : tactile.outlineSubtle,
              offset: const Offset(0, 2.5),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 360),
          switchInCurve: spring,
          switchOutCurve: ease,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.55), end: Offset.zero).animate(anim),
              child: child,
            ),
          ),
          child: digit.isNotEmpty
              ? Text(
                  digit,
                  key: ValueKey('d-$index-$digit'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: hasError ? danger : theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                )
              : focused
              ? Container(
                  key: ValueKey('cur-$index'),
                  width: 2.2,
                  height: 22,
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
                )
              : SizedBox.shrink(key: ValueKey('empty-$index')),
        ),
      ),
    );
  }
}
