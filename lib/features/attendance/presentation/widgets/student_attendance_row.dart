import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/attendance_draft_item.dart';
import '../../domain/entities/attendance_record.dart';
import 'attendance_status_badge.dart';

/// Hàng hiển thị thông tin điểm danh của một học sinh (chế độ lịch sử hoặc điểm danh lớp)
/// với lưới 2x2 nút chọn trạng thái cân đối trên điện thoại.
class StudentAttendanceRow extends StatelessWidget {
  const StudentAttendanceRow({
    super.key,
    this.record,
    this.draftItem,
    this.onStatusChanged,
  });

  const StudentAttendanceRow.history({
    super.key,
    required AttendanceRecord this.record,
  }) : draftItem = null,
       onStatusChanged = null;

  const StudentAttendanceRow.draft({
    super.key,
    required AttendanceDraftItem this.draftItem,
    required this.onStatusChanged,
  }) : record = null;

  final AttendanceRecord? record;
  final AttendanceDraftItem? draftItem;
  final ValueChanged<String>? onStatusChanged;

  Widget _statusChip(String code, String label, String activeStatus) {
    final isSelected = activeStatus == code;
    final (fg, bg) = switch (code) {
      'present' => (AppColors.success, AppColors.successLight),
      'late' => (AppColors.warning, AppColors.warningLight),
      'absent_permission' => (AppColors.primary, AppColors.primaryLight),
      _ => (AppColors.danger, AppColors.dangerLight),
    };

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        onTap: onStatusChanged == null ? null : () => onStatusChanged!(code),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: isSelected ? bg : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(
              color: isSelected ? fg : AppColors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMedium.copyWith(
              color: isSelected ? fg : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (draftItem != null) return _buildDraftRow(draftItem!);
    if (record != null) return _buildHistoryRow(record!);
    return const SizedBox.shrink();
  }

  Widget _buildHistoryRow(AttendanceRecord item) {
    final dateText = SchoolDateUtils.formatVietnameseDate(
      item.attendanceDateKey.isNotEmpty
          ? item.attendanceDateKey
          : item.attendDate,
    );
    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      title: 'Ngày $dateText',
      trailing: AttendanceStatusBadge(
        status: item.status,
        label: item.statusLabel,
      ),
      children: [
        if (item.note.isNotEmpty)
          Text('Ghi chú: ${item.note}', style: AppTextStyles.bodyMedium),
      ],
    );
  }

  Widget _buildDraftRow(AttendanceDraftItem item) {
    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      title: item.studentName,
      trailing: item.studentCode.isNotEmpty
          ? Text(item.studentCode, style: AppTextStyles.labelMedium)
          : null,
      children: [
        Row(
          children: [
            _statusChip('present', 'Có mặt', item.status),
            const SizedBox(width: AppSpacing.xs),
            _statusChip('late', 'Đi muộn', item.status),
            const SizedBox(width: AppSpacing.xs),
            _statusChip('absent_permission', 'Có phép', item.status),
            const SizedBox(width: AppSpacing.xs),
            _statusChip('absent', 'Vắng', item.status),
          ],
        ),
      ],
    );
  }
}
