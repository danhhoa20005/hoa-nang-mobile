import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_menu_editor_sheet.dart';

/// Bottom sheet sao chép thực đơn tuần sang lớp khác hoặc tuần khác (`POST /nutrition/menus/clone`).
Future<void> showChefMenuCloneSheet(
  BuildContext context, {
  required ChefMenusBloc bloc,
  required KitchenWeeklyMenu sourceMenu,
  required List<KitchenClassroomSummary> classrooms,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _MenuCloneBody(bloc: bloc, sourceMenu: sourceMenu, classrooms: classrooms),
  );
}

class _MenuCloneBody extends StatefulWidget {
  const _MenuCloneBody({required this.bloc, required this.sourceMenu, required this.classrooms});

  final ChefMenusBloc bloc;
  final KitchenWeeklyMenu sourceMenu;
  final List<KitchenClassroomSummary> classrooms;

  @override
  State<_MenuCloneBody> createState() => _MenuCloneBodyState();
}

class _MenuCloneBodyState extends State<_MenuCloneBody> {
  late String _targetClassId = widget.classrooms.any((c) => c.id == widget.sourceMenu.classroomId)
      ? widget.sourceMenu.classroomId
      : (widget.classrooms.isNotEmpty ? widget.classrooms.first.id : '');
  late DateTime _targetMonday = snapToMonday(
    (widget.sourceMenu.startDate ?? SchoolTime.now()).add(const Duration(days: 7)),
  );

  void _submit() {
    if (_targetClassId.isEmpty) return;
    final friday = _targetMonday.add(const Duration(days: 4));
    widget.bloc.add(
      ChefMenuCloned(
        sourceMenuId: widget.sourceMenu.id,
        targetClassroomId: _targetClassId,
        targetWeekNumber: isoWeekNumber(_targetMonday),
        targetSchoolYear: schoolYearForDate(_targetMonday),
        targetStartDateKey: SchoolTime.dateKey(_targetMonday),
        targetEndDateKey: SchoolTime.dateKey(friday),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final friday = _targetMonday.add(const Duration(days: 4));
    final week = isoWeekNumber(_targetMonday);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sao chép thực đơn tuần ${widget.sourceMenu.weekNumber}', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Nguồn: ${widget.sourceMenu.className} · Tạo bản nháp mới và tự động quét dị ứng lớp đích.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _targetClassId.isEmpty ? null : _targetClassId,
            decoration: const InputDecoration(labelText: 'Lớp học đích *'),
            items: [for (final cls in widget.classrooms) DropdownMenuItem(value: cls.id, child: Text(cls.name))],
            onChanged: (v) {
              if (v != null) setState(() => _targetClassId = v);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.date_range_rounded),
            title: Text('Tuần $week (${Formatters.date(_targetMonday)} – ${Formatters.date(friday)})'),
            subtitle: Text('Năm học ${schoolYearForDate(_targetMonday)}'),
            trailing: TextButton(
              onPressed: () async {
                final picked = await pickAppDate(context, initial: _targetMonday);
                if (picked != null && mounted) setState(() => _targetMonday = snapToMonday(picked));
              },
              child: const Text('Chọn tuần'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Sao chép thực đơn', icon: Icons.copy_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
