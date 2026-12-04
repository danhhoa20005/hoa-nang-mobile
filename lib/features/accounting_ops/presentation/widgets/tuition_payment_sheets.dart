import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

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
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(invoice.studentName, style: Theme.of(ctx).textTheme.titleMedium),
          Text('${invoice.className} · Kỳ ${invoice.period}', style: Theme.of(ctx).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          MoneyRow(label: 'Tổng phải thu', value: Formatters.money(invoice.totalAmount)),
          MoneyRow(label: 'Đã thu', value: Formatters.money(invoice.paidAmount)),
          MoneyRow(label: 'Còn phải thu', value: Formatters.money(invoice.remainingAmount), emphasize: true),
          const SizedBox(height: AppSpacing.md),
          if (invoice.canCollect)
            AppButton(
              label: isPeriodClosed ? 'Ghi nhận thanh toán (Kỳ đã khóa)' : 'Ghi nhận thanh toán',
              icon: Icons.payments_outlined,
              onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.collect),
            ),
          if (invoice.canCollect) const SizedBox(height: AppSpacing.xs),
          if (invoice.canAdjust)
            AppButton(
              label: 'Điều chỉnh miễn giảm / phụ thu',
              icon: Icons.tune_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: isPeriodClosed ? null : () => Navigator.of(ctx).pop(InvoiceActionChoice.adjust),
            ),
          if (invoice.canAdjust) const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: 'Xem lịch sử thu & biên lai',
            icon: Icons.receipt_long_outlined,
            variant: AppButtonVariant.tonal,
            onPressed: () => Navigator.of(ctx).pop(InvoiceActionChoice.receipt),
          ),
        ],
      ),
    ),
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
  late final String _idempotencyKey;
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
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) {
      return _failValidation('Số tiền thu phải từ 1 đến ${Formatters.money(widget.invoice.remainingAmount)}');
    }
    if (_method != 'cash' && _txnRefCtrl.text.trim().isEmpty) {
      return _failValidation('Chuyển khoản / ví điện tử bắt buộc nhập mã giao dịch đối soát');
    }
    final input = RecordPaymentInput(
      invoiceId: widget.invoice.id,
      amount: amount,
      method: _method,
      txnRef: _method == 'cash' ? '' : _txnRefCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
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
    final theme = Theme.of(context);
    return _sheetBody(context, [
      Text('Ghi nhận thanh toán', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      Text(
        '${widget.invoice.studentName} · Còn nợ ${Formatters.money(widget.invoice.remainingAmount)}',
        style: theme.textTheme.bodySmall,
      ),
      const SizedBox(height: AppSpacing.sm),
      const LucianInlineAlert(
        tone: LucianAlertTone.info,
        icon: Icons.verified_user_outlined,
        title: 'Ghi thu an toàn có khóa chống trùng',
        message: 'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này.',
      ),
      const SizedBox(height: AppSpacing.sm),
      AppTextField(
        label: 'Số tiền thu (VNĐ)',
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
        AppTextField(label: 'Mã giao dịch ngân hàng / QR *', controller: _txnRefCtrl, prefixIcon: Icons.tag_rounded),
      ],
      const SizedBox(height: AppSpacing.sm),
      AppTextField(label: 'Ghi chú (tùy chọn)', controller: _noteCtrl, maxLines: 2),
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
      ] else if (!_canConfirm) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Nhập số tiền hợp lệ${_method != 'cash' ? ' và mã giao dịch' : ''} để mở khóa thanh trượt xác nhận.',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      LucianSlideConfirm(
        key: ValueKey('pay-slide-$_slideReset'),
        label: 'Trượt để xác nhận ghi thu',
        confirmedLabel: 'Đang gửi ghi nhận thu',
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
                : 'Không thể ghi nhận thanh toán học phí',
          );
        }
      },
      builder: (context, state) => _buildBody(context, submitting: state.submitStatus == SubmitStatus.submitting),
    );
  }
}

/// Bottom sheet điều chỉnh miễn giảm / phụ thu hóa đơn (`POST /finance/tuition/:id/adjustments`).
Future<InvoiceAdjustmentInput?> showAdjustInvoiceSheet(BuildContext context, {required AccountantInvoice invoice}) {
  return showAppBottomSheet<InvoiceAdjustmentInput>(context, builder: (_) => _AdjustInvoiceForm(invoice: invoice));
}

class _AdjustInvoiceForm extends StatefulWidget {
  const _AdjustInvoiceForm({required this.invoice});
  final AccountantInvoice invoice;

  @override
  State<_AdjustInvoiceForm> createState() => _AdjustInvoiceFormState();
}

class _AdjustInvoiceFormState extends State<_AdjustInvoiceForm> {
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String _type = 'discount';
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0) return setState(() => _error = 'Nhập số tiền điều chỉnh lớn hơn 0');
    if (_type == 'discount' && amount > widget.invoice.remainingAmount) {
      return setState(() => _error = 'Giảm trừ không được vượt số tiền còn phải thu');
    }
    if (_reasonCtrl.text.trim().length < 5) return setState(() => _error = 'Lý do điều chỉnh phải từ 5 ký tự trở lên');
    Navigator.of(context).pop(
      InvoiceAdjustmentInput(
        invoiceId: widget.invoice.id,
        type: _type,
        amount: amount,
        reason: _reasonCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _sheetBody(context, [
      Text('Điều chỉnh hóa đơn', style: Theme.of(context).textTheme.titleMedium),
      Text(widget.invoice.studentName, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.md),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final (value, label) in const [('discount', 'Miễn giảm'), ('surcharge', 'Phụ thu')])
            AppFilterChip(label: label, selected: _type == value, onSelected: (_) => setState(() => _type = value)),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      AppTextField(label: 'Số tiền (VNĐ)', controller: _amountCtrl, keyboardType: TextInputType.number),
      const SizedBox(height: AppSpacing.sm),
      AppTextField(label: 'Lý do điều chỉnh (tối thiểu 5 ký tự)', controller: _reasonCtrl, maxLines: 2),
      if (_error != null) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ],
      const SizedBox(height: AppSpacing.md),
      AppButton(label: 'Lưu điều chỉnh', icon: Icons.save_outlined, onPressed: _submit),
    ]);
  }
}
