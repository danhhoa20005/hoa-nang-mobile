import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

enum AppButtonVariant { primary, tonal, outlined, text, danger }

/// Nút bấm chuẩn của design system.
///
/// NOTE: Khi [loading] = true nút tự vô hiệu hóa để chống bấm đúp
/// (kết hợp `droppable()` trong BLoC).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final callback = loading ? null : onPressed;
    final child = loading
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.2, semanticsLabel: label))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: AppSizes.iconSm), const SizedBox(width: AppSpacing.xs)],
              Flexible(
                child: Text(label, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
              ),
            ],
          );
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(onPressed: callback, child: child),
      AppButtonVariant.tonal => FilledButton.tonal(onPressed: callback, child: child),
      AppButtonVariant.outlined => OutlinedButton(onPressed: callback, child: child),
      AppButtonVariant.text => TextButton(onPressed: callback, child: child),
      AppButtonVariant.danger => FilledButton(
        style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
        onPressed: callback,
        child: child,
      ),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
