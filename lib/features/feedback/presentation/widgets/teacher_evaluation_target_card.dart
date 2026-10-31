import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/teacher_evaluation.dart';
import 'star_rating_row.dart';

/// Thẻ biểu mẫu đánh giá một giáo viên chủ nhiệm (`TeacherEvaluationTargetCard`).
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge], [AppKeyValueRow] và [AppPrimaryButton].
class TeacherEvaluationTargetCard extends StatelessWidget {
  const TeacherEvaluationTargetCard({
    super.key,
    required this.target,
    required this.careRating,
    required this.teachingRating,
    required this.communicationRating,
    required this.overallRating,
    required this.feedbackController,
    required this.isSubmitting,
    required this.onCriterionChanged,
    required this.onSubmit,
  });

  final EligibleEvaluationTarget target;
  final int careRating;
  final int teachingRating;
  final int communicationRating;
  final int overallRating;
  final TextEditingController feedbackController;
  final bool isSubmitting;
  final void Function(String criterion, int rating) onCriterionChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: 'GVCN: ${target.teacherName}',
      icon: Icons.school_outlined,
      iconColor: AppColors.primary,
      trailing: AppStatusBadge.fromStatus(
        status: target.alreadyEvaluated ? 'approved' : 'scheduled',
        label: target.alreadyEvaluated
            ? 'Đã đánh giá'
            : (target.currentPeriod.isNotEmpty
                  ? 'Kỳ ${target.currentPeriod}'
                  : 'Chưa mở kỳ'),
      ),
      children: [
        AppKeyValueRow(
          label: 'Học sinh / Lớp',
          value: '${target.studentName} · Lớp ${target.className}',
        ),
        if (!target.alreadyEvaluated && target.currentPeriod.isNotEmpty) ...[
          const Divider(height: AppSpacing.md),
          StarRatingRow(
            label: 'Chăm sóc trẻ',
            rating: careRating,
            onChanged: (v) => onCriterionChanged('care', v),
          ),
          StarRatingRow(
            label: 'Giảng dạy & hoạt động',
            rating: teachingRating,
            onChanged: (v) => onCriterionChanged('teaching', v),
          ),
          StarRatingRow(
            label: 'Giao tiếp phụ huynh',
            rating: communicationRating,
            onChanged: (v) => onCriterionChanged('communication', v),
          ),
          StarRatingRow(
            label: 'Đánh giá chung',
            rating: overallRating,
            onChanged: (v) => onCriterionChanged('overall', v),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: feedbackController,
            maxLines: 3,
            maxLength: 2000,
            decoration: const InputDecoration(
              labelText: 'Lời nhắn / góp ý tới giáo viên (tùy chọn)',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppPrimaryButton(
            label: 'Gửi phiếu đánh giá',
            icon: Icons.send_rounded,
            isLoading: isSubmitting,
            onPressed: onSubmit,
          ),
        ],
      ],
    );
  }
}
