import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';

/// Thanh bộ lọc ngày gọn gàng trên điện thoại dùng cho lịch sử điểm danh và điểm danh lớp.
class AttendanceDateFilterBar extends StatelessWidget {
  const AttendanceDateFilterBar({
    super.key,
    this.selectedDate,
    this.startDate,
    this.endDate,
    this.onDateSelected,
    this.onDateRangeChanged,
  });

  final String? selectedDate;
  final String? startDate;
  final String? endDate;
  final ValueChanged<String>? onDateSelected;
  final void Function(String? startDate, String? endDate)? onDateRangeChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
      ),
      child: onDateSelected != null
          ? Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Ngày: ${SchoolDateUtils.formatVietnameseDate(selectedDate)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _pickDate(context, selectedDate, (key) {
                    onDateSelected?.call(key);
                  }),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  label: const Text('Đổi ngày'),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                    onPressed: () => _pickDate(context, startDate, (key) {
                      onDateRangeChanged?.call(key, endDate);
                    }),
                    icon: const Icon(Icons.date_range, size: 16),
                    label: Text(
                      (startDate != null && startDate!.isNotEmpty)
                          ? 'Từ: ${SchoolDateUtils.formatVietnameseDate(startDate)}'
                          : 'Từ ngày',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                    onPressed: () => _pickDate(context, endDate, (key) {
                      onDateRangeChanged?.call(startDate, key);
                    }),
                    icon: const Icon(Icons.event, size: 16),
                    label: Text(
                      (endDate != null && endDate!.isNotEmpty)
                          ? 'Đến: ${SchoolDateUtils.formatVietnameseDate(endDate)}'
                          : 'Đến ngày',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    String? currentKey,
    ValueChanged<String> onPicked,
  ) async {
    final initial = DateTime.tryParse(currentKey ?? '') ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      onPicked(SchoolDateUtils.formatWorkDateKey(picked));
    }
  }
}
