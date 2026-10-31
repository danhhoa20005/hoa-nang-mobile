import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/staff_leave_request.dart';

/// Thẻ hiển thị một đơn xin nghỉ phép của nhân sự (`StaffLeaveRequestCard`).
class StaffLeaveRequestCard extends StatelessWidget {
  const StaffLeaveRequestCard({super.key, required this.item});

  final StaffLeaveRequestItem item;

  @override
  Widget build(BuildContext context) {
    final startLabel = SchoolDateUtils.formatVietnameseDate(item.startDate);
    final endLabel = SchoolDateUtils.formatVietnameseDate(item.endDate);

    return AppSectionCard(
      title: '${item.leaveTypeLabel} (${item.totalDays} ngày)',
      icon: Icons.event_busy_outlined,
      iconColor: AppColors.primary,
      trailing: AppStatusBadge.fromStatus(
        status: item.status,
        label: item.statusLabel,
      ),
      children: [
        AppKeyValueRow(
          label: 'Thời gian nghỉ',
          value: '$startLabel → $endLabel',
        ),
        AppKeyValueRow(label: 'Lý do', value: item.reason),
        if (item.rejectionReason.isNotEmpty)
          AppKeyValueRow(
            label: 'Phản hồi duyệt',
            value: item.rejectionReason,
            valueColor: AppColors.danger,
          ),
      ],
    );
  }
}
