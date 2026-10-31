import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/classroom_dietary_alert.dart';

/// Khối cảnh báo dị ứng & chế độ ăn đặc biệt của lớp học (`DietaryAlertBanner`).
///
/// Hiển thị cho Giáo viên để đối chiếu trước giờ chia suất ăn trên lớp.
class DietaryAlertBanner extends StatelessWidget {
  const DietaryAlertBanner({super.key, required this.alert});

  final ClassroomDietaryAlert alert;

  @override
  Widget build(BuildContext context) {
    if (!alert.hasAlerts) return const SizedBox.shrink();

    return AppSectionCard(
      title: 'Cảnh báo dị ứng & Chế độ ăn (${alert.alerts.length} trẻ)',
      icon: Icons.health_and_safety_outlined,
      iconColor: AppColors.danger,
      children: [
        if (alert.blockedAllergens.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              'Dị nguyên cấm đưa vào thực đơn chung: ${alert.blockedAllergens.join(", ")}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        for (final item in alert.alerts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Text(
              '• ${item.studentName}: '
              '${item.allergens.isNotEmpty ? "Dị ứng (${item.allergens.join(", ")})" : ""}'
              '${item.medicalNote.isNotEmpty ? " — Bệnh lý: ${item.medicalNote}" : ""}',
              style: AppTextStyles.bodyMedium,
            ),
          ),
      ],
    );
  }
}
