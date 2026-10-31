import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/authorized_picker.dart';

/// Khu vực hiển thị danh sách người được ủy quyền đón trẻ (`authorizedPickers`).
///
/// Tái sử dụng [AppSectionCard] từ `lib/shared/widgets/`.
class AuthorizedPickersSection extends StatelessWidget {
  const AuthorizedPickersSection({super.key, required this.pickers});

  final List<AuthorizedPicker> pickers;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppSectionCard(
      title: 'Người được ủy quyền đón trẻ',
      icon: Icons.family_restroom_outlined,
      iconColor: AppColors.primary,
      children: [
        if (pickers.isEmpty)
          const Text(
            'Chưa có người đón được đăng ký trong hồ sơ.',
            style: AppTextStyles.bodyMedium,
          )
        else
          ...pickers.map(
            (picker) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${picker.fullName}${picker.relationship.isNotEmpty ? " (${picker.relationship})" : ""}',
                      style: AppTextStyles.titleMedium,
                    ),
                    if (picker.phone.isNotEmpty)
                      Text(
                        'Số điện thoại: ${picker.phone}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    if (picker.vehicleType.isNotEmpty ||
                        picker.vehiclePlate.isNotEmpty)
                      Text(
                        'Phương tiện: ${picker.vehicleType} ${picker.vehiclePlate}'
                            .trim(),
                        style: AppTextStyles.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
