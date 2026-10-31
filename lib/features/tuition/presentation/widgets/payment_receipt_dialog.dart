import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../domain/entities/payment_receipt.dart';

/// Hộp thoại hiển thị chi tiết Biên lai thanh toán học phí điện tử ([PaymentReceipt]).
class PaymentReceiptDialog extends StatelessWidget {
  const PaymentReceiptDialog({super.key, required this.receipt});

  final PaymentReceipt receipt;

  static Future<void> show(BuildContext context, PaymentReceipt receipt) {
    return showDialog<void>(
      context: context,
      builder: (_) => PaymentReceiptDialog(receipt: receipt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paidAtFormatted = SchoolDateUtils.formatVietnameseDateTime(
      receipt.paidAt,
    );

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.verified_outlined, color: AppColors.success),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Biên lai ${receipt.receiptNumber}',
              style: AppTextStyles.titleMedium,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (receipt.studentName.isNotEmpty)
            AppKeyValueRow(
              label: 'Học sinh',
              value: receipt.studentName,
              alignEnd: true,
            ),
          if (receipt.period.isNotEmpty)
            AppKeyValueRow(
              label: 'Kỳ học phí',
              value: receipt.period,
              alignEnd: true,
            ),
          AppKeyValueRow(
            label: 'Số tiền đã thu',
            value: SchoolDateUtils.formatCurrencyVnd(receipt.amount),
            alignEnd: true,
          ),
          AppKeyValueRow(
            label: 'Phương thức',
            value: receipt.paymentMethodLabel,
            alignEnd: true,
          ),
          AppKeyValueRow(
            label: 'Thời gian thu',
            value: paidAtFormatted,
            alignEnd: true,
          ),
          if (receipt.collectedByName.isNotEmpty)
            AppKeyValueRow(
              label: 'Người lập phiếu',
              value: receipt.collectedByName,
              alignEnd: true,
            ),
          if (receipt.note.isNotEmpty) ...[
            const Divider(),
            Text('Ghi chú: ${receipt.note}', style: AppTextStyles.bodyMedium),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
