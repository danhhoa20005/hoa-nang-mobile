import 'package:flutter/material.dart';

import '../formatting/formatters.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_readable_text.dart';

/// Thanh tìm kiếm phẳng chuẩn Green & Sunshine (Spec §6: min54, radius12, border2, không shadow mờ).
///
/// NOTE: Tách riêng `InputDecorationTheme` cục bộ (`constraints: BoxConstraints()`, `filled: false`,
/// `contentPadding: EdgeInsets.zero`) để [SearchBar] không kế thừa `minHeight: 54` từ `AppTheme`,
/// đảm bảo chữ nhập, gợi ý, biểu tượng kính lúp và nút xóa luôn căn giữa dọc tuyệt đối.
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({super.key, required this.onChanged, this.hint, this.controller});

  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  TextEditingController? _ownedController;

  TextEditingController get _effectiveController => widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _ownedController?.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tactile = context.tactile;
    final fill = isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle;
    final focusRing = isDark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final ctrl = _effectiveController;
    final baseTextStyle = theme.textTheme.bodyLarge?.copyWith(height: 1.25);

    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: const InputDecorationTheme(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          filled: false,
          fillColor: Colors.transparent,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          constraints: BoxConstraints(),
        ),
      ),
      child: SearchBar(
        controller: ctrl,
        hintText: widget.hint ?? context.l10n.commonSearch,
        textStyle: WidgetStatePropertyAll(baseTextStyle?.copyWith(color: theme.colorScheme.onSurface)),
        hintStyle: WidgetStatePropertyAll(baseTextStyle?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        leading: ExcludeSemantics(
          child: Icon(Icons.search_rounded, size: 22, color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: ctrl,
            builder: (ctx, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: MaterialLocalizations.of(ctx).deleteButtonTooltip,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                onPressed: () {
                  ctrl.clear();
                  widget.onChanged('');
                },
                icon: Icon(Icons.close_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
              );
            },
          ),
        ],
        backgroundColor: WidgetStatePropertyAll(fill),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: AppRadius.input)),
        onChanged: widget.onChanged,
        elevation: const WidgetStatePropertyAll(0),
        side: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.focused);
          return BorderSide(color: active ? focusRing : tactile.outlineInteractive, width: AppSizes.borderWidth);
        }),
        constraints: const BoxConstraints(minHeight: AppSizes.inputMinHeight),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
      ),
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
            color: theme.colorScheme.onSurfaceVariant,
            onPressed: canPrev ? () => onChanged(prev) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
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
                textAlign: TextAlign.center,
                preferSingleLine: true,
                minSingleLineScale: 0.76,
              ),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            color: theme.colorScheme.onSurfaceVariant,
            onPressed: canNext ? () => onChanged(next) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
