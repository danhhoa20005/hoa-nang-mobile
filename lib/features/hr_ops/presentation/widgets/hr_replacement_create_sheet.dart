import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';

/// Dữ liệu tạo phân công dạy thay / thay ca (`POST /hr/staffing/replacements`).
class ReplacementCreateDraft {
  const ReplacementCreateDraft({
    required this.kind,
    required this.absentEmployeeId,
    required this.replacementEmployeeId,
    this.classroomId,
    this.shiftId,
    this.note = '',
  });

  final String kind;
  final String absentEmployeeId;
  final String replacementEmployeeId;
  final String? classroomId;
  final String? shiftId;
  final String note;
}

/// Mở bottom sheet tạo phân công dạy thay / thay ca (`POST /hr/staffing/replacements`).
Future<ReplacementCreateDraft?> showHrCreateReplacementSheet(
  BuildContext context, {
  required String date,
  required List<HrEmployee> employees,
  required List<ClassroomStaffingItem> classrooms,
  required List<StaffShiftItem> shifts,
  String? initialKind,
  String? initialClassroomId,
  String? initialShiftId,
  String? initialAbsentEmployeeId,
}) {
  return showAppBottomSheet<ReplacementCreateDraft>(
    context,
    builder: (_) => _CreateReplacementSheet(
      date: date,
      employees: employees,
      classrooms: classrooms,
      shifts: shifts,
      initialKind: initialKind,
      initialClassroomId: initialClassroomId,
      initialShiftId: initialShiftId,
      initialAbsentEmployeeId: initialAbsentEmployeeId,
    ),
  );
}

class _CreateReplacementSheet extends StatefulWidget {
  const _CreateReplacementSheet({
    required this.date,
    required this.employees,
    required this.classrooms,
    required this.shifts,
    this.initialKind,
    this.initialClassroomId,
    this.initialShiftId,
    this.initialAbsentEmployeeId,
  });

  final String date;
  final List<HrEmployee> employees;
  final List<ClassroomStaffingItem> classrooms;
  final List<StaffShiftItem> shifts;
  final String? initialKind;
  final String? initialClassroomId;
  final String? initialShiftId;
  final String? initialAbsentEmployeeId;

  @override
  State<_CreateReplacementSheet> createState() => _CreateReplacementSheetState();
}

class _CreateReplacementSheetState extends State<_CreateReplacementSheet> {
  String _kind = 'classroom';
  String? _classroomId;
  String? _shiftId;
  String? _absentId;
  String? _replacementId;
  final _noteCtrl = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind == 'shift' ? 'shift' : 'classroom';
    final hasClass = widget.classrooms.any((c) => c.id == widget.initialClassroomId);
    _classroomId = hasClass
        ? widget.initialClassroomId
        : (widget.classrooms.isNotEmpty ? widget.classrooms.first.id : null);
    final hasShift = widget.shifts.any((s) => s.id == widget.initialShiftId);
    _shiftId = hasShift ? widget.initialShiftId : (widget.shifts.isNotEmpty ? widget.shifts.first.id : null);
    final hasAbsent = widget.employees.any((e) => e.id == widget.initialAbsentEmployeeId);
    _absentId = hasAbsent
        ? widget.initialAbsentEmployeeId
        : (widget.employees.isNotEmpty ? widget.employees.first.id : null);
    _replacementId = widget.employees.where((e) => e.id != _absentId).map((e) => e.id).firstOrNull;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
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
          Text(
            l10n.hrOpsCreateSubTitle(widget.date),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _kind,
            decoration: InputDecoration(labelText: l10n.hrOpsSubTypeLabel),
            items: [
              DropdownMenuItem(value: 'classroom', child: Text(l10n.hrOpsSubTypeClassroom)),
              DropdownMenuItem(value: 'shift', child: Text(l10n.hrOpsSubTypeShift)),
            ],
            onChanged: (v) => setState(() => _kind = v ?? 'classroom'),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (_kind == 'classroom')
            DropdownButtonFormField<String>(
              initialValue: _classroomId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.hrOpsSubClassLabel),
              items: [for (final c in widget.classrooms) DropdownMenuItem(value: c.id, child: Text(c.name))],
              onChanged: (v) => setState(() => _classroomId = v),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _shiftId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.hrOpsSubShiftLabel),
              items: [
                for (final s in widget.shifts)
                  DropdownMenuItem(value: s.id, child: Text('${s.name} · ${s.employeeName}')),
              ],
              onChanged: (v) => setState(() => _shiftId = v),
            ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _absentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.hrOpsSubAbsentLabel),
            items: [for (final e in widget.employees) DropdownMenuItem(value: e.id, child: Text(e.fullName))],
            onChanged: (v) => setState(() => _absentId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _replacementId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.hrOpsSubReplacementLabel),
            items: [for (final e in widget.employees) DropdownMenuItem(value: e.id, child: Text(e.fullName))],
            onChanged: (v) => setState(() => _replacementId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.commonNote, controller: _noteCtrl),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsSaveSubBtn,
            onPressed: () {
              if (_absentId == null || _replacementId == null || _absentId == _replacementId) {
                setState(() => _error = l10n.hrOpsSubValidationErr);
                return;
              }
              Navigator.of(context).pop(
                ReplacementCreateDraft(
                  kind: _kind,
                  absentEmployeeId: _absentId!,
                  replacementEmployeeId: _replacementId!,
                  classroomId: _kind == 'classroom' ? _classroomId : null,
                  shiftId: _kind == 'shift' ? _shiftId : null,
                  note: _noteCtrl.text.trim(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
