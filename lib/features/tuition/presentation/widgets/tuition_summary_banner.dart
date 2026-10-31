import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_section_card.dart';

/// Bảng tổng hợp học phí chuẩn điện thoại: tách hàng Tổng phải thu phía trên
/// và 2 cột Đã thu / Còn nợ phía dưới để số tiền VND không bao giờ bị ép tràn dòng.
class TuitionSummaryBanner extends StatelessWidget {
  const TuitionSummaryBanner({
    super.key,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
  });

  final num totalAmount;
  final num paidAmount;
  final num remainingAmount;

  Widget _buildStatBox({
    required String label,
    required String value,
    required Color fgColor,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.labelMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasDebt = remainingAmount > 0;

    return AppSectionCard(
      kicker: 'TỔNG HỢP HỌC PHÍ',
      title: 'Tình hình thanh toán kỳ học',
      icon: Icons.account_balance_wallet_outlined,
      iconColor: AppColors.primary,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tổng phải thu', style: AppTextStyles.bodyLarge),
              Text(
                SchoolDateUtils.formatCurrencyVnd(totalAmount),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: isDark ? Colors.white : AppColors.primaryDark,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _buildStatBox(
              label: 'Đã đóng',
              value: SchoolDateUtils.formatCurrencyVnd(paidAmount),
              fgColor: AppColors.success,
              bgColor: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.successLight,
            ),
            const SizedBox(width: AppSpacing.sm),
            _buildStatBox(
              label: 'Còn nợ',
              value: SchoolDateUtils.formatCurrencyVnd(remainingAmount),
              fgColor: hasDebt ? AppColors.danger : AppColors.success,
              bgColor: isDark
                  ? AppColors.darkSurfaceVariant
                  : (hasDebt ? AppColors.dangerLight : AppColors.successLight),
            ),
          ],
        ),
      ],
    );
  }
}
