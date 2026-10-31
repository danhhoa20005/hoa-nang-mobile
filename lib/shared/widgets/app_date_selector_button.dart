import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/school_date_utils.dart';

/// Nút chọn ngày (`YYYY-MM-DD`) dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Mở hộp thoại lịch chuẩn và trả về chuỗi ngày chuẩn múi giờ trường học (`YYYY-MM-DD`)
/// qua callback [onDateSelected].
class AppDateSelectorButton extends StatelessWidget {
  const AppDateSelectorButton({
    super.key,
    required this.dateKey,
    required this.onDateSelected,
    this.prefixLabel,
    this.firstDate,
    this.lastDate,
    this.enabled = true,
  });

  /// Chuỗi ngày đang chọn theo định dạng `YYYY-MM-DD`.
  final String dateKey;

  /// Tiền tố hiển thị trước ngày (ví dụ: `'Ngày'`, `'Từ ngày'`).
  final String? prefixLabel;

  /// Ngày nhỏ nhất cho phép chọn.
  final DateTime? firstDate;

  /// Ngày lớn nhất cho phép chọn.
  final DateTime? lastDate;

  /// Cờ cho phép tương tác chọn ngày.
  final bool enabled;

  /// Callback phát ra chuỗi ngày mới (`YYYY-MM-DD`) sau khi người dùng chọn.
  final ValueChanged<String> onDateSelected;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final minDate = firstDate ?? DateTime(2024);
    final maxDate = lastDate ?? DateTime(2030);
    var initial = DateTime.tryParse(dateKey) ?? now;
    if (initial.isBefore(minDate)) initial = minDate;
    if (initial.isAfter(maxDate)) initial = maxDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked != null) {
      onDateSelected(SchoolDateUtils.formatWorkDateKey(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatted = SchoolDateUtils.formatVietnameseDate(dateKey);
    final text = prefixLabel != null && prefixLabel!.isNotEmpty
        ? '$prefixLabel: $formatted'
        : formatted;

    return OutlinedButton.icon(
      onPressed: enabled ? () => _pickDate(context) : null,
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text(text, style: AppTextStyles.labelMedium),
    );
  }
}
