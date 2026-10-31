import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/class_care_report.dart';

/// Thẻ hiển thị chi tiết 4 chỉ số chăm sóc trong ngày (Hoạt động, Ăn, Ngủ, Sức khỏe)
/// kèm lưu ý riêng cho học sinh (nếu có).
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class CareMetricCard extends StatelessWidget {
  const CareMetricCard({
    super.key,
    required this.reportTitle,
    required this.reportDate,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.recordedByName = '',
    this.studentNotes = const [],
  });

  final String reportTitle;
  final String reportDate;
  final String activities;
  final String meals;
  final String sleep;
  final String health;
  final String recordedByName;
  final List<StudentPrivateNote> studentNotes;

  @override
  Widget build(BuildContext context) {
    final formattedDate = SchoolDateUtils.formatVietnameseDate(reportDate);
    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: reportTitle,
      trailing: AppStatusBadge(
        label: 'Ngày $formattedDate',
        backgroundColor: AppColors.primaryLight,
        foregroundColor: AppColors.primaryDark,
      ),
      children: [
        if (recordedByName.trim().isNotEmpty) ...[
          Text(
            'Giáo viên ghi nhận: $recordedByName',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const Divider(color: AppColors.border),
        AppKeyValueRow(
          icon: Icons.toys_outlined,
          iconColor: AppColors.primary,
          label: 'Hoạt động',
          value: activities,
        ),
        AppKeyValueRow(
          icon: Icons.restaurant_outlined,
          iconColor: AppColors.primary,
          label: 'Bữa ăn',
          value: meals,
        ),
        AppKeyValueRow(
          icon: Icons.bedtime_outlined,
          iconColor: AppColors.primary,
          label: 'Giấc ngủ',
          value: sleep,
        ),
        AppKeyValueRow(
          icon: Icons.favorite_border_rounded,
          iconColor: AppColors.primary,
          label: 'Sức khỏe',
          value: health,
        ),
        if (studentNotes.isNotEmpty) ...[
          const Divider(color: AppColors.border),
          const Text('Lưu ý riêng:', style: AppTextStyles.labelMedium),
          const SizedBox(height: AppSpacing.xxs),
          for (final item in studentNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(
                '• ${item.studentName.isNotEmpty ? item.studentName : item.studentId}: ${item.note}',
                style: AppTextStyles.bodyMedium,
              ),
            ),
        ],
      ],
    );
  }
}
