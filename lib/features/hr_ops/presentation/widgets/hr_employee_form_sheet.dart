import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';

/// Mở bottom sheet tạo mới hoặc cập nhật hồ sơ & hợp đồng nhân sự.
Future<EmployeeDraftInput?> showHrEmployeeFormSheet(
  BuildContext context, {
  required List<HrDepartment> departments,
  HrEmployee? initial,
}) {
  return showAppBottomSheet<EmployeeDraftInput>(
    context,
    builder: (_) => _HrEmployeeFormSheet(departments: departments, initial: initial),
  );
}

class _HrEmployeeFormSheet extends StatefulWidget {
  const _HrEmployeeFormSheet({required this.departments, this.initial});

  final List<HrDepartment> departments;
  final HrEmployee? initial;

  @override
  State<_HrEmployeeFormSheet> createState() => _HrEmployeeFormSheetState();
}

class _HrEmployeeFormSheetState extends State<_HrEmployeeFormSheet> {
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.initial?.fullName ?? '');
  late final TextEditingController _codeCtrl = TextEditingController(text: widget.initial?.employeeCode ?? '');
  late final TextEditingController _phoneCtrl = TextEditingController(text: widget.initial?.phone ?? '');
  late final TextEditingController _emailCtrl = TextEditingController(text: widget.initial?.email ?? '');
  late final TextEditingController _idCardCtrl = TextEditingController(text: widget.initial?.idCard ?? '');
  late final TextEditingController _salaryCtrl = TextEditingController(
    text: (widget.initial?.baseSalary ?? 0) > 0 ? '${widget.initial!.baseSalary}' : '',
  );
  late final TextEditingController _posAllowCtrl = TextEditingController(
    text: (widget.initial?.positionAllowance ?? 0) > 0 ? '${widget.initial!.positionAllowance}' : '',
  );
  late final TextEditingController _lunchAllowCtrl = TextEditingController(
    text: (widget.initial?.lunchAllowance ?? 0) > 0 ? '${widget.initial!.lunchAllowance}' : '',
  );
  late final TextEditingController _bankAccCtrl = TextEditingController(text: widget.initial?.bankAccountNumber ?? '');
  late final TextEditingController _notesCtrl = TextEditingController(text: widget.initial?.notes ?? '');

  late String _position = HrHierarchyGuard.canHrAssignEmployeePosition(widget.initial?.position ?? '')
      ? widget.initial!.position
      : 'teacher';
  late String? _departmentId = widget.initial?.departmentId;
  late String _contractType = widget.initial?.contractType ?? '';
  late String _bankName = widget.initial?.bankName ?? '';
  late String _status = widget.initial?.status ?? 'active';
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _idCardCtrl.dispose();
    _salaryCtrl.dispose();
    _posAllowCtrl.dispose();
    _lunchAllowCtrl.dispose();
    _bankAccCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = context.l10n.hrOpsEmpFormNameError);
      return;
    }
    final baseSalary = int.tryParse(_salaryCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final posAllow = int.tryParse(_posAllowCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final lunchAllow = int.tryParse(_lunchAllowCtrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

    Navigator.of(context).pop(
      EmployeeDraftInput(
        fullName: _nameCtrl.text.trim(),
        employeeCode: _codeCtrl.text.trim(),
        position: _position,
        departmentId: _departmentId,
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        idCard: _idCardCtrl.text.trim(),
        contractType: _contractType,
        status: _status,
        baseSalary: baseSalary,
        positionAllowance: posAllow,
        lunchAllowance: lunchAllow,
        lowMonthlySalaryConfirmed: baseSalary > 0 && baseSalary < 1000000,
        bankName: _bankName,
        bankAccountNumber: _bankAccCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isEdit = widget.initial != null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEdit ? l10n.hrOpsEmpFormEditTitle : l10n.hrOpsEmpFormAddTitle,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          AppTextField(label: l10n.hrOpsFullNameRequired, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmpFormCodeLabel, controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _position,
            decoration: InputDecoration(labelText: l10n.hrOpsEmpFormPositionLabel),
            items: [
              for (final pos in HrHierarchyGuard.hrAssignablePositions)
                DropdownMenuItem(value: pos, child: Text(PreschoolEnums.positionLabel(pos))),
            ],
            onChanged: (v) => setState(() => _position = v ?? 'teacher'),
          ),
          if (widget.departments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String?>(
              initialValue: widget.departments.any((d) => d.id == _departmentId) ? _departmentId : null,
              decoration: InputDecoration(labelText: l10n.hrOpsDepartmentLabel),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.hrOpsEmpFormAutoDept)),
                for (final d in widget.departments) DropdownMenuItem<String?>(value: d.id, child: Text(d.name)),
              ],
              onChanged: (v) => setState(() => _departmentId = v),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _contractType,
            decoration: InputDecoration(labelText: l10n.hrOpsEmpFormContractTypeLabel),
            items: [
              DropdownMenuItem(value: '', child: Text(l10n.hrOpsEmpFormNotUpdated)),
              for (final e in PreschoolEnums.contractTypeLabels.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _contractType = v ?? ''),
          ),
          if (isEdit) ...[
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: InputDecoration(labelText: l10n.hrOpsEmpFormWorkStatusLabel),
              items: [
                DropdownMenuItem(value: 'active', child: Text(l10n.hrOpsEmpStatusActive)),
                DropdownMenuItem(value: 'on_leave', child: Text(l10n.hrOpsOnLeave)),
                DropdownMenuItem(value: 'resigned', child: Text(l10n.hrOpsEmpStatusResigned)),
              ],
              onChanged: (v) => setState(() => _status = v ?? 'active'),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsPhone, controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmail, controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmpFormIdCardLabel, controller: _idCardCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.hrOpsEmpFormBaseSalaryLabel,
            controller: _salaryCtrl,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.hrOpsEmpFormPosAllowLabel,
                  controller: _posAllowCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.hrOpsLunchAllowance,
                  controller: _lunchAllowCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: PreschoolEnums.bankLabels.containsKey(_bankName) ? _bankName : '',
            decoration: InputDecoration(labelText: l10n.hrOpsEmpFormBankLabel),
            items: [
              DropdownMenuItem(value: '', child: Text(l10n.commonNotSelected)),
              for (final e in PreschoolEnums.bankLabels.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _bankName = v ?? ''),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmpFormBankAccLabel, controller: _bankAccCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.commonNote, controller: _notesCtrl, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: isEdit ? l10n.hrOpsSaveChanges : l10n.hrOpsEmpFormCreateBtn, onPressed: _submit),
        ],
      ),
    );
  }
}
