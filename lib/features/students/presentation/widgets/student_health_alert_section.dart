import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/student_health_info.dart';

/// Khu vực hiển thị cảnh báo sức khỏe, dị ứng và liên hệ khẩn cấp của trẻ.
///
/// Tái sử dụng [AppSectionCard] từ `lib/shared/widgets/`.
class StudentHealthAlertSection extends StatelessWidget {
  const StudentHealthAlertSection({super.key, required this.healthInfo});

  final StudentHealthInfo healthInfo;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: 'Lưu ý sức khỏe & Liên hệ khẩn cấp',
      icon: Icons.health_and_safety_outlined,
      iconColor: AppColors.danger,
      children: [
        if (healthInfo.allergies.isEmpty)
          const Text(
            'Dị ứng: Không có ghi nhận dị ứng.',
            style: AppTextStyles.bodyMedium,
          )
        else ...[
          const Text('Dị ứng cần lưu ý:', style: AppTextStyles.labelMedium),
          const SizedBox(height: AppSpacing.xxs),
          ...healthInfo.allergies.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(
                '• ${item.allergen} (Mức độ: ${item.severityLabel})${item.note.isNotEmpty ? " — ${item.note}" : ""}',
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ),
        ],
        if (healthInfo.diseaseName.isNotEmpty ||
            healthInfo.diseaseDescription.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Bệnh lý/Thuốc: ${healthInfo.diseaseName} ${healthInfo.diseaseDescription} ${healthInfo.diseaseMedication}',
            style: AppTextStyles.bodyMedium,
          ),
        ],
        const Divider(height: AppSpacing.lg),
        Text(
          'Liên hệ khẩn cấp: ${healthInfo.emergencyContactName.isEmpty ? "Chưa cập nhật" : healthInfo.emergencyContactName}'
          '${healthInfo.emergencyContactRelationship.isNotEmpty ? " (${healthInfo.emergencyContactRelationship})" : ""}'
          '${healthInfo.emergencyContactPhone.isNotEmpty ? " · ĐT: ${healthInfo.emergencyContactPhone}" : ""}',
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }
}
