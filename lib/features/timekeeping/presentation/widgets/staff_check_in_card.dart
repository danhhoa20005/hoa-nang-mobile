import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_section_card.dart';

/// Thẻ thao tác chấm công nhanh trong ngày và lối tắt gửi đơn điều chỉnh (`StaffCheckInCard`).
class StaffCheckInCard extends StatelessWidget {
  const StaffCheckInCard({
    super.key,
    required this.noteController,
    required this.isSubmitting,
    required this.onCheckIn,
    required this.onOpenCorrection,
  });

  final TextEditingController noteController;
  final bool isSubmitting;
  final VoidCallback onCheckIn;
  final VoidCallback onOpenCorrection;

  @override
  Widget build(BuildContext context) {
    final today = SchoolDateUtils.formatVietnameseDate(
      SchoolDateUtils.todayWorkDateKey(),
    );
    return AppSectionCard(
      title: 'Chấm công ngày $today',
      icon: Icons.fingerprint_rounded,
      iconColor: AppColors.primary,
      children: [
        TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Ghi chú ca làm việc hôm nay (tùy chọn)',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppPrimaryButton(
          label: 'Chấm công vào ca hôm nay',
          icon: Icons.touch_app_rounded,
          isLoading: isSubmitting,
          onPressed: onCheckIn,
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onOpenCorrection,
            icon: const Icon(Icons.edit_calendar_outlined, size: 18),
            label: const Text('Gửi đơn chấm công bù / điều chỉnh'),
          ),
        ),
      ],
    );
  }
}
