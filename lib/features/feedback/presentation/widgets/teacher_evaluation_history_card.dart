import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/teacher_evaluation.dart';

/// Thẻ hiển thị một phiếu đánh giá giáo viên chủ nhiệm đã gửi (`TeacherEvaluationHistoryCard`).
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class TeacherEvaluationHistoryCard extends StatelessWidget {
  const TeacherEvaluationHistoryCard({super.key, required this.record});

  final TeacherEvaluationRecord record;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: 'Kỳ đánh giá: ${record.period}',
      icon: Icons.verified_outlined,
      iconColor: AppColors.primary,
      trailing: AppStatusBadge.fromStatus(
        status: 'approved',
        label: '${record.overallRating}/5 sao',
      ),
      children: [
        AppKeyValueRow(
          label: 'Chăm sóc trẻ',
          value: '${record.careRating}/5 sao',
        ),
        AppKeyValueRow(
          label: 'Giảng dạy & hoạt động',
          value: '${record.teachingRating}/5 sao',
        ),
        AppKeyValueRow(
          label: 'Phối hợp phụ huynh',
          value: '${record.communicationRating}/5 sao',
        ),
        AppKeyValueRow(
          label: 'Ngày gửi',
          value: SchoolDateUtils.formatVietnameseDateTime(record.createdAt),
        ),
        if (record.feedback.trim().isNotEmpty)
          AppKeyValueRow(label: 'Nhận xét', value: record.feedback),
      ],
    );
  }
}
