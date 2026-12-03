import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Phân mục 3 của Tab Học phí: Quản lý yêu cầu hoàn học phí và chi trả khoản đã duyệt.
class TuitionRefundsTab extends StatelessWidget {
  const TuitionRefundsTab({
    super.key,
    required this.state,
    required this.onCreateRefund,
    required this.onPayRefund,
    this.onTapRefund,
  });

  final AccountantTuitionState state;
  final VoidCallback onCreateRefund;
  final ValueChanged<TuitionRefundEntry> onPayRefund;
  final ValueChanged<TuitionRefundEntry>? onTapRefund;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final canCreate = state.refundableInvoices.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Yêu cầu hoàn học phí (${state.refundRequests.length})', style: theme.textTheme.titleMedium),
            ),
            AppButton(
              label: 'Tạo đề nghị',
              icon: Icons.add_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: canCreate ? onCreateRefund : null,
            ),
          ],
        ),
        if (!canCreate) ...[
          const SizedBox(height: AppSpacing.xs),
          const AppNoticeBanner(
            tone: StatusTone.info,
            message: 'Chỉ có thể lập yêu cầu hoàn học phí cho hóa đơn đã phát sinh thu tiền trong kỳ đang xem.',
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (state.refundRequests.isEmpty)
          const AppEmptyState(
            title: 'Chưa có yêu cầu hoàn học phí',
            message: 'Các yêu cầu chờ duyệt hoặc đã được Ban Giám hiệu phê duyệt sẽ hiển thị tại đây.',
            icon: Icons.currency_exchange_rounded,
          )
        else
          for (final refund in state.refundRequests) ...[
            _RefundCard(
              refund: refund,
              isPeriodClosed: isClosed,
              semantic: semantic,
              onPay: () => onPayRefund(refund),
              onTap: onTapRefund == null ? null : () => onTapRefund!(refund),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _RefundCard extends StatelessWidget {
  const _RefundCard({
    required this.refund,
    required this.isPeriodClosed,
    required this.semantic,
    required this.onPay,
    this.onTap,
  });

  final TuitionRefundEntry refund;
  final bool isPeriodClosed;
  final SemanticColors semantic;
  final VoidCallback onPay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, tone, icon) = AccountingStatusHelpers.requestStatus(refund.status);
    // SECURITY: Nút chi trả CHỈ bật khi Ban Giám hiệu đã phê duyệt (`approved`) và kỳ đang mở.
    final canPayNow = refund.canPay && !isPeriodClosed;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              refund.studentName.isEmpty ? 'Hóa đơn #${refund.invoiceId}' : refund.studentName,
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              '${refund.className}${refund.period.isNotEmpty ? ' · Kỳ ${refund.period}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyRow(
            label: 'Số tiền hoàn',
            value: Formatters.money(refund.amount),
            emphasize: true,
            valueColor: semantic.danger,
          ),
          Text('Lý do: ${refund.reason}', style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Người đề nghị: ${refund.requestedByName}${refund.reviewedByName.isNotEmpty ? ' · Duyệt bởi: ${refund.reviewedByName}' : ''}',
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          if (refund.reviewNote.isNotEmpty)
            Text(
              'Ghi chú duyệt: ${refund.reviewNote}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          if (refund.status == 'approved') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: isPeriodClosed ? 'Kỳ kế toán đã khóa' : 'Chi trả hoàn phí',
              icon: Icons.payments_outlined,
              onPressed: canPayNow ? onPay : null,
            ),
          ],
        ],
      ),
    );
  }
}
