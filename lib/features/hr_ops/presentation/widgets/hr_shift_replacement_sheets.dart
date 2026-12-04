import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_directory_entities.dart';

export 'hr_replacement_create_sheet.dart';

/// Dữ liệu tạo ca trực mới cho bếp / bảo vệ (`POST /hr/staffing/shifts`).
class ShiftCreateDraft {
  const ShiftCreateDraft({
    required this.employeeId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.weekdays,
    required this.validFrom,
    required this.validUntil,
  });

  final String employeeId;
  final String name;
  final String startTime;
  final String endTime;
  final List<int> weekdays;
  final String validFrom;
  final String validUntil;
}

/// Mở bottom sheet tạo ca trực mới (`POST /hr/staffing/shifts`).
Future<ShiftCreateDraft?> showHrCreateShiftSheet(
  BuildContext context, {
  required List<HrEmployee> employees,
  required String defaultDate,
}) {
  return showAppBottomSheet<ShiftCreateDraft>(
    context,
    builder: (_) => _CreateShiftSheet(employees: employees, defaultDate: defaultDate),
  );
}

class _CreateShiftSheet extends StatefulWidget {
  const _CreateShiftSheet({required this.employees, required this.defaultDate});

  final List<HrEmployee> employees;
  final String defaultDate;

  @override
  State<_CreateShiftSheet> createState() => _CreateShiftSheetState();
}

class _CreateShiftSheetState extends State<_CreateShiftSheet> {
  late String? _employeeId = widget.employees.isNotEmpty ? widget.employees.first.id : null;
  final _nameCtrl = TextEditingController(text: PureL10n.pHrDefaultMorningShift());
  final _startCtrl = TextEditingController(text: '06:30');
  final _endCtrl = TextEditingController(text: '14:30');
  late final _fromCtrl = TextEditingController(text: widget.defaultDate);
  late final _untilCtrl = TextEditingController(text: widget.defaultDate);
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _fromCtrl.dispose();
    _untilCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bottomPad = MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.hrOpsCreateShiftTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _employeeId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.hrOpsShiftStaffLabel),
            items: [
              for (final e in widget.employees)
                DropdownMenuItem(value: e.id, child: Text('${e.fullName} (${e.employeeCode})')),
            ],
            onChanged: (v) => setState(() => _employeeId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsShiftNameLabel, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: l10n.hrOpsShiftStartLabel, controller: _startCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: l10n.hrOpsShiftEndLabel, controller: _endCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: l10n.hrOpsShiftFromLabel, controller: _fromCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: l10n.hrOpsShiftUntilLabel, controller: _untilCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsSaveShiftBtn,
            onPressed: () {
              if (_employeeId == null || _nameCtrl.text.trim().isEmpty) {
                setState(() => _error = l10n.hrOpsShiftValidationErr);
                return;
              }
              Navigator.of(context).pop(
                ShiftCreateDraft(
                  employeeId: _employeeId!,
                  name: _nameCtrl.text.trim(),
                  startTime: _startCtrl.text.trim(),
                  endTime: _endCtrl.text.trim(),
                  weekdays: const [1, 2, 3, 4, 5],
                  validFrom: _fromCtrl.text.trim(),
                  validUntil: _untilCtrl.text.trim(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
