import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';

/// Nút hành động chính (`ElevatedButton`) dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Tự động khóa nút bấm và hiển thị vòng xoay tiến trình khi [isLoading] là `true`,
/// giúp chống bấm lặp trên tất cả biểu mẫu (đăng nhập, đổi mật khẩu, xin nghỉ, đón trẻ, điểm danh...).
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loadingLabel,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  /// Nhãn hiển thị trên nút khi ở trạng thái bình thường.
  final String label;

  /// Nhãn hiển thị khi đang xử lý ([isLoading] == `true`).
  final String? loadingLabel;

  /// Biểu tượng đi kèm trên nút (tùy chọn).
  final IconData? icon;

  /// Trạng thái đang gửi yêu cầu lên máy chủ.
  final bool isLoading;

  /// Cờ cho phép nhấn nút.
  final bool enabled;

  /// Callback thực thi khi người dùng nhấn nút.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final canPress = enabled && !isLoading && onPressed != null;
    final displayLabel = isLoading ? (loadingLabel ?? 'Đang xử lý...') : label;

    final leadingIcon = isLoading
        ? const SizedBox(
            width: AppSpacing.md,
            height: AppSpacing.md,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : (icon != null ? Icon(icon) : null);

    if (leadingIcon != null) {
      return ElevatedButton.icon(
        onPressed: canPress ? onPressed : null,
        icon: leadingIcon,
        label: Text(displayLabel),
      );
    }

    return ElevatedButton(
      onPressed: canPress ? onPressed : null,
      child: Text(displayLabel),
    );
  }
}
