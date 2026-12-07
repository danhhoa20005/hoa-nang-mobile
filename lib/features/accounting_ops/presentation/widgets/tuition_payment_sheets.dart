import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

export 'tuition_adjust_sheet.dart';

/// Các hành động có thể mở từ 1 hóa đơn học phí.
enum InvoiceActionChoice { collect, adjust, receipt }

/// Bottom sheet chọn hành động trên một hóa đơn học phí.
Future<InvoiceActionChoice?> showInvoiceActionsSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  required bool isPeriodClosed,
}) {
  return showAppBottomSheet<InvoiceActionChoice>(
    context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(invoice.studentName, style: Theme.of(ctx).textTheme.titleMedium),
            Text(
              l10n.acctClassPeriodSubtitle(invoice.className, invoice.period),
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            MoneyRow(label: l10n.acctKpiTotalBilled, value: Formatters.money(invoice.totalAmount)),
            MoneyRow(label: l10n.acctCollectedShort, value: Formatters.money(invoice.paidAmount)),
            MoneyRow(
              label: l10n.acctRemainingToCollect,
              value: Formatters.money(invoice.remainingAmount),
              emphasize: true,
            ),
            const SizedBox(height: AppSpacing.md),
            if (invoice.canCollect)
              AppButton(
                label: isPeriodClosed ? l10n.acctRecordPaymentClosed : l10n.acctRecordPayment,
                icon: Icons.payments_outlined,
                onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.collect),
              ),
            if (invoice.canCollect) const SizedBox(height: AppSpacing.xs),
            if (invoice.canAdjust)
              AppButton(
                label: l10n.acctAdjustDiscountSurcharge,
                icon: Icons.tune_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.adjust),
              ),
            if (invoice.canAdjust) const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.acctViewPaymentsAndReceipts,
              icon: Icons.receipt_long_outlined,
              variant: AppButtonVariant.tonal,
              onPressed: () => Navigator.of(ctx).pop(InvoiceActionChoice.receipt),
            ),
          ],
        ),
      );
    },
  );
}

Widget _sheetBody(BuildContext context, List<Widget> children) => Padding(
  padding: EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.xs,
    AppSpacing.lg,
    MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
  ),
  child: SingleChildScrollView(
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  ),
);

AccountantTuitionBloc? _tryReadTuitionBloc(BuildContext context) {
  try {
    return context.read<AccountantTuitionBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Bottom sheet ghi nhận thanh toán học phí (`POST /finance/payment` kèm `Idempotency-Key` ghim phiên & **Lucian #462**).
Future<RecordPaymentInput?> showRecordPaymentSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  AccountantTuitionBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? _tryReadTuitionBloc(context);
  return showAppBottomSheet<RecordPaymentInput>(
    context,
    builder: (_) =>
        _RecordPaymentForm(invoice: invoice, bloc: resolvedBloc, pinnedIdempotencyKey: pinnedIdempotencyKey),
  );
}

class _RecordPaymentForm extends StatefulWidget {
  const _RecordPaymentForm({required this.invoice, this.bloc, this.pinnedIdempotencyKey});
  final AccountantInvoice invoice;
  final AccountantTuitionBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_RecordPaymentForm> createState() => _RecordPaymentFormState();
}

class _RecordPaymentFormState extends State<_RecordPaymentForm> {
  late String _idempotencyKey;
  String? _lastSubmittedSignature;
  late final _amountCtrl = TextEditingController(text: '${widget.invoice.remainingAmount}');
  final _txnRefCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) return false;
    return _method == 'cash' || _txnRefCtrl.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    // SECURITY: Tạo và ghim DUY NHẤT 1 Idempotency-Key cho cả phiên modal; KHÔNG tạo mới khi retry.
    _idempotencyKey = widget.pinnedIdempotencyKey ?? generateIdempotencyKey();
    _amountCtrl.addListener(_refreshValidity);
    _txnRefCtrl.addListener(_refreshValidity);
  }

  void _refreshValidity() {
    if (mounted) setState(() => _error = null);
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  @override
  void dispose() {
    _amountCtrl.removeListener(_refreshValidity);
    _txnRefCtrl.removeListener(_refreshValidity);
    _amountCtrl.dispose();
    _txnRefCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) {
      return _failValidation(l10n.acctErrPaymentRange(Formatters.money(widget.invoice.remainingAmount)));
    }
    if (_method != 'cash' && _txnRefCtrl.text.trim().isEmpty) {
      return _failValidation(l10n.acctErrNonCashRefRequired);
    }
    final cleanRef = _method == 'cash' ? '' : _txnRefCtrl.text.trim();
    final cleanNote = _noteCtrl.text.trim();
    final signature = '${widget.invoice.id}|$amount|$_method|$cleanRef|$cleanNote';
    if (widget.pinnedIdempotencyKey == null &&
        _lastSubmittedSignature != null &&
        _lastSubmittedSignature != signature) {
      _idempotencyKey = generateIdempotencyKey();
    }
    _lastSubmittedSignature = signature;
    final input = RecordPaymentInput(
      invoiceId: widget.invoice.id,
      amount: amount,
      method: _method,
      txnRef: cleanRef,
      note: cleanNote,
      idempotencyKey: _idempotencyKey,
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      bloc.add(AccountantTuitionPaymentRecorded(input));
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool submitting = false}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _sheetBody(context, [
      Text(l10n.acctRecordPayment, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text(
        l10n.acctStudentRemainingSubtitle(widget.invoice.studentName, Formatters.money(widget.invoice.remainingAmount)),
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: AppSpacing.sm),
      LucianInlineAlert(
        tone: LucianAlertTone.info,
        icon: Icons.verified_user_outlined,
        title: l10n.acctIdempotentPaymentTitle,
        message: l10n.acctIdempotentRetryMsg,
      ),
      const SizedBox(height: AppSpacing.sm),
      AppTextField(
        label: l10n.acctAmountPaidVndField,
        controller: _amountCtrl,
        keyboardType: TextInputType.number,
        prefixIcon: Icons.payments_outlined,
      ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final m in const ['cash', 'bank_transfer', 'ewallet'])
            AppFilterChip(
              label: AccountingStatusHelpers.paymentMethodLabel(m),
              selected: _method == m,
              onSelected: (_) => setState(() {
                _method = m;
                _error = null;
              }),
            ),
        ],
      ),
      if (_method != 'cash') ...[
        const SizedBox(height: AppSpacing.sm),
        AppTextField(label: l10n.acctBankQrRefRequiredField, controller: _txnRefCtrl, prefixIcon: Icons.tag_rounded),
      ],
      const SizedBox(height: AppSpacing.sm),
      AppTextField(label: l10n.acctNoteOptionalField, controller: _noteCtrl, maxLines: 2),
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.xs),
        AppInlineErrorText(message: _error!),
      ] else if (!_canConfirm) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          _method != 'cash' ? l10n.acctSlideUnlockPaymentRefHint : l10n.acctSlideUnlockPaymentHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      LucianSlideConfirm(
        key: ValueKey('pay-slide-$_slideReset'),
        label: l10n.acctSlideConfirmPayment,
        confirmedLabel: l10n.acctSlideSubmittingPayment,
        enabled: _canConfirm && !submitting,
        onConfirmed: _submit,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) return _buildBody(context);
    return BlocConsumer<AccountantTuitionBloc, AccountantTuitionState>(
      bloc: bloc,
      listenWhen: (a, b) =>
          a.submitStatus != b.submitStatus ||
          (b.submitStatus == SubmitStatus.failure && a.submitFailure != b.submitFailure),
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure && mounted) {
          _failValidation(
            state.submitFailure != null
                ? failureMessage(context.l10n, state.submitFailure!)
                : context.l10n.acctPaymentFailedFallback,
          );
        }
      },
      builder: (context, state) => _buildBody(context, submitting: state.submitStatus == SubmitStatus.submitting),
    );
  }
}
