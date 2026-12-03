import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet ghi nhận chi mua sắm (`POST /finance/expenses` kèm `Idempotency-Key`).
Future<RecordPurchaseExpenseInput?> showRecordPurchaseExpenseSheet(
  BuildContext context, {
  required ExpenseOrderItem order,
}) {
  return showAppBottomSheet<RecordPurchaseExpenseInput>(context, builder: (_) => _RecordPurchaseForm(order: order));
}

class _RecordPurchaseForm extends StatefulWidget {
  const _RecordPurchaseForm({required this.order});

  final ExpenseOrderItem order;

  @override
  State<_RecordPurchaseForm> createState() => _RecordPurchaseFormState();
}

class _RecordPurchaseFormState extends State<_RecordPurchaseForm> {
  late final _amountCtrl = TextEditingController(text: '${widget.order.remainingAmount}');
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _dateCtrl.dispose();
    _docCtrl.dispose();
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > widget.order.remainingAmount) {
      setState(() => _error = 'Số tiền chi phải từ 1 đến ${Formatters.money(widget.order.remainingAmount)}');
      return;
    }
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) {
      setState(() => _error = 'Ngày chi phải có định dạng YYYY-MM-DD');
      return;
    }
    if (_docCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Bắt buộc nhập số chứng từ chi');
      return;
    }
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Chuyển khoản bắt buộc nhập mã giao dịch');
      return;
    }
    Navigator.of(context).pop(
      RecordPurchaseExpenseInput(
        orderId: widget.order.id,
        amount: amount,
        paidAt: _dateCtrl.text.trim(),
        method: _method,
        documentNumber: _docCtrl.text.trim(),
        transactionRef: _method == 'cash' ? '' : _refCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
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
            Text('Ghi nhận chi mua sắm', style: Theme.of(context).textTheme.titleMedium),
            Text(
              '${widget.order.orderCode} · ${widget.order.supplierName} (Còn ${Formatters.money(widget.order.remainingAmount)})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Số tiền chi (VNĐ)', controller: _amountCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Ngày chi (YYYY-MM-DD)', controller: _dateCtrl),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in const ['bank_transfer', 'cash'])
                  AppFilterChip(
                    label: AccountingStatusHelpers.paymentMethodLabel(m),
                    selected: _method == m,
                    onSelected: (_) => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Số chứng từ chi *', controller: _docCtrl),
            if (_method == 'bank_transfer') ...[
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: 'Mã giao dịch chuyển khoản *', controller: _refCtrl),
            ],
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Ghi chú', controller: _noteCtrl),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Xác nhận ghi chi', icon: Icons.check_rounded, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
