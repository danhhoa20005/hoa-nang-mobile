import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/classroom_announcement.dart';

/// Thẻ hiển thị một bản tin Thông báo lớp học cho Phụ huynh và Giáo viên.
///
/// Tái sử dụng [AppSectionCard] từ `lib/shared/widgets/`.
class AnnouncementItemCard extends StatelessWidget {
  const AnnouncementItemCard({super.key, required this.announcement});

  /// Dữ liệu thực thể thông báo lớp.
  final ClassroomAnnouncement announcement;

  @override
  Widget build(BuildContext context) {
    final publishedText = SchoolDateUtils.formatVietnameseDateTime(
      announcement.publishedAt,
    );
    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: announcement.title,
      icon: Icons.campaign_outlined,
      iconColor: AppColors.primary,
      children: [
        Text(announcement.content, style: AppTextStyles.bodyLarge),
        const SizedBox(height: AppSpacing.sm),
        const Divider(color: AppColors.border),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                announcement.createdByName.trim().isNotEmpty
                    ? 'Người đăng: ${announcement.createdByName}'
                    : (announcement.className.trim().isNotEmpty
                          ? 'Lớp: ${announcement.className}'
                          : 'Thông báo lớp'),
                style: AppTextStyles.labelMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(publishedText, style: AppTextStyles.bodyMedium),
          ],
        ),
      ],
    );
  }
}
