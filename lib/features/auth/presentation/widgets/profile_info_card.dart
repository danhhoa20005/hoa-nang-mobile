import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/user.dart';

/// Thẻ hiển thị thông tin cơ bản của tài khoản đang đăng nhập (`ProfileForm`).
///
/// Tái sử dụng [AppSectionCard], [AppAvatar], [AppStatusBadge] và [AppKeyValueRow]
/// từ `lib/shared/widgets/`.
class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final (roleBg, roleFg) = user.isParent
        ? (AppColors.toneBlueBg, AppColors.toneBlueFg)
        : user.isGuard
        ? (AppColors.toneVioletBg, AppColors.toneVioletFg)
        : (AppColors.toneGreenBg, AppColors.toneGreenFg);

    return AppSectionCard(
      kicker: 'THÔNG TIN TÀI KHOẢN',
      trailing: AppStatusBadge(
        label: user.role.vietnameseLabel,
        backgroundColor: roleBg,
        foregroundColor: roleFg,
      ),
      children: [
        Row(
          children: [
            AppAvatar(
              fullName: user.fullName,
              fallbackInitial: 'U',
              radius: 28,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Vai trò: ${user.role.vietnameseLabel} · @${user.username}',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: AppSpacing.lg),
        AppKeyValueRow(
          icon: Icons.phone_outlined,
          label: 'Số điện thoại',
          value: user.phone.isEmpty ? 'Chưa cập nhật' : user.phone,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppKeyValueRow(
          icon: Icons.email_outlined,
          label: 'Email',
          value: user.email.isEmpty ? 'Chưa cập nhật' : user.email,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppKeyValueRow(
          icon: Icons.location_on_outlined,
          label: 'Địa chỉ',
          value: user.address.isEmpty ? 'Chưa cập nhật' : user.address,
        ),
      ],
    );
  }
}
