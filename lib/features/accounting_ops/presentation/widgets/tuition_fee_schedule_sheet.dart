import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet thêm / sửa biểu phí mẫu (`PUT /finance/fee-schedules`).
Future<FeeScheduleInput?> showFeeScheduleSheet(
  BuildContext context, {
  required AccountingMonth month,
  required List<FinanceClassroom> classrooms,
  FeeScheduleEntry? initial,
}) {
  return showAppBottomSheet<FeeScheduleInput>(
    context,
    builder: (_) => _FeeScheduleForm(month: month, classrooms: classrooms, initial: initial),
  );
}

class _FeeScheduleForm extends StatefulWidget {
  const _FeeScheduleForm({required this.month, required this.classrooms, this.initial});

  final AccountingMonth month;
  final List<FinanceClassroom> classrooms;
  final FeeScheduleEntry? initial;

  @override
  State<_FeeScheduleForm> createState() => _FeeScheduleFormState();
}

class _FeeScheduleFormState extends State<_FeeScheduleForm> {
  late String? _classroomId = widget.initial?.classroomId;
  late final _tuitionCtrl = TextEditingController(text: '${widget.initial?.tuitionBase ?? 3200000}');
  late final _mealCtrl = TextEditingController(text: '${widget.initial?.mealFee ?? 1100000}');
  late final _busCtrl = TextEditingController(text: '${widget.initial?.busFee ?? 0}');
  late final _extraCtrl = TextEditingController(text: '${widget.initial?.extraFee ?? 0}');
  late final _discountCtrl = TextEditingController(text: '${widget.initial?.discount ?? 0}');
  late final _dueCtrl = TextEditingController(
    text: widget.initial?.dueDate != null
        ? SchoolTime.dateKey(widget.initial!.dueDate!)
        : '${widget.month.monthKey}-25',
  );
  late final _noteCtrl = TextEditingController(text: widget.initial?.note ?? '');
  String? _error;

  @override
  void dispose() {
    _tuitionCtrl.dispose();
    _mealCtrl.dispose();
    _busCtrl.dispose();
    _extraCtrl.dispose();
    _discountCtrl.dispose();
    _dueCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final tuition = AccountingStatusHelpers.parseVnd(_tuitionCtrl.text);
    final meal = AccountingStatusHelpers.parseVnd(_mealCtrl.text);
    final bus = AccountingStatusHelpers.parseVnd(_busCtrl.text);
    final extra = AccountingStatusHelpers.parseVnd(_extraCtrl.text);
    final discount = AccountingStatusHelpers.parseVnd(_discountCtrl.text);
    if ([tuition, meal, bus, extra, discount].any((v) => v == null)) {
      setState(() => _error = 'Các khoản phí phải là số nguyên không âm');
      return;
    }
    if (SchoolTime.parseDateKey(_dueCtrl.text.trim()) == null) {
      setState(() => _error = 'Hạn đóng phải có định dạng YYYY-MM-DD');
      return;
    }
    Navigator.of(context).pop(
      FeeScheduleInput(
        classroomId: _classroomId,
        period: widget.month.periodKey,
        tuitionBase: tuition!,
        mealFee: meal!,
        busFee: bus!,
        extraFee: extra!,
        discount: discount!,
        dueDateKey: _dueCtrl.text.trim(),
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
            Text(
              widget.initial == null ? 'Thêm biểu phí kỳ ${widget.month.periodKey}' : 'Cập nhật biểu phí mẫu',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppFilterChip(
                  label: 'Mặc định toàn trường',
                  selected: _classroomId == null,
                  onSelected: (_) => setState(() => _classroomId = null),
                ),
                for (final c in widget.classrooms)
                  AppFilterChip(
                    label: c.name,
                    selected: _classroomId == c.id,
                    onSelected: (_) => setState(() => _classroomId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Học phí chính (VNĐ)', controller: _tuitionCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Tiền ăn (VNĐ)', controller: _mealCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Tiền xe (VNĐ)', controller: _busCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Phụ thu (VNĐ)', controller: _extraCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Giảm trừ (VNĐ)', controller: _discountCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Hạn đóng (YYYY-MM-DD)', controller: _dueCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Ghi chú', controller: _noteCtrl),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Lưu biểu phí', icon: Icons.save_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
