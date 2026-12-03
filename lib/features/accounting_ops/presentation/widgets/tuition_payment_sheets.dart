import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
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

/// Bottom sheet ghi nhận thanh toán học phí (`POST /finance/payment` kèm `Idempotency-Key` & **Lucian #462**).
Future<RecordPaymentInput?> showRecordPaymentSheet(BuildContext context, {required AccountantInvoice invoice}) {
  return showAppBottomSheet<RecordPaymentInput>(context, builder: (_) => _RecordPaymentForm(invoice: invoice));
}

class _RecordPaymentForm extends StatefulWidget {
  const _RecordPaymentForm({required this.invoice});

  final AccountantInvoice invoice;

  @override
  State<_RecordPaymentForm> createState() => _RecordPaymentFormState();
}

class _RecordPaymentFormState extends State<_RecordPaymentForm> {
  late final TextEditingController _amountCtrl = TextEditingController(text: '${widget.invoice.remainingAmount}');
  final TextEditingController _txnRefCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) return false;
    if (_method != 'cash' && _txnRefCtrl.text.trim().isEmpty) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    _amountCtrl.addListener(_refreshValidity);
    _txnRefCtrl.addListener(_refreshValidity);
  }

  void _refreshValidity() {
    if (mounted) setState(() => _error = null);
  }

  @override
  void dispose() {
    _amountCtrl
      ..removeListener(_refreshValidity)
      ..dispose();
    _txnRefCtrl
      ..removeListener(_refreshValidity)
      ..dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.invoice.remainingAmount) {
      setState(() {
        _error = 'Số tiền thu phải từ 1 đến ${Formatters.money(widget.invoice.remainingAmount)}';
        _slideReset++;
      });
      return;
    }
    if (_method != 'cash' && _txnRefCtrl.text.trim().isEmpty) {
      setState(() {
        _error = 'Chuyển khoản / ví điện tử bắt buộc nhập mã giao dịch đối soát';
        _slideReset++;
      });
      return;
    }
    Navigator.of(context).pop(
      RecordPaymentInput(
        invoiceId: widget.invoice.id,
        amount: amount,
        method: _method,
        txnRef: _method == 'cash' ? '' : _txnRefCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              message: 'Số dư hóa đơn chỉ cập nhật sau khi máy chủ xác nhận thành công.',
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
              AppTextField(
                label: 'Mã giao dịch ngân hàng / QR *',
                controller: _txnRefCtrl,
                prefixIcon: Icons.tag_rounded,
              ),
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
              enabled: _canConfirm,
              onConfirmed: _submit,
            ),
          ],
        ),
      ),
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
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();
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
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Nhập số tiền điều chỉnh lớn hơn 0');
      return;
    }
    if (_type == 'discount' && amount > widget.invoice.remainingAmount) {
      setState(() => _error = 'Giảm trừ không được vượt số tiền còn phải thu');
      return;
    }
    if (_reasonCtrl.text.trim().length < 5) {
      setState(() => _error = 'Lý do điều chỉnh phải từ 5 ký tự trở lên');
      return;
    }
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
            Text('Điều chỉnh hóa đơn', style: Theme.of(context).textTheme.titleMedium),
            Text(widget.invoice.studentName, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                AppFilterChip(
                  label: 'Miễn giảm',
                  selected: _type == 'discount',
                  onSelected: (_) => setState(() => _type = 'discount'),
                ),
                AppFilterChip(
                  label: 'Phụ thu',
                  selected: _type == 'surcharge',
                  onSelected: (_) => setState(() => _type = 'surcharge'),
                ),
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
          ],
        ),
      ),
    );
  }
}
