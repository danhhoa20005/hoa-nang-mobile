// Lucian UX/UI Prompt #462 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#462

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_readable_text.dart';

/// Thanh trượt xác nhận thao tác quan trọng chuẩn **Lucian #462**:
/// kéo nút tròn sang hết bên phải để xác nhận (khóa kỳ, chi tiền, kích hoạt khẩn cấp);
/// hỗ trợ thao tác chạm đơn 2 bước không cần kéo (WCAG 2.2 SC 2.5.7), trình đọc màn hình
/// TalkBack/VoiceOver (`Semantics.onTap`), bàn phím (`Enter`/`Space`) và giảm chuyển động.
class LucianSlideConfirm extends StatefulWidget {
  const LucianSlideConfirm({
    super.key,
    required this.label,
    required this.confirmedLabel,
    required this.onConfirmed,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final String confirmedLabel;
  final VoidCallback onConfirmed;
  final bool destructive;
  final bool enabled;

  @override
  State<LucianSlideConfirm> createState() => _LucianSlideConfirmState();
}

class _LucianSlideConfirmState extends State<LucianSlideConfirm> with SingleTickerProviderStateMixin {
  static const double _trackHeight = 58;
  static const double _thumbSize = 50;
  static const double _pad = AppSpacing.xxs;

  double _progress = 0;
  bool _confirmed = false;
  bool _armedByTap = false;
  bool _dragging = false;
  Timer? _armResetTimer;
  late final AnimationController _snapController;
  Animation<double>? _snapAnim;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(vsync: this, duration: AppDurations.spring)
      ..addListener(() {
        if (_snapAnim != null && mounted) {
          setState(() => _progress = _snapAnim!.value);
        }
      });
  }

  @override
  void dispose() {
    _armResetTimer?.cancel();
    _snapController.dispose();
    super.dispose();
  }

  void _animateBack() {
    _armResetTimer?.cancel();
    _armedByTap = false;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      setState(() => _progress = 0);
      return;
    }
    _snapAnim = Tween<double>(
      begin: _progress,
      end: 0,
    ).animate(CurvedAnimation(parent: _snapController, curve: const Cubic(0.34, 1.32, 0.5, 1.0)));
    _snapController
      ..reset()
      ..forward();
  }

  void _handleSinglePointerTap() {
    if (_confirmed || !widget.enabled) return;
    if (_armedByTap || MediaQuery.accessibleNavigationOf(context)) {
      _triggerConfirm();
      return;
    }
    AppHaptics.selection();
    _snapController.stop();
    setState(() {
      _armedByTap = true;
      _progress = 0.5;
    });
    _armResetTimer?.cancel();
    _armResetTimer = Timer(AppDurations.bannerAutoAdvance, () {
      if (mounted && !_confirmed && _armedByTap) {
        _animateBack();
      }
    });
  }

  void _triggerConfirm() {
    if (_confirmed || !widget.enabled) return;
    _armResetTimer?.cancel();
    _armedByTap = false;
    AppHaptics.medium();
    setState(() {
      _progress = 1.0;
      _confirmed = true;
    });
    widget.onConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tactile = context.tactile;
    final sem = context.semantic;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final effectiveHeight = (_trackHeight + (textScale > 1.2 ? (textScale - 1.2) * 26 : 0)).clamp(58.0, 88.0);
    final thumbTop = (effectiveHeight - _thumbSize) / 2;
    final canInteract = widget.enabled && !_confirmed;

    final accent = widget.destructive ? sem.danger : tactile.brandFace;
    final confirmedBg = widget.destructive ? sem.danger : sem.success;
    final accentFg = ThemeData.estimateBrightnessForColor(accent) == Brightness.light
        ? AppPalette.darkBackground
        : Colors.white;
    final confirmedFg = ThemeData.estimateBrightnessForColor(confirmedBg) == Brightness.light
        ? AppPalette.darkBackground
        : Colors.white;

    return FocusableActionDetector(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _triggerConfirm()),
      },
      child: Semantics(
        button: true,
        enabled: canInteract,
        label: _confirmed ? widget.confirmedLabel : widget.label,
        onTap: canInteract ? _triggerConfirm : null,
        onIncrease: canInteract ? _triggerConfirm : null,
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 280.0;
            final maxDrag = (maxWidth - _thumbSize - _pad * 2).clamp(1.0, double.infinity);
            final thumbX = _progress * maxDrag;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canInteract ? _handleSinglePointerTap : null,
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : AppDurations.springSlow,
                curve: const Cubic(0.34, 1.32, 0.5, 1.0),
                height: effectiveHeight,
                width: maxWidth,
                decoration: BoxDecoration(
                  color: _confirmed
                      ? confirmedBg
                      : (theme.brightness == Brightness.dark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle),
                  borderRadius: BorderRadius.circular(effectiveHeight / 2),
                  border: Border.all(
                    color: _confirmed ? Colors.transparent : tactile.outlineInteractive,
                    width: AppSizes.borderWidth,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(effectiveHeight / 2),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (!_confirmed)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: (thumbX + _thumbSize + _pad).clamp(_thumbSize, maxWidth),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(effectiveHeight / 2),
                            ),
                          ),
                        ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 58),
                          child: AnimatedOpacity(
                            opacity: _confirmed ? 1.0 : (1.0 - _progress * 1.1).clamp(0.25, 1.0),
                            duration: reduced ? Duration.zero : AppDurations.micro,
                            child: AppReadableText(
                              _confirmed ? widget.confirmedLabel : widget.label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _confirmed ? confirmedFg : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                              preferSingleLine: textScale < 1.35,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: _pad + thumbX,
                        top: thumbTop,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: canInteract ? _handleSinglePointerTap : null,
                          onHorizontalDragStart: !canInteract
                              ? null
                              : (_) {
                                  _dragging = true;
                                  _armResetTimer?.cancel();
                                  _armedByTap = false;
                                  _snapController.stop();
                                },
                          onHorizontalDragUpdate: !canInteract
                              ? null
                              : (details) {
                                  final next = ((thumbX + details.delta.dx) / maxDrag).clamp(0.0, 1.0);
                                  setState(() => _progress = next);
                                },
                          onHorizontalDragEnd: !canInteract
                              ? null
                              : (_) {
                                  _dragging = false;
                                  if (_progress >= 0.85) {
                                    _triggerConfirm();
                                  } else {
                                    _animateBack();
                                  }
                                },
                          onHorizontalDragCancel: !canInteract
                              ? null
                              : () {
                                  if (_dragging) {
                                    _dragging = false;
                                    _animateBack();
                                  }
                                },
                          child: AnimatedContainer(
                            duration: reduced ? Duration.zero : AppDurations.sheet,
                            width: _thumbSize,
                            height: _thumbSize,
                            decoration: BoxDecoration(
                              color: _confirmed
                                  ? confirmedFg.withValues(alpha: 0.18)
                                  : (widget.enabled ? accent : tactile.disabledFace),
                              shape: BoxShape.circle,
                              boxShadow: _confirmed
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.34),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Icon(
                              _confirmed ? Icons.check_rounded : Icons.double_arrow_rounded,
                              color: _confirmed ? confirmedFg : (widget.enabled ? accentFg : tactile.onDisabledFace),
                              size: 23,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
