import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Nhãn trạng thái (Status Badge) dùng chung toàn ứng dụng (`lib/shared/widgets/`).
///
/// Thiết kế chuẩn `.status-badge` của Hoa Nắng Visual System v2 kết hợp Apple HIG
/// (`accessibility.md › Vision`): đi kèm chấm tròn chỉ báo + viền mảnh + chữ đậm.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  /// Khởi tạo nhanh [AppStatusBadge] tự động ánh xạ màu sắc theo mã [status] chuẩn từ máy chủ.
  factory AppStatusBadge.fromStatus({
    Key? key,
    required String status,
    required String label,
  }) {
    final (bg, fg) = _resolveStatusColors(status);
    return AppStatusBadge(
      key: key,
      label: label,
      backgroundColor: bg,
      foregroundColor: fg,
    );
  }

  /// Chuỗi nhãn tiếng Việt hiển thị trong huy hiệu.
  final String label;

  /// Màu nền của huy hiệu.
  final Color backgroundColor;

  /// Màu chữ của huy hiệu.
  final Color foregroundColor;

  static (Color, Color) _resolveStatusColors(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
      case 'approved':
      case 'confirmed':
      case 'paid':
      case 'enrolled':
      case 'active':
        return (AppColors.successBg, AppColors.success);
      case 'late':
      case 'pending':
      case 'partial':
        return (AppColors.warningBg, AppColors.warning);
      case 'absent_permission':
      case 'scheduled':
        return (AppColors.infoBg, AppColors.info);
      case 'absent':
      case 'rejected':
      case 'cancelled':
      case 'expired':
      case 'unpaid':
      case 'overdue':
        return (AppColors.dangerBg, AppColors.danger);
      default:
        return (AppColors.surfaceVariant, AppColors.textSecondary);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: foregroundColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSpacing.xs,
            height: AppSpacing.xs,
            decoration: BoxDecoration(
              color: foregroundColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
