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

/// Bottom sheet tạo đề xuất chi vận hành (`POST /finance/operating-expense-requests` kèm `Idempotency-Key`).
Future<CreateOperatingRequestInput?> showCreateOperatingRequestSheet(BuildContext context) {
  return showAppBottomSheet<CreateOperatingRequestInput>(context, builder: (_) => const _CreateOperatingRequestForm());
}

class _CreateOperatingRequestForm extends StatefulWidget {
  const _CreateOperatingRequestForm();

  @override
  State<_CreateOperatingRequestForm> createState() => _CreateOperatingRequestFormState();
}

class _CreateOperatingRequestFormState extends State<_CreateOperatingRequestForm> {
  String _category = 'utilities';
  final _payeeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _payeeCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (_payeeCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Nhập tên đơn vị / người nhận tiền');
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Nhập nội dung khoản chi');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Số tiền đề xuất phải là số nguyên dương');
      return;
    }
    Navigator.of(context).pop(
      CreateOperatingRequestInput(
        category: _category,
        payee: _payeeCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        amount: amount,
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
            Text('Tạo đề xuất chi vận hành', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final c in const ['utilities', 'rent', 'maintenance', 'services', 'other'])
                  AppFilterChip(
                    label: AccountingStatusHelpers.operatingCategoryLabel(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Đơn vị / người nhận tiền *', controller: _payeeCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Nội dung khoản chi *', controller: _descCtrl, maxLines: 2),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Số tiền đề xuất (VNĐ) *', controller: _amountCtrl, keyboardType: TextInputType.number),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Gửi đề xuất chờ duyệt', icon: Icons.send_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet giải ngân khoản chi vận hành đã được duyệt (`POST /finance/operating-expenses` kèm `Idempotency-Key`).
Future<RecordOperatingExpenseInput?> showRecordOperatingExpenseSheet(
  BuildContext context, {
  required OperatingExpenseRequestItem request,
}) {
  return showAppBottomSheet<RecordOperatingExpenseInput>(
    context,
    builder: (_) => _RecordOperatingForm(request: request),
  );
}

class _RecordOperatingForm extends StatefulWidget {
  const _RecordOperatingForm({required this.request});

  final OperatingExpenseRequestItem request;

  @override
  State<_RecordOperatingForm> createState() => _RecordOperatingFormState();
}

class _RecordOperatingFormState extends State<_RecordOperatingForm> {
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;

  @override
  void dispose() {
    _dateCtrl.dispose();
    _docCtrl.dispose();
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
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
      RecordOperatingExpenseInput(
        requestId: widget.request.id,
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
            Text('Ghi sổ chi vận hành đã duyệt', style: Theme.of(context).textTheme.titleMedium),
            Text(
              '${widget.request.payee} · ${Formatters.money(widget.request.amount)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Ngày chi thực tế (YYYY-MM-DD)', controller: _dateCtrl),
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
            AppButton(label: 'Xác nhận chi vận hành', icon: Icons.check_rounded, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
