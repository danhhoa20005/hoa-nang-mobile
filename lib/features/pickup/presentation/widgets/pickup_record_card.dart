import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/pickup_record.dart';

/// Thẻ hiển thị thông tin một bản ghi lịch đón trẻ kèm nút Hủy hoặc Xác nhận bàn giao.
///
/// Tái sử dụng [AppSectionCard] và [AppStatusBadge] từ `lib/shared/widgets/`.
class PickupRecordCard extends StatelessWidget {
  const PickupRecordCard({
    super.key,
    required this.record,
    this.onCancel,
    this.onConfirm,
  });

  final PickupRecord record;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final dateText = SchoolDateUtils.formatVietnameseDate(record.pickupDate);
    final timeText = record.expectedPickupTime.isNotEmpty
        ? ' • Dự kiến: ${record.expectedPickupTime}'
        : '';
    final pickerMeta = <String>[
      if (record.pickerRelationship.isNotEmpty) record.pickerRelationship,
      if (record.pickerPhone.isNotEmpty) record.pickerPhone,
      if (record.vehiclePlate.isNotEmpty) 'Xe: ${record.vehiclePlate}',
    ].join(' • ');

    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      title: record.studentName.isNotEmpty
          ? record.studentName
          : 'Lịch đón ngày $dateText',
      trailing: AppStatusBadge.fromStatus(
        status: record.status,
        label: record.statusLabel,
      ),
      children: [
        Text('Ngày đón: $dateText$timeText', style: AppTextStyles.bodyMedium),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Người đón: ${record.pickerFullName}${pickerMeta.isNotEmpty ? ' ($pickerMeta)' : ''}',
          style: AppTextStyles.bodyLarge,
        ),
        if (record.note.isNotEmpty)
          Text('Ghi chú: ${record.note}', style: AppTextStyles.bodyMedium),
        if (record.pickupQrPayload.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Mã đối chiếu: ${record.pickupQrPayload}',
            style: AppTextStyles.labelMedium,
          ),
        ],
        if (record.isScheduled && (onCancel != null || onConfirm != null))
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onCancel != null)
                TextButton(
                  onPressed: onCancel,
                  child: const Text(
                    'Hủy lịch',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
              if (onConfirm != null)
                ElevatedButton(
                  onPressed: onConfirm,
                  child: const Text('Xác nhận bàn giao'),
                ),
            ],
          ),
      ],
    );
  }
}
