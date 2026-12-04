// Lucian UX/UI Prompt #403 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#403
// Lucian UX/UI Prompt #434 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#434

import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import 'lucian_auth_motion.dart';

/// Ô nhập liệu chuẩn Sunlit Meadow v4.0 tích hợp Lucian #403 & #434:
/// hào quang focus mềm (`LucianFocusHalo`), lắc nhẹ khi xuất hiện lỗi (`LucianErrorShake`)
/// và nút Hiện/Ẩn mật khẩu dùng biểu tượng mắt chớp mở mượt (`LucianBlinkingEye`).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.prefixIcon,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final IconData? prefixIcon;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;
  FocusNode? _internalFocus;
  bool _focused = false;
  int _errorShake = 0;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? (_internalFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocus)?.removeListener(_onFocusChanged);
      _effectiveFocusNode.addListener(_onFocusChanged);
      _focused = _effectiveFocusNode.hasFocus;
    }
    if (widget.errorText != null && widget.errorText != oldWidget.errorText) {
      _errorShake++;
    }
  }

  void _onFocusChanged() {
    final next = _effectiveFocusNode.hasFocus;
    if (next == _focused || !mounted) return;
    setState(() => _focused = next);
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalFocus)?.removeListener(_onFocusChanged);
    _internalFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final iconColor = _focused ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;

    return LucianErrorShake(
      shakeTrigger: _errorShake,
      child: LucianFocusHalo(
        focused: _focused,
        hasError: hasError,
        child: TextField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          autofocus: widget.autofocus,
          obscureText: _hidden,
          enableSuggestions: !widget.obscure,
          autocorrect: !widget.obscure,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          autofillHints: widget.autofillHints,
          maxLines: widget.obscure ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          enabled: widget.enabled,
          textCapitalization: widget.textCapitalization,
          textAlignVertical: (widget.obscure || widget.maxLines == 1)
              ? TextAlignVertical.center
              : TextAlignVertical.top,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            errorText: widget.errorText,
            helperText: widget.helperText,
            alignLabelWithHint: !widget.obscure && widget.maxLines > 1,
            helperMaxLines: 3,
            errorMaxLines: 3,
            prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon, color: iconColor),
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _hidden ? l10n.authShowPassword : l10n.authHidePassword,
                    icon: LucianBlinkingEye(revealed: !_hidden, color: iconColor),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
