import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';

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

class _CreateShiftSheet extends StatefulWidget {
  const _CreateShiftSheet({required this.employees, required this.defaultDate});

  final List<HrEmployee> employees;
  final String defaultDate;

  @override
  State<_CreateShiftSheet> createState() => _CreateShiftSheetState();
}

class _CreateShiftSheetState extends State<_CreateShiftSheet> {
  late String? _employeeId = widget.employees.isNotEmpty ? widget.employees.first.id : null;
  final _nameCtrl = TextEditingController(text: 'Ca sáng');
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
    final theme = Theme.of(context);
    final bottomPad = MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Tạo ca trực (Bếp / Bảo vệ)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _employeeId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Nhân viên bếp / bảo vệ *'),
            items: [
              for (final e in widget.employees)
                DropdownMenuItem(value: e.id, child: Text('${e.fullName} (${e.employeeCode})')),
            ],
            onChanged: (v) => setState(() => _employeeId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tên ca trực *', controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Giờ vào (HH:mm)', controller: _startCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Giờ ra (HH:mm)', controller: _endCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Từ ngày (YYYY-MM-DD)', controller: _fromCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Đến ngày (YYYY-MM-DD)', controller: _untilCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lưu ca trực',
            onPressed: () {
              if (_employeeId == null || _nameCtrl.text.trim().isEmpty) {
                setState(() => _error = 'Vui lòng chọn nhân viên và nhập tên ca.');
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
    final theme = Theme.of(context);
    final bottomPad = MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Phân công dạy thay / thay ca (${widget.date})',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _kind,
            decoration: const InputDecoration(labelText: 'Loại thay thế'),
            items: const [
              DropdownMenuItem(value: 'classroom', child: Text('Dạy thay lớp (Giáo viên)')),
              DropdownMenuItem(value: 'shift', child: Text('Thay ca trực (Bếp / Bảo vệ)')),
            ],
            onChanged: (v) => setState(() => _kind = v ?? 'classroom'),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (_kind == 'classroom')
            DropdownButtonFormField<String>(
              initialValue: _classroomId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Lớp cần dạy thay *'),
              items: [for (final c in widget.classrooms) DropdownMenuItem(value: c.id, child: Text(c.name))],
              onChanged: (v) => setState(() => _classroomId = v),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _shiftId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Ca trực cần thay *'),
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
            decoration: const InputDecoration(labelText: 'Nhân viên vắng (đã duyệt nghỉ) *'),
            items: [for (final e in widget.employees) DropdownMenuItem(value: e.id, child: Text(e.fullName))],
            onChanged: (v) => setState(() => _absentId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _replacementId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Người thay thế *'),
            items: [for (final e in widget.employees) DropdownMenuItem(value: e.id, child: Text(e.fullName))],
            onChanged: (v) => setState(() => _replacementId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Ghi chú', controller: _noteCtrl),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lưu phân công thay thế',
            onPressed: () {
              if (_absentId == null || _replacementId == null || _absentId == _replacementId) {
                setState(() => _error = 'Chọn 2 nhân sự khác nhau cho người vắng và người thay.');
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
