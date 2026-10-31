import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../domain/entities/tuition_invoice.dart';
import '../bloc/tuition_bloc.dart';
import '../bloc/tuition_event.dart';
import '../bloc/tuition_state.dart';
import '../widgets/payment_history_list.dart';
import '../widgets/payment_receipt_dialog.dart';
import '../widgets/tuition_summary_banner.dart';

/// Biểu mẫu hiển thị chi tiết khoản thu, lịch sử thanh toán và điều chỉnh của hóa đơn ([InvoiceDetailForm]).
class InvoiceDetailForm extends StatelessWidget {
  const InvoiceDetailForm({super.key, required this.invoice});

  final TuitionInvoice invoice;

  String _formatFee(num amount, {bool isDiscount = false}) {
    final prefix = isDiscount && amount > 0 ? '-' : '';
    return '$prefix${SchoolDateUtils.formatCurrencyVnd(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TuitionBloc, TuitionState>(
      listenWhen: (previous, current) =>
          previous.activeReceipt != current.activeReceipt &&
          current.activeReceipt != null,
      listener: (context, state) {
        final receipt = state.activeReceipt;
        if (receipt != null) {
          PaymentReceiptDialog.show(context, receipt);
        }
      },
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TuitionSummaryBanner(
              totalAmount: invoice.totalAmount,
              paidAmount: invoice.paidAmount,
              remainingAmount: invoice.remainingAmount,
            ),
            const SizedBox(height: AppSpacing.md),
            AppSectionCard(
              title: 'Chi tiết khoản thu kỳ ${invoice.period}',
              icon: Icons.receipt_long_outlined,
              children: [
                AppKeyValueRow(
                  label: 'Học phí cơ bản',
                  value: _formatFee(invoice.tuitionBase),
                  alignEnd: true,
                ),
                AppKeyValueRow(
                  label: 'Tiền ăn bán trú',
                  value: _formatFee(invoice.mealFee),
                  alignEnd: true,
                ),
                AppKeyValueRow(
                  label: 'Phí xe đưa đón',
                  value: _formatFee(invoice.busFee),
                  alignEnd: true,
                ),
                AppKeyValueRow(
                  label: 'Phụ phí / Ngoại khóa',
                  value: _formatFee(invoice.extraFee),
                  alignEnd: true,
                ),
                if (invoice.discount > 0)
                  AppKeyValueRow(
                    label: 'Miễn giảm / Ưu đãi',
                    value: _formatFee(invoice.discount, isDiscount: true),
                    alignEnd: true,
                  ),
                if (invoice.note.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    'Ghi chú: ${invoice.note}',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.detailStatus == TuitionLoadStatus.loading ||
                state.detailStatus == TuitionLoadStatus.initial)
              const AppLoadingView(message: 'Đang tải lịch sử giao dịch...')
            else if (state.detailStatus == TuitionLoadStatus.failure)
              AppErrorView(
                message:
                    state.errorMessage ?? 'Không thể tải lịch sử giao dịch.',
                onRetry: () => context.read<TuitionBloc>().add(
                  InvoiceDetailRequested(invoice.id),
                ),
              )
            else
              PaymentHistoryList(
                payments: state.payments,
                adjustments: state.adjustments,
                onPaymentTap: (payment) {
                  if (payment.id.isNotEmpty) {
                    context.read<TuitionBloc>().add(
                      PaymentReceiptRequested(payment.id),
                    );
                  }
                },
              ),
          ],
        );
      },
    );
  }
}
