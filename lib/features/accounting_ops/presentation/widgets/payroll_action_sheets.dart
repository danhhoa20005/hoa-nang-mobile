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
import '../../domain/entities/expense_payroll_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet điều chỉnh thưởng/khấu trừ & xác nhận BHXH phiếu lương nháp (`PATCH /hr/payroll/:id/adjustments`).
Future<PayrollAdjustmentInput?> showPayrollAdjustSheet(BuildContext context, {required PayrollRecord record}) {
  return showAppBottomSheet<PayrollAdjustmentInput>(context, builder: (_) => _PayrollAdjustForm(record: record));
}

class _PayrollAdjustForm extends StatefulWidget {
  const _PayrollAdjustForm({required this.record});

  final PayrollRecord record;

  @override
  State<_PayrollAdjustForm> createState() => _PayrollAdjustFormState();
}

class _PayrollAdjustFormState extends State<_PayrollAdjustForm> {
  late final _otherAllowCtrl = TextEditingController(text: '${widget.record.otherAllowance}');
  late final _insCtrl = TextEditingController(text: '${widget.record.insuranceDeduction}');
  late final _advCtrl = TextEditingController(text: '${widget.record.advancePayment}');
  late final _otherDedCtrl = TextEditingController(text: '${widget.record.otherDeduction}');
  late final _basisCtrl = TextEditingController(text: widget.record.insuranceBasisNote);
  late final _noteCtrl = TextEditingController(text: widget.record.note);
  late bool _insuranceConfirmed = widget.record.insuranceConfirmed;
  String? _error;

  @override
  void dispose() {
    _otherAllowCtrl.dispose();
    _insCtrl.dispose();
    _advCtrl.dispose();
    _otherDedCtrl.dispose();
    _basisCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final otherAllow = AccountingStatusHelpers.parseVnd(_otherAllowCtrl.text);
    final ins = AccountingStatusHelpers.parseVnd(_insCtrl.text);
    final adv = AccountingStatusHelpers.parseVnd(_advCtrl.text);
    final otherDed = AccountingStatusHelpers.parseVnd(_otherDedCtrl.text);
    if ([otherAllow, ins, adv, otherDed].any((v) => v == null)) {
      setState(() => _error = 'Các khoản điều chỉnh phải là số nguyên không âm');
      return;
    }
    if (_insuranceConfirmed && _basisCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Khi xác nhận BHXH, cần nhập căn cứ đối soát bảo hiểm');
      return;
    }
    Navigator.of(context).pop(
      PayrollAdjustmentInput(
        payrollId: widget.record.id,
        otherAllowance: otherAllow!,
        insuranceDeduction: ins!,
        advancePayment: adv!,
        otherDeduction: otherDed!,
        insuranceConfirmed: _insuranceConfirmed,
        insuranceBasisNote: _basisCtrl.text.trim(),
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
            Text('Điều chỉnh phiếu lương', style: Theme.of(context).textTheme.titleMedium),
            Text(
              '${widget.record.employeeName} (${widget.record.employeeCode})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Thưởng / phụ cấp khác (VNĐ)',
              controller: _otherAllowCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Khấu trừ BHXH (VNĐ)', controller: _insCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Tạm ứng lương (VNĐ)', controller: _advCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Khấu trừ khác (VNĐ)', controller: _otherDedCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Xác nhận đã đối soát khoản BHXH'),
              value: _insuranceConfirmed,
              onChanged: (v) => setState(() => _insuranceConfirmed = v),
            ),
            AppTextField(label: 'Căn cứ đối soát BHXH', controller: _basisCtrl, hint: 'VD: Mức đóng 10.5% theo HĐLĐ'),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Ghi chú kế toán', controller: _noteCtrl, maxLines: 2),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Lưu điều chỉnh lương', icon: Icons.save_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet xác nhận chi trả bảng lương đã được Hiệu trưởng xác nhận (`confirmed → paid`) kèm **Lucian #462**.
Future<PayrollPayInput?> showPayrollPaySheet(BuildContext context, {required PayrollRecord record}) {
  return showAppBottomSheet<PayrollPayInput>(context, builder: (_) => _PayrollPayForm(record: record));
}

class _PayrollPayForm extends StatefulWidget {
  const _PayrollPayForm({required this.record});

  final PayrollRecord record;

  @override
  State<_PayrollPayForm> createState() => _PayrollPayFormState();
}

class _PayrollPayFormState extends State<_PayrollPayForm> {
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _refCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm => SchoolTime.parseDateKey(_dateCtrl.text.trim()) != null && _refCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _dateCtrl.addListener(_refresh);
    _refCtrl.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() => _error = null);
  }

  @override
  void dispose() {
    _dateCtrl
      ..removeListener(_refresh)
      ..dispose();
    _refCtrl
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) {
      setState(() {
        _error = 'Ngày chi trả phải có định dạng YYYY-MM-DD';
        _slideReset++;
      });
      return;
    }
    if (_refCtrl.text.trim().isEmpty) {
      setState(() {
        _error = 'Bắt buộc nhập số chứng từ / mã giao dịch chi lương';
        _slideReset++;
      });
      return;
    }
    Navigator.of(context).pop(
      PayrollPayInput(
        payrollId: widget.record.id,
        paidDate: _dateCtrl.text.trim(),
        paymentMethod: _method,
        paymentReference: _refCtrl.text.trim(),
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
            Text('Xác nhận chi trả lương', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text(
              '${widget.record.employeeName} · Kỳ ${widget.record.month}/${widget.record.year}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            const LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.payments_outlined,
              title: 'Xác nhận chi trả lương đã duyệt',
              message: 'Sau khi gửi máy chủ xác nhận, trạng thái phiếu lương sẽ chuyển sang Đã chi và ghi sổ quỹ.',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Ngày chi lương (YYYY-MM-DD)', controller: _dateCtrl),
            const SizedBox(height: AppSpacing.sm),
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
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Số chứng từ / Mã giao dịch *', controller: _refCtrl),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ] else if (!_canConfirm) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Nhập ngày chi và số chứng từ / mã giao dịch để mở khóa thanh trượt xác nhận.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              key: ValueKey('payroll-pay-$_slideReset'),
              label: 'Trượt để xác nhận chi lương',
              confirmedLabel: 'Đang gửi lệnh chi lương',
              destructive: true,
              enabled: _canConfirm,
              onConfirmed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
