import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/tuition_invoice.dart';

/// Thẻ hiển thị tóm tắt một hóa đơn học phí theo kỳ `MM-YYYY`.
///
/// Tái sử dụng [AppSectionCard] và [AppStatusBadge] từ `lib/shared/widgets/`.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({super.key, required this.invoice, this.onTap});

  final TuitionInvoice invoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      onTap: onTap,
      title: 'Kỳ học phí: ${invoice.period}',
      trailing: AppStatusBadge.fromStatus(
        status: invoice.status,
        label: invoice.statusLabel,
      ),
      children: [
        Text(
          'Phải đóng: ${SchoolDateUtils.formatCurrencyVnd(invoice.totalAmount)} • Đã đóng: ${SchoolDateUtils.formatCurrencyVnd(invoice.paidAmount)}',
          style: AppTextStyles.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Còn nợ: ${SchoolDateUtils.formatCurrencyVnd(invoice.remainingAmount)}',
          style: AppTextStyles.bodyLarge.copyWith(
            color: invoice.remainingAmount > 0
                ? AppColors.danger
                : AppColors.success,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (invoice.dueDate.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Hạn thanh toán: ${SchoolDateUtils.formatVietnameseDate(invoice.dueDate)}',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ],
    );
  }
}
