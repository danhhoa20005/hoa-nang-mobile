import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_receipt_bloc.dart';
import 'tuition_cards.dart';

/// Mở bottom sheet hiển thị biên lai thu tiền (`GET /finance/receipt/:paymentId`).
Future<void> showTuitionReceiptSheet(
  BuildContext context, {
  required String paymentId,
  required String expectedInvoiceId,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider(
      create: (_) =>
          sl<TuitionReceiptBloc>()..add(TuitionReceiptStarted(paymentId, expectedInvoiceId: expectedInvoiceId)),
      child: TuitionReceiptSheetBody(paymentId: paymentId, expectedInvoiceId: expectedInvoiceId),
    ),
  );
}

class TuitionReceiptSheetBody extends StatelessWidget {
  const TuitionReceiptSheetBody({super.key, required this.paymentId, this.expectedInvoiceId});

  final String paymentId;
  final String? expectedInvoiceId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.tuitionReceiptTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              BlocBuilder<TuitionReceiptBloc, TuitionReceiptState>(
                builder: (context, state) => switch (state.status) {
                  LoadStatus.initial ||
                  LoadStatus.loading => const AppSkeleton(lines: 4, showAvatar: false, itemCount: 1),
                  LoadStatus.failure when state.failure != null => AppErrorState(
                    failure: state.failure!,
                    onRetry: () => context.read<TuitionReceiptBloc>().add(
                      TuitionReceiptStarted(paymentId, expectedInvoiceId: expectedInvoiceId),
                    ),
                  ),
                  LoadStatus.success when state.receipt != null => _ReceiptContent(receipt: state.receipt!),
                  _ => const SizedBox.shrink(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({required this.receipt});

  final TuitionReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final feeLines = <(IconData, String, String)>[
      if (receipt.tuitionBase > 0)
        (Icons.school_outlined, l10n.tuitionBaseFee, Formatters.money(receipt.tuitionBase, locale)),
      if (receipt.mealFee > 0)
        (Icons.restaurant_outlined, l10n.tuitionMealFee, Formatters.money(receipt.mealFee, locale)),
      if (receipt.busFee > 0)
        (Icons.directions_bus_outlined, l10n.tuitionBusFee, Formatters.money(receipt.busFee, locale)),
      if (receipt.extraFee > 0)
        (Icons.add_box_outlined, l10n.tuitionExtraFee, Formatters.money(receipt.extraFee, locale)),
      for (final item in receipt.additionalItems)
        if (item.amount > 0) (Icons.list_alt_outlined, item.name, Formatters.money(item.amount, locale)),
      if (receipt.discount > 0)
        (Icons.discount_outlined, l10n.tuitionDiscount, '-${Formatters.money(receipt.discount, locale)}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: LucianRollingMetric(
            value: Formatters.money(receipt.amount, locale),
            style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (receipt.receiptNumber.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: InfoRow(
                  icon: Icons.confirmation_number_outlined,
                  label: l10n.tuitionReceiptNumber,
                  value: receipt.receiptNumber,
                ),
              ),
              LucianCopyButton(text: receipt.receiptNumber, tooltip: l10n.tuitionCopyReceiptNumber),
            ],
          ),
        InfoRow(
          icon: Icons.access_time_rounded,
          label: l10n.tuitionReceiptPaidAt,
          value: Formatters.dateTime(receipt.paidAt, locale),
        ),
        InfoRow(
          icon: Icons.account_balance_outlined,
          label: l10n.tuitionReceiptMethod,
          value: paymentMethodLabel(context, receipt.method),
        ),
        if (receipt.txnRef.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: InfoRow(icon: Icons.tag_rounded, label: l10n.tuitionReceiptTxnRef, value: receipt.txnRef),
              ),
              LucianCopyButton(text: receipt.txnRef, tooltip: l10n.tuitionCopyTxnRef),
            ],
          ),
        const Divider(height: AppSpacing.lg),
        if (receipt.studentName.isNotEmpty)
          InfoRow(icon: Icons.person_outline, label: l10n.tuitionReceiptStudent, value: receipt.studentName),
        if (receipt.className.isNotEmpty)
          InfoRow(icon: Icons.groups_outlined, label: l10n.tuitionReceiptClass, value: receipt.className),
        if (receipt.period.isNotEmpty)
          InfoRow(
            icon: Icons.calendar_month_outlined,
            label: l10n.tuitionPeriodLabel,
            value: Formatters.period(receipt.period),
          ),
        InfoRow(
          icon: Icons.payments_outlined,
          label: l10n.tuitionTotalAmount,
          value: Formatters.money(receipt.totalAmount, locale),
        ),
        InfoRow(
          icon: Icons.check_circle_outline,
          label: l10n.tuitionPaidAmount,
          value: Formatters.money(receipt.paidAmount, locale),
        ),
        if (feeLines.isNotEmpty) ...[
          const Divider(height: AppSpacing.lg),
          Text(l10n.tuitionBreakdownTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          for (final (icon, label, value) in feeLines) InfoRow(icon: icon, label: label, value: value),
        ],
        if (receipt.note.isNotEmpty) ...[
          const Divider(height: AppSpacing.lg),
          Text(l10n.commonNote, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(receipt.note, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}
