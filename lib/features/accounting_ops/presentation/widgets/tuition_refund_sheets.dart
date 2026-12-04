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
import 'accounting_status_helpers.dart';

/// Bottom sheet tạo đề nghị hoàn học phí (`POST /finance/refund-requests`).
Future<CreateRefundInput?> showCreateRefundSheet(
  BuildContext context, {
  required List<AccountantInvoice> refundableInvoices,
}) {
  return showAppBottomSheet<CreateRefundInput>(
    context,
    builder: (_) => _CreateRefundForm(invoices: refundableInvoices),
  );
}

class _CreateRefundForm extends StatefulWidget {
  const _CreateRefundForm({required this.invoices});

  final List<AccountantInvoice> invoices;

  @override
  State<_CreateRefundForm> createState() => _CreateRefundFormState();
}

class _CreateRefundFormState extends State<_CreateRefundForm> {
  late String _invoiceId = widget.invoices.first.id;
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  AccountantInvoice get _selected => widget.invoices.firstWhere((e) => e.id == _invoiceId);

  void _submit() {
    final amount = AccountingStatusHelpers.parseVnd(_amountCtrl.text);
    if (amount == null || amount <= 0 || amount > _selected.paidAmount) {
      setState(() => _error = 'Số tiền hoàn phải từ 1 đến ${Formatters.money(_selected.paidAmount)}');
      return;
    }
    if (_reasonCtrl.text.trim().length < 5) {
      setState(() => _error = 'Lý do hoàn phí tối thiểu 5 ký tự');
      return;
    }
    Navigator.of(
      context,
    ).pop(CreateRefundInput(invoiceId: _invoiceId, amount: amount, reason: _reasonCtrl.text.trim()));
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
            Text('Tạo yêu cầu hoàn học phí', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _invoiceId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Chọn hóa đơn đã thu'),
              items: [
                for (final inv in widget.invoices)
                  DropdownMenuItem(
                    value: inv.id,
                    child: Text('${inv.studentName} (${inv.className}) · Đã thu ${Formatters.money(inv.paidAmount)}'),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _invoiceId = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Số tiền đề nghị hoàn (VNĐ)',
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Lý do hoàn phí (tối thiểu 5 ký tự)', controller: _reasonCtrl, maxLines: 2),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Gửi đề nghị hoàn phí', icon: Icons.send_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

AccountantTuitionBloc? _tryReadTuitionBloc(BuildContext context) {
  try {
    return context.read<AccountantTuitionBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Bottom sheet chi trả yêu cầu hoàn học phí đã duyệt (`POST /finance/refund-requests/:id/pay` kèm `Idempotency-Key` ghim phiên & **Lucian #462**).
Future<PayRefundInput?> showPayRefundSheet(
  BuildContext context, {
  required TuitionRefundEntry refund,
  AccountantTuitionBloc? bloc,
  String? pinnedIdempotencyKey,
}) {
  final resolvedBloc = bloc ?? _tryReadTuitionBloc(context);
  return showAppBottomSheet<PayRefundInput>(
    context,
    builder: (_) => _PayRefundForm(refund: refund, bloc: resolvedBloc, pinnedIdempotencyKey: pinnedIdempotencyKey),
  );
}

class _PayRefundForm extends StatefulWidget {
  const _PayRefundForm({required this.refund, this.bloc, this.pinnedIdempotencyKey});

  final TuitionRefundEntry refund;
  final AccountantTuitionBloc? bloc;
  final String? pinnedIdempotencyKey;

  @override
  State<_PayRefundForm> createState() => _PayRefundFormState();
}

class _PayRefundFormState extends State<_PayRefundForm> {
  late final String _idempotencyKey;
  final _dateCtrl = TextEditingController(text: SchoolTime.todayKey());
  final _docCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  String _method = 'bank_transfer';
  String? _error;
  int _slideReset = 0;

  bool get _canConfirm {
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) return false;
    if (_docCtrl.text.trim().isEmpty) return false;
    return _method != 'bank_transfer' || _refCtrl.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    // SECURITY: Tạo và ghim DUY NHẤT 1 Idempotency-Key cho cả phiên modal; KHÔNG tạo mới khi retry.
    _idempotencyKey = widget.pinnedIdempotencyKey ?? generateIdempotencyKey();
    _dateCtrl.addListener(_refresh);
    _docCtrl.addListener(_refresh);
    _refCtrl.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() => _error = null);
  }

  void _failValidation(String message) => setState(() {
    _error = message;
    _slideReset++;
  });

  @override
  void dispose() {
    _dateCtrl.removeListener(_refresh);
    _docCtrl.removeListener(_refresh);
    _refCtrl.removeListener(_refresh);
    _dateCtrl.dispose();
    _docCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (SchoolTime.parseDateKey(_dateCtrl.text.trim()) == null) {
      return _failValidation('Ngày chi phải có định dạng YYYY-MM-DD');
    }
    if (_docCtrl.text.trim().isEmpty) return _failValidation('Cần nhập số chứng từ chi hoàn tiền');
    if (_method == 'bank_transfer' && _refCtrl.text.trim().isEmpty) {
      return _failValidation('Chuyển khoản bắt buộc nhập mã giao dịch');
    }
    final input = PayRefundInput(
      refundId: widget.refund.id,
      paidDate: _dateCtrl.text.trim(),
      method: _method,
      documentNumber: _docCtrl.text.trim(),
      transactionRef: _method == 'cash' ? '' : _refCtrl.text.trim(),
      idempotencyKey: _idempotencyKey,
    );
    final bloc = widget.bloc;
    if (bloc != null) {
      bloc.add(AccountantTuitionRefundPaid(input));
    } else {
      Navigator.of(context).pop(input);
    }
  }

  Widget _buildBody(BuildContext context, {bool submitting = false}) {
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
            Text('Chi trả hoàn học phí', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text(
              '${widget.refund.studentName} · ${Formatters.money(widget.refund.amount)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            const LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.currency_exchange_rounded,
              title: 'Xác nhận chi hoàn tiền',
              message: 'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này.',
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Ngày chi thực tế (YYYY-MM-DD)', controller: _dateCtrl),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in const ['cash', 'bank_transfer'])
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
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Số chứng từ chi *', controller: _docCtrl),
            if (_method == 'bank_transfer') ...[
              const SizedBox(height: AppSpacing.sm),
              AppTextField(label: 'Mã giao dịch chuyển khoản *', controller: _refCtrl),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ] else if (!_canConfirm) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Nhập đủ ngày chi, số chứng từ${_method == 'bank_transfer' ? ' và mã giao dịch' : ''} để mở khóa thanh trượt.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              key: ValueKey('refund-slide-$_slideReset'),
              label: 'Trượt để xác nhận chi hoàn phí',
              confirmedLabel: 'Đang gửi lệnh chi hoàn',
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
                : 'Không thể ghi nhận chi hoàn học phí',
          );
        }
      },
      builder: (context, state) => _buildBody(context, submitting: state.submitStatus == SubmitStatus.submitting),
    );
  }
}
