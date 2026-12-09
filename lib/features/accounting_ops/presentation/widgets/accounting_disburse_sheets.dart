import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet giải ngân chi mua sắm (`POST /finance/expenses`) đã tăng cường bảo mật `AC06`:
/// ghim DUY NHẤT 1 `Idempotency-Key` UUID trong `initState` suốt phiên modal và yêu cầu [LucianSlideConfirm].
Future<RecordPurchaseExpenseInput?> showHardenedPurchaseExpenseSheet(
  BuildContext context, {
  required ExpenseOrderItem order,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final l10n = context.l10n;
  return showAppBottomSheet<RecordPurchaseExpenseInput>(
    context,
    builder: (_) => _DisburseModalShell<RecordPurchaseExpenseInput>(
      title: l10n.acctRecordPurchaseExpense,
      subtitle: l10n.acctPoDisburseSubtitle(
        order.orderCode,
        order.supplierName,
        Formatters.money(order.remainingAmount),
      ),
      slideLabel: l10n.acctSlideConfirmPurchase,
      confirmedLabel: l10n.acctSlideSubmittingPurchase,
      maxAmount: order.remainingAmount,
      showAmountField: true,
      bloc: bloc,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
      buildInput:
          ({
            required amount,
            required paidAt,
            required method,
            required doc,
            required ref,
            required note,
            required key,
          }) => RecordPurchaseExpenseInput(
            orderId: order.id,
            amount: amount,
            paidAt: paidAt,
            method: method,
            documentNumber: doc,
            transactionRef: ref,
            note: note,
            idempotencyKey: key,
          ),
      onDispatch: (b, input) => b.add(AccountantPurchaseExpenseRecorded(input)),
    ),
  );
}

/// Bottom sheet giải ngân chi vận hành (`POST /finance/operating-expenses`) đã tăng cường bảo mật `AC06`:
/// ghim DUY NHẤT 1 `Idempotency-Key` UUID trong `initState` suốt phiên modal và yêu cầu [LucianSlideConfirm].
Future<RecordOperatingExpenseInput?> showHardenedOperatingExpenseSheet(
  BuildContext context, {
  required OperatingExpenseRequestItem request,
  AccountantExpensesBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final l10n = context.l10n;
  return showAppBottomSheet<RecordOperatingExpenseInput>(
    context,
    builder: (_) => _DisburseModalShell<RecordOperatingExpenseInput>(
      title: l10n.acctRecordApprovedOperatingTitle,
      subtitle: '${request.payee} · ${Formatters.money(request.amount)}',
      slideLabel: l10n.acctSlideConfirmOperating,
      confirmedLabel: l10n.acctSlideSubmittingOperating,
      maxAmount: request.amount,
      showAmountField: false,
      bloc: bloc,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
      buildInput:
          ({
            required amount,
            required paidAt,
            required method,
            required doc,
            required ref,
            required note,
            required key,
          }) => RecordOperatingExpenseInput(
            requestId: request.id,
            paidAt: paidAt,
            method: method,
            documentNumber: doc,
            transactionRef: ref,
            note: note,
            idempotencyKey: key,
          ),
      onDispatch: (b, input) => b.add(AccountantOperatingExpenseRecorded(input)),
    ),
  );
}

typedef _DisburseInputBuilder<T> =
    T Function({
      required int amount,
      required String paidAt,
      required String method,
      required String doc,
      required String ref,
      required String note,
      required String key,
    });

class _DisburseModalShell<T> extends StatefulWidget {
  const _DisburseModalShell({
    required this.title,
    required this.subtitle,
    required this.slideLabel,
    required this.confirmedLabel,
    required this.maxAmount,
    required this.showAmountField,
    required this.buildInput,
    required this.onDispatch,
    this.bloc,
    this.pinnedIdempotencyKey,
  });

  final String title;
  final String subtitle;
  final String slideLabel;
  final String confirmedLabel;
  final int maxAmount;
  final bool showAmountField;
  final _DisburseInputBuilder<T> buildInput;
  final void Function(AccountantExpensesBloc bloc, T input) onDispatch;
  final AccountantExpensesBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_DisburseModalShell<T>> createState() => _DisburseModalShellState<T>();
}

class _DisburseModalShellState<T> extends State<_DisburseModalShell<T>> {
  late final IdempotencyKeySlot _idempotencySlot;
  late final _amountCtrl = TextEditingController(text: '${widget.maxAmount}');
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
    _amountCtrl.addListener(_onChanged);
    _dateCtrl.addListener(_onChanged);
    _docCtrl.addListener(_onChanged);
    _refCtrl.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() => _error = null);
  }

  bool get _canConfirm {
    if (widget.showAmountField) {
      final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
      if (amount == null || amount <= 0 || amount > widget.maxAmount) return false;
    }
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return false;
    if (_docCtrl.text.trim().isEmpty) return false;
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) return false;
    return true;
  }

  @override
  void dispose() {
    _amountCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _dateCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _docCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _refCtrl
      ..removeListener(_onChanged)
      ..dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  void _submit() {
    final l10n = context.l10n;
    final amount = widget.showAmountField ? AccountingStatusHelpers.parseVnd(_amountCtrl.text) : widget.maxAmount;
    if (amount == null || amount <= 0 || amount > widget.maxAmount) {
      return _failValidation(l10n.acctErrDisburseRange(Formatters.money(widget.maxAmount)));
    }
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return _failValidation(l10n.acctErrPaidDateFormat);
    if (_docCtrl.text.trim().isEmpty) return _failValidation(l10n.acctErrExpenseDocRequired);
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) {
      return _failValidation(l10n.acctErrBankTransferRefRequired);
    }
    final paidAt = _dateCtrl.text.trim();
    final doc = _docCtrl.text.trim();
    final ref = _method == 'cash' ? '' : _refCtrl.text.trim();
    final note = _noteCtrl.text.trim();
    final key = _idempotencySlot.resolveForPayload('$amount|$paidAt|$_method|$doc|$ref|$note');
    final input = widget.buildInput(
      amount: amount,
      paidAt: paidAt,
      method: _method,
      doc: doc,
      ref: ref,
      note: note,
      key: key,
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      widget.onDispatch(bloc, input);
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool submitting = false}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text(widget.subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.verified_user_outlined,
              title: l10n.acctIdempotentDisburseTitle,
              message: l10n.acctIdempotentDisburseMsg,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (widget.showAmountField) ...[
              AppTextField(
                label: l10n.acctExpenseAmountVndField,
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppTextField(label: l10n.acctActualPaidDateField, controller: _dateCtrl),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in const ['bank_transfer', 'cash'])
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
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctExpenseVoucherRequiredField, controller: _docCtrl),
            if (_method == 'bank_transfer') ...[
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.acctBankRefRequiredField, controller: _refCtrl),
            ],
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.acctNoteLabel, controller: _noteCtrl),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              AppInlineErrorText(message: _error!),
            ] else if (!_canConfirm) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _method == 'bank_transfer' ? l10n.acctSlideUnlockRefundRefHint : l10n.acctSlideUnlockRefundHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              key: ValueKey('disburse-slide-$_slideReset'),
              label: widget.slideLabel,
              confirmedLabel: widget.confirmedLabel,
              destructive: true,
              enabled: _canConfirm && !submitting,
              onConfirmed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) return _buildBody(context);
    return BlocConsumer<AccountantExpensesBloc, AccountantExpensesState>(
      bloc: bloc,
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && mounted) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure && mounted) {
          _failValidation(
            state.submitFailure != null
                ? failureMessage(context.l10n, state.submitFailure!)
                : context.l10n.acctDisburseFailedFallback,
          );
        }
      },
      builder: (context, state) => _buildBody(context, submitting: state.submitStatus == SubmitStatus.submitting),
    );
  }
}
