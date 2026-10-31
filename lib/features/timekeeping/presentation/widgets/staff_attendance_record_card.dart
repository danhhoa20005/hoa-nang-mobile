import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/timekeeping_record.dart';

/// Thẻ hiển thị một bản ghi ngày công của nhân sự (`StaffAttendanceRecordCard`).
class StaffAttendanceRecordCard extends StatelessWidget {
  const StaffAttendanceRecordCard({super.key, required this.record});

  final StaffAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title:
          'Ngày công: ${SchoolDateUtils.formatVietnameseDate(record.workDate)}',
      icon: Icons.access_time_rounded,
      iconColor: AppColors.secondary,
      trailing: AppStatusBadge.fromStatus(
        status: record.hasCheckedIn ? 'present' : 'pending',
        label: record.hasCheckedIn ? 'Đã chấm công' : 'Chưa ghi nhận',
      ),
      children: [
        if (record.shiftName.isNotEmpty)
          AppKeyValueRow(label: 'Ca làm việc', value: record.shiftName),
        AppKeyValueRow(
          label: 'Giờ vào ca',
          value: SchoolDateUtils.formatVietnameseDateTime(record.checkInTime),
        ),
        if (record.checkOutTime != null)
          AppKeyValueRow(
            label: 'Giờ tan ca',
            value: SchoolDateUtils.formatVietnameseDateTime(
              record.checkOutTime,
            ),
          ),
        if (record.lateMinutes != null && record.lateMinutes! > 0)
          AppKeyValueRow(
            label: 'Đi muộn',
            value: '${record.lateMinutes} phút',
            valueColor: AppColors.warning,
          ),
        if (record.note.trim().isNotEmpty)
          AppKeyValueRow(label: 'Ghi chú', value: record.note),
      ],
    );
  }
}
