import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/pickup_record.dart';

/// Thành phần chọn người được ủy quyền đón trẻ từ danh sách `authorizedPickers`.
class AuthorizedPickerSelector extends StatelessWidget {
  const AuthorizedPickerSelector({
    super.key,
    required this.pickers,
    required this.selectedPickerId,
    required this.onSelected,
  });

  /// Danh sách người đón hợp lệ đã đăng ký trong hồ sơ học sinh.
  final List<PickupPickerCandidate> pickers;

  /// Mã người đón đang được chọn.
  final String selectedPickerId;

  /// Callback phát sự kiện khi người dùng chọn người đón.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (pickers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.warning),
        ),
        child: const Text(
          'Hồ sơ của bé chưa có người được ủy quyền đón. Vui lòng liên hệ nhà trường để cập nhật danh sách người đón.',
          style: AppTextStyles.bodyMedium,
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: pickers.map((picker) {
        final isSelected = picker.id == selectedPickerId;
        final subtitleParts = <String>[
          if (picker.relationship.isNotEmpty) picker.relationship,
          if (picker.phone.isNotEmpty) 'SĐT: ${picker.phone}',
          if (picker.vehiclePlate.isNotEmpty) 'Biển số: ${picker.vehiclePlate}',
        ];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            onTap: () => onSelected(picker.id),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                          ? AppColors.darkSurfaceVariant
                          : AppColors.primaryLight)
                    : (isDark ? AppColors.darkSurface : AppColors.surface),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.darkBorder : AppColors.border),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected ? AppColors.primary : AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(picker.fullName, style: AppTextStyles.titleMedium),
                        if (subtitleParts.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            subtitleParts.join(' • '),
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
