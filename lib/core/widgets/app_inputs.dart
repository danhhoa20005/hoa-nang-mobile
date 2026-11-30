import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../formatting/formatters.dart';
import '../localization/l10n.dart';

/// Thanh tìm kiếm chuẩn.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({super.key, required this.onChanged, this.hint, this.controller});

  final ValueChanged<String> onChanged;
  final String? hint;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      controller: controller,
      hintText: hint ?? context.l10n.commonSearch,
      leading: const Icon(Icons.search),
      onChanged: onChanged,
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStatePropertyAll(BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch + 4),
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

/// Bộ chọn ngày dạng thanh: ‹ Thứ Hai, 30/11 › — mở lịch khi chạm.
class AppDateSelector extends StatelessWidget {
  const AppDateSelector({super.key, required this.date, required this.onChanged, this.first, this.last});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final prev = date.subtract(const Duration(days: 1));
    final next = date.add(const Duration(days: 1));
    final canPrev = first == null || !prev.isBefore(first!);
    final canNext = last == null || !next.isAfter(last!);
    return Row(
      children: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).previousPageTooltip,
          onPressed: canPrev ? () => onChanged(prev) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: TextButton.icon(
            onPressed: () async {
              final picked = await pickAppDate(context, initial: date, first: first, last: last);
              if (picked != null) onChanged(picked);
            },
            icon: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
            label: Text(Formatters.weekdayDate(date, locale), overflow: TextOverflow.ellipsis),
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).nextPageTooltip,
          onPressed: canNext ? () => onChanged(next) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
