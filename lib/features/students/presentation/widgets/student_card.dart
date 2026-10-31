import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/student_summary.dart';

/// Thẻ hiển thị tóm tắt thông tin một học sinh (`.student-card` chuẩn Xanh Nước Biển).
///
/// Bố cục tách riêng hàng mã học sinh + trạng thái phía trên và hàng Avatar + Họ tên
/// phía dưới để tên học sinh hiển thị trọn vẹn, không bị tràn hay cắt dòng.
class StudentCard extends StatelessWidget {
  const StudentCard({super.key, required this.student, required this.onTap});

  final StudentSummary student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final codeText = student.studentCode.isEmpty
        ? 'CHƯA CẤP MÃ'
        : student.studentCode.toUpperCase();
    final classText = student.className.isEmpty
        ? 'Chưa xếp lớp'
        : student.className;

    return AppSectionCard(
      onTap: onTap,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$codeText · ${student.genderLabel.toUpperCase()}',
                style: AppTextStyles.kicker.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.primary,
                ),
              ),
            ),
            AppStatusBadge.fromStatus(
              status: 'enrolled',
              label: 'Đang theo học',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            AppAvatar(fullName: student.fullName, radius: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.fullName, style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '$classText · Sinh: ${SchoolDateUtils.formatVietnameseDate(student.birthDate)}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ],
    );
  }
}
