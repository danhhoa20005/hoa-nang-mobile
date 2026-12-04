import 'package:flutter/material.dart';

import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';

/// Thanh tìm kiếm phẳng chuẩn Green & Sunshine (Spec §6: min54, radius12, border2, không shadow mờ).
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({super.key, required this.onChanged, this.hint, this.controller});

  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final fill = theme.brightness == Brightness.dark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final ctrl = controller;
    return SearchBar(
      controller: ctrl,
      hintText: hint ?? context.l10n.commonSearch,
      leading: ExcludeSemantics(child: Icon(Icons.search_rounded, color: theme.colorScheme.onSurfaceVariant)),
      trailing: ctrl == null
          ? null
          : [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: ctrl,
                builder: (ctx, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: MaterialLocalizations.of(ctx).deleteButtonTooltip,
                    constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                    onPressed: () {
                      ctrl.clear();
                      onChanged('');
                    },
                    icon: const Icon(Icons.close_rounded, size: 20),
                  );
                },
              ),
            ],
      backgroundColor: WidgetStatePropertyAll(fill),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: AppRadius.input)),
      onChanged: onChanged,
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStatePropertyAll(BorderSide(color: tactile.outlineInteractive, width: AppSizes.borderWidth)),
      constraints: const BoxConstraints(minHeight: AppSizes.inputMinHeight),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpacing.md)),
    );
  }
}

/// Chọn ngày bằng date picker Material.
Future<DateTime?> pickAppDate(BuildContext context, {required DateTime initial, DateTime? first, DateTime? last}) {
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first ?? DateTime(initial.year - 1),
    lastDate: last ?? DateTime(initial.year + 1, 12, 31),
  );
}

/// Bộ chọn ngày phẳng chuẩn Green & Sunshine (Spec §6: viền 2dp, hit 48×48 từng nút).
class AppDateSelector extends StatelessWidget {
  const AppDateSelector({super.key, required this.date, required this.onChanged, this.first, this.last});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final locale = Localizations.localeOf(context).languageCode;
    final prev = date.subtract(const Duration(days: 1));
    final next = date.add(const Duration(days: 1));
    final canPrev = first == null || !prev.isBefore(first!);
    final canNext = last == null || !next.isAfter(last!);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.row,
        border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
      ),
      child: Row(
        children: [
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            onPressed: canPrev ? () => onChanged(prev) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () async {
                final picked = await pickAppDate(context, initial: date, first: first, last: last);
                if (picked != null) onChanged(picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: AppSizes.iconSm),
              label: AppReadableText(
                Formatters.weekdayDate(date, locale),
                preferSingleLine: true,
                minSingleLineScale: 0.76,
              ),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            onPressed: canNext ? () => onChanged(next) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
