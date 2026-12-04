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
Future<void> showTuitionReceiptSheet(BuildContext context, {required String paymentId}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => sl<TuitionReceiptBloc>()..add(TuitionReceiptStarted(paymentId)),
      child: TuitionReceiptSheetBody(paymentId: paymentId),
    ),
  );
}

class TuitionReceiptSheetBody extends StatelessWidget {
  const TuitionReceiptSheetBody({super.key, required this.paymentId});

  final String paymentId;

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
                    onRetry: () => context.read<TuitionReceiptBloc>().add(TuitionReceiptStarted(paymentId)),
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
          InfoRow(icon: Icons.calendar_month_outlined, label: l10n.tuitionPeriodLabel, value: receipt.period),
        if (receipt.totalAmount > 0)
          InfoRow(
            icon: Icons.payments_outlined,
            label: l10n.tuitionTotalAmount,
            value: Formatters.money(receipt.totalAmount, locale),
          ),
        if (receipt.paidAmount > 0)
          InfoRow(
            icon: Icons.check_circle_outline,
            label: l10n.tuitionPaidAmount,
            value: Formatters.money(receipt.paidAmount, locale),
          ),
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
