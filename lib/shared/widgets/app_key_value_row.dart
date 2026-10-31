import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Hàng hiển thị cặp `Nhãn : Giá trị` dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Tái sử dụng trong hồ sơ học sinh, thông tin tài khoản, chi tiết hóa đơn học phí
/// và thẻ chỉ số sổ chăm sóc hằng ngày.
class AppKeyValueRow extends StatelessWidget {
  const AppKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor = AppColors.textSecondary,
    this.labelWidth,
    this.alignEnd = false,
    this.valueColor,
    this.isValueBold = false,
  });

  /// Tên trường thông tin (ví dụ: `Lớp hiện tại`, `Học phí cơ bản`, `Bữa ăn`).
  final String label;

  /// Giá trị hiển thị tương ứng.
  final String value;

  /// Biểu tượng minh họa đầu dòng (tùy chọn).
  final IconData? icon;

  /// Màu biểu tượng đầu dòng.
  final Color iconColor;

  /// Độ rộng cố định của cột nhãn (nếu muốn căn thẳng cột dọc).
  final double? labelWidth;

  /// Căn giá trị sang sát phải (dùng cho bảng tiền học phí).
  final bool alignEnd;

  /// Màu chữ của giá trị (nếu cần nhấn mạnh).
  final Color? valueColor;

  /// In đậm giá trị.
  final bool isValueBold;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.trim().isEmpty ? '—' : value;
    final valueStyle =
        (alignEnd ? AppTextStyles.bodyLarge : AppTextStyles.bodyMedium)
            .copyWith(
              color: valueColor,
              fontWeight: isValueBold ? FontWeight.w600 : null,
            );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: AppSpacing.xs),
          ],
          if (labelWidth != null)
            SizedBox(
              width: labelWidth,
              child: Text(label, style: AppTextStyles.labelMedium),
            )
          else if (alignEnd)
            Expanded(child: Text(label, style: AppTextStyles.bodyMedium))
          else
            Text('$label: ', style: AppTextStyles.labelMedium),
          if (alignEnd)
            Text(displayValue, style: valueStyle)
          else
            Expanded(child: Text(displayValue, style: valueStyle)),
        ],
      ),
    );
  }
}
