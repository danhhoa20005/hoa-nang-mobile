import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/student_transfer_record.dart';

/// Khu vực hiển thị lịch sử chuyển lớp của học sinh (`GET /api/students/:id/transfer-history`).
///
/// Tái sử dụng [AppSectionCard] từ `lib/shared/widgets/`.
class TransferHistorySection extends StatelessWidget {
  const TransferHistorySection({super.key, required this.records});

  final List<StudentTransferRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();

    return AppSectionCard(
      title: 'Lịch sử chuyển lớp',
      icon: Icons.swap_horiz_rounded,
      iconColor: AppColors.info,
      children: [
        ...records.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              '• ${SchoolDateUtils.formatVietnameseDate(item.effectiveDate)}: '
              'Từ lớp ${item.fromClassName} sang lớp ${item.toClassName}'
              '${item.reason.isNotEmpty ? " (${item.reason})" : ""}',
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }
}
