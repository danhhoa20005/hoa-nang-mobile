import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Widget Avatar chữ cái đầu dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Tự động lấy ký tự đầu tiên in hoa từ [fullName] (hoặc [fallbackInitial] nếu rỗng)
/// với kiểu dáng squircle hiện đại (`.student-avatar` của Hoa Nắng Visual System v2).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.fullName,
    this.fallbackInitial = 'B',
    this.radius = 24,
    this.backgroundColor = AppColors.indigoLight,
    this.foregroundColor = AppColors.indigo,
  });

  /// Họ và tên đầy đủ của học sinh hoặc người dùng.
  final String fullName;

  /// Ký tự mặc định khi [fullName] rỗng.
  final String fallbackInitial;

  /// Bán kính đại diện cho kích thước avatar (`size = radius * 2`).
  final double radius;

  /// Màu nền avatar.
  final Color backgroundColor;

  /// Màu chữ ký tự đầu.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final trimmed = fullName.trim();
    final initial = trimmed.isNotEmpty
        ? trimmed.characters.first.toUpperCase()
        : fallbackInitial;
    final size = radius * 2;
    final baseStyle = radius >= 26
        ? AppTextStyles.headlineMedium
        : AppTextStyles.titleMedium;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius * 0.62),
        border: Border.all(color: foregroundColor.withValues(alpha: 0.18)),
      ),
      child: Text(
        initial,
        style: baseStyle.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
