import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/principal_task.dart';
import '../bloc/staff_tasks_bloc.dart';

/// Bottom sheet giao việc mới từ Hiệu trưởng / Ban Giám hiệu xuống bộ phận (**Lucian #438**).
Future<void> showCreatePrincipalTaskSheet(BuildContext context, {required StaffTasksBloc bloc}) {
  bloc.add(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(value: bloc, child: const _CreateTaskSheet()),
  );
}

class _CreateTaskSheet extends StatefulWidget {
  const _CreateTaskSheet();

  @override
  State<_CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<_CreateTaskSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  String _department = 'teacher';
  String? _assignedTo;
  PrincipalTaskPriority _priority = PrincipalTaskPriority.normal;
  DateTime? _dueDate;
  LucianActionButtonPhase _phase = LucianActionButtonPhase.idle;

  static const _departments = ['teacher', 'chef', 'accountant', 'hr', 'guard'];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = SchoolTime.now();
    final picked = await pickAppDate(
      context,
      initial: _dueDate ?? now.add(const Duration(days: 2)),
      first: now,
      last: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  void _submit() {
    if (_title.text.trim().isEmpty) return;
    setState(() => _phase = LucianActionButtonPhase.busy);
    context.read<StaffTasksBloc>().add(
      StaffTaskCreated(
        title: _title.text.trim(),
        description: _description.text.trim(),
        department: _department,
        assignedTo: _assignedTo,
        dueDate: _dueDate,
        priority: _priority,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final staff = context.select<StaffTasksBloc, List<DepartmentStaffOption>>((b) => b.state.staffOptions);
    final selectedAssigned = staff.any((s) => s.id == _assignedTo) ? _assignedTo : null;
    final canSubmit = _title.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Giao nhiệm vụ cho bộ phận',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Tiêu đề công việc *',
              hint: 'Ví dụ: Hoàn tất hồ sơ đầu tháng',
              controller: _title,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _department,
              decoration: const InputDecoration(labelText: 'Bộ phận phụ trách'),
              items: [
                for (final dept in _departments)
                  DropdownMenuItem(value: dept, child: Text(PrincipalTask.departmentLabel(dept))),
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _department = v;
                  _assignedTo = null;
                });
                context.read<StaffTasksBloc>().add(StaffTasksDepartmentStaffLoaded(department: v));
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: selectedAssigned,
              decoration: const InputDecoration(labelText: 'Người phụ trách (tuỳ chọn)'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Giao cả bộ phận')),
                for (final item in staff) DropdownMenuItem<String?>(value: item.id, child: Text(item.name)),
              ],
              onChanged: (v) => setState(() => _assignedTo = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<PrincipalTaskPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Mức độ ưu tiên'),
              items: [for (final p in PrincipalTaskPriority.values) DropdownMenuItem(value: p, child: Text(p.label))],
              onChanged: (v) {
                if (v != null) setState(() => _priority = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _pickDueDate,
              icon: const Icon(Icons.event_outlined, size: AppSizes.iconSm),
              label: Text(_dueDate == null ? 'Chọn hạn xử lý (tuỳ chọn)' : 'Hạn xử lý: ${Formatters.date(_dueDate)}'),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: 'Nội dung chi tiết',
              hint: 'Yêu cầu, mốc bàn giao hoặc lưu ý...',
              controller: _description,
              maxLines: 3,
              maxLength: 500,
            ),
            const SizedBox(height: AppSpacing.md),
            LucianMorphActionButton(
              label: 'Giao việc ngay',
              icon: Icons.send_outlined,
              phase: _phase,
              onPressed: canSubmit ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}
