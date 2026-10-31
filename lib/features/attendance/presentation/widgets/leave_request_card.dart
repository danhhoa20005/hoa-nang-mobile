import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/student_leave_request.dart';
import 'attendance_status_badge.dart';

/// Thẻ hiển thị thông tin một đơn xin nghỉ học của học sinh ([StudentLeaveRequest]).
///
/// Tái sử dụng [AppSectionCard] từ `lib/shared/widgets/` và [AttendanceStatusBadge].
class LeaveRequestCard extends StatelessWidget {
  const LeaveRequestCard({super.key, required this.leaveRequest});

  /// Thực thể đơn xin nghỉ học cần hiển thị.
  final StudentLeaveRequest leaveRequest;

  @override
  Widget build(BuildContext context) {
    final startFormatted = SchoolDateUtils.formatVietnameseDate(
      leaveRequest.startDate,
    );
    final endFormatted = SchoolDateUtils.formatVietnameseDate(
      leaveRequest.endDate,
    );

    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      title: leaveRequest.studentName.isNotEmpty
          ? leaveRequest.studentName
          : 'Đơn xin nghỉ học',
      trailing: AttendanceStatusBadge(
        status: leaveRequest.status,
        label: leaveRequest.statusLabel,
      ),
      children: [
        Text(
          'Thời gian: $startFormatted – $endFormatted',
          style: AppTextStyles.labelMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('Lý do: ${leaveRequest.reason}', style: AppTextStyles.bodyMedium),
        if (leaveRequest.reviewNote.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Phản hồi: ${leaveRequest.reviewNote}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ],
    );
  }
}
