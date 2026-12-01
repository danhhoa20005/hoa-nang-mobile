import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

enum StatusTone { success, warning, danger, info, neutral, primary }

/// Chip trạng thái: luôn có icon + chữ, không chỉ dựa vào màu (WCAG).
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.label, required this.tone, this.icon, this.dense = false});

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneColors(context, tone);
    final resolvedIcon = icon ?? defaultIcon(tone);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 4 : 6),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.chip),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(resolvedIcon, size: dense ? 13 : 15, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData defaultIcon(StatusTone tone) => switch (tone) {
    StatusTone.success => Icons.check_circle_outline,
    StatusTone.warning => Icons.schedule,
    StatusTone.danger => Icons.error_outline,
    StatusTone.info => Icons.info_outline,
    StatusTone.neutral => Icons.radio_button_unchecked,
    StatusTone.primary => Icons.bookmark_outline,
  };

  static (Color, Color) toneColors(BuildContext context, StatusTone tone) {
    final s = context.semantic;
    final scheme = Theme.of(context).colorScheme;
    return switch (tone) {
      StatusTone.success => (s.successContainer, s.success),
      StatusTone.warning => (s.warningContainer, s.warning),
      StatusTone.danger => (s.dangerContainer, s.danger),
      StatusTone.info => (s.infoContainer, s.info),
      StatusTone.neutral => (s.neutralContainer, s.neutral),
      StatusTone.primary => (scheme.primaryContainer, scheme.onPrimaryContainer),
    };
  }
}

/// Chip lọc chuẩn với touch target ≥ 48dp.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({super.key, required this.label, required this.selected, required this.onSelected, this.count});

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(count == null ? label : '$label ($count)'),
      selected: selected,
      onSelected: onSelected,
      // A11Y (UX-07): Luôn hiện dấu kiểm khi chọn để không chỉ dựa vào màu sắc.
      showCheckmark: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
