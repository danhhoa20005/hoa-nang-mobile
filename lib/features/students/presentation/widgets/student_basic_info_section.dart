import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/student_detail.dart';

/// Khu vực hiển thị thông tin cơ bản của học sinh trong `StudentDetailForm`.
///
/// Sắp xếp hàng Mã HS + Huy hiệu trạng thái ở trên và Avatar + Họ tên ở dưới
/// để họ tên học sinh hiển thị trọn chiều ngang màn hình điện thoại.
class StudentBasicInfoSection extends StatelessWidget {
  const StudentBasicInfoSection({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final summary = detail.summary;
    final codeLabel = summary.studentCode.isEmpty
        ? 'CHƯA CẤP MÃ'
        : summary.studentCode.toUpperCase();

    return AppSectionCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'MÃ HS: $codeLabel',
                style: AppTextStyles.kicker.copyWith(color: AppColors.primary),
              ),
            ),
            AppStatusBadge.fromStatus(
              status: summary.status,
              label: summary.statusLabel,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            AppAvatar(fullName: summary.fullName, radius: 26),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(summary.fullName, style: AppTextStyles.headlineMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    summary.className.isEmpty
                        ? 'Chưa xếp lớp'
                        : summary.className,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: AppSpacing.lg),
        AppKeyValueRow(
          label: 'Ngày sinh',
          labelWidth: 112,
          value: SchoolDateUtils.formatVietnameseDate(summary.birthDate),
        ),
        AppKeyValueRow(
          label: 'Giới tính',
          labelWidth: 112,
          value: summary.genderLabel,
        ),
        AppKeyValueRow(
          label: 'Ngày nhập học',
          labelWidth: 112,
          value: SchoolDateUtils.formatVietnameseDate(summary.admissionDate),
        ),
        if (detail.schoolYear.isNotEmpty)
          AppKeyValueRow(
            label: 'Năm học',
            labelWidth: 112,
            value: detail.schoolYear,
          ),
        if (detail.address.isNotEmpty)
          AppKeyValueRow(
            label: 'Địa chỉ',
            labelWidth: 112,
            value: detail.address,
          ),
      ],
    );
  }
}
