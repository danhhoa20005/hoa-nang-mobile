import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../domain/entities/invoice_adjustment.dart';
import '../../domain/entities/payment_record.dart';

/// Danh sách hiển thị lịch sử các lần đóng tiền và điều chỉnh của một hóa đơn học phí.
class PaymentHistoryList extends StatelessWidget {
  const PaymentHistoryList({
    super.key,
    required this.payments,
    required this.adjustments,
    this.onPaymentTap,
  });

  final List<PaymentRecord> payments;
  final List<InvoiceAdjustment> adjustments;
  final ValueChanged<PaymentRecord>? onPaymentTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Lịch sử thanh toán', style: AppTextStyles.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        if (payments.isEmpty)
          const Text(
            'Chưa có giao dịch thanh toán nào cho hóa đơn này.',
            style: AppTextStyles.bodyMedium,
          )
        else
          ...payments.map((payment) {
            final paidDate = SchoolDateUtils.formatVietnameseDateTime(
              payment.paidAt,
            );
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: ListTile(
                leading: const Icon(
                  Icons.payments_outlined,
                  color: AppColors.success,
                ),
                title: Text(
                  '${SchoolDateUtils.formatCurrencyVnd(payment.amount)} (${payment.paymentMethodLabel})',
                  style: AppTextStyles.titleMedium,
                ),
                subtitle: Text(
                  'Thời gian: $paidDate${payment.collectedByName.isNotEmpty ? ' • Thu ngân: ${payment.collectedByName}' : ''}${payment.note.isNotEmpty ? '\nGhi chú: ${payment.note}' : ''}',
                  style: AppTextStyles.bodyMedium,
                ),
                trailing: onPaymentTap != null
                    ? const Tooltip(
                        message: 'Xem biên lai điện tử',
                        child: Icon(Icons.receipt_outlined, size: 20),
                      )
                    : null,
                onTap: onPaymentTap != null
                    ? () => onPaymentTap!(payment)
                    : null,
              ),
            );
          }),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Lịch sử điều chỉnh khoản thu',
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        if (adjustments.isEmpty)
          const Text(
            'Không có điều chỉnh khoản thu nào.',
            style: AppTextStyles.bodyMedium,
          )
        else
          ...adjustments.map((adj) {
            final adjDate = SchoolDateUtils.formatVietnameseDateTime(
              adj.createdAt,
            );
            final prefix = adj.deltaAmount > 0 ? '+' : '';
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: ListTile(
                leading: const Icon(Icons.tune_outlined, color: AppColors.info),
                title: Text(
                  '$prefix${SchoolDateUtils.formatCurrencyVnd(adj.deltaAmount)}',
                  style: AppTextStyles.titleMedium,
                ),
                subtitle: Text(
                  'Lý do: ${adj.reason.isNotEmpty ? adj.reason : 'Điều chỉnh'} • $adjDate',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            );
          }),
      ],
    );
  }
}
