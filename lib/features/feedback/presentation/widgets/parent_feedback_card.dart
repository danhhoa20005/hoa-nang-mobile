import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/parent_feedback_item.dart';

/// Thẻ hiển thị một phản hồi của Phụ huynh và câu trả lời từ nhà trường.
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class ParentFeedbackCard extends StatelessWidget {
  const ParentFeedbackCard({super.key, required this.item});

  final ParentFeedbackItem item;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: item.subject,
      icon: Icons.rate_review_outlined,
      iconColor: AppColors.secondary,
      trailing: AppStatusBadge.fromStatus(
        status: item.status,
        label: item.statusLabel,
      ),
      children: [
        AppKeyValueRow(label: 'Nhóm góp ý', value: item.categoryLabel),
        AppKeyValueRow(
          label: 'Ngày gửi',
          value: SchoolDateUtils.formatVietnameseDateTime(item.createdAt),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(item.message, style: AppTextStyles.bodyMedium),
        if (item.response.trim().isNotEmpty) ...[
          const Divider(height: AppSpacing.lg),
          Text(
            'Phản hồi từ ${item.responderName.isNotEmpty ? item.responderName : 'Nhà trường'}:',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(item.response, style: AppTextStyles.bodyMedium),
        ],
      ],
    );
  }
}
