import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../domain/entities/hr_staffing_entities.dart';

/// Kết quả chọn GV chủ nhiệm (có thể null để gỡ phân công).
class HomeroomSelectionResult {
  const HomeroomSelectionResult(this.teacherId);

  final String? teacherId;
}

/// Kết quả cấu hình đầy đủ phân công giáo viên lớp (`PUT /hr/staffing/classrooms/:id`).
class ClassroomStaffSelectionResult {
  const ClassroomStaffSelectionResult({
    required this.homeroomTeacherId,
    required this.supportTeacherIds,
    required this.requiredTeachers,
    required this.teachingWeekdays,
  });

  final String? homeroomTeacherId;
  final List<String> supportTeacherIds;
  final int requiredTeachers;
  final List<int> teachingWeekdays;
}

/// Mở sheet gán hoặc gỡ GV chủ nhiệm (`PUT /classrooms/:id/homeroom-teacher`).
Future<HomeroomSelectionResult?> showHrAssignHomeroomSheet(
  BuildContext context, {
  required ClassroomStaffingItem classroom,
  required List<TeacherCandidate> candidates,
}) {
  return showAppBottomSheet<HomeroomSelectionResult>(
    context,
    builder: (_) => _HomeroomSheet(classroom: classroom, candidates: candidates),
  );
}

/// Mở sheet phân công định biên GV lớp (`PUT /hr/staffing/classrooms/:id`).
Future<ClassroomStaffSelectionResult?> showHrAssignClassroomStaffSheet(
  BuildContext context, {
  required ClassroomStaffingItem classroom,
  required List<TeacherCandidate> candidates,
}) {
  return showAppBottomSheet<ClassroomStaffSelectionResult>(
    context,
    builder: (_) => _ClassroomStaffSheet(classroom: classroom, candidates: candidates),
  );
}

class _HomeroomSheet extends StatefulWidget {
  const _HomeroomSheet({required this.classroom, required this.candidates});

  final ClassroomStaffingItem classroom;
  final List<TeacherCandidate> candidates;

  @override
  State<_HomeroomSheet> createState() => _HomeroomSheetState();
}

class _HomeroomSheetState extends State<_HomeroomSheet> {
  late String? _teacherId = widget.candidates.any((c) => c.userId == widget.classroom.homeroomTeacherId)
      ? widget.classroom.homeroomTeacherId
      : null;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GV chủ nhiệm — ${widget.classroom.name}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _teacherId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Chọn giáo viên chủ nhiệm'),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('Bỏ phân công GV chủ nhiệm')),
              for (final c in widget.candidates)
                DropdownMenuItem<String?>(
                  value: c.userId,
                  child: Text('${c.fullName} (${c.employeeCode.isEmpty ? c.username : c.employeeCode})'),
                ),
            ],
            onChanged: (v) => setState(() => _teacherId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lưu GV chủ nhiệm',
            onPressed: () => Navigator.of(context).pop(HomeroomSelectionResult(_teacherId)),
          ),
        ],
      ),
    );
  }
}

class _ClassroomStaffSheet extends StatefulWidget {
  const _ClassroomStaffSheet({required this.classroom, required this.candidates});

  final ClassroomStaffingItem classroom;
  final List<TeacherCandidate> candidates;

  @override
  State<_ClassroomStaffSheet> createState() => _ClassroomStaffSheetState();
}

class _ClassroomStaffSheetState extends State<_ClassroomStaffSheet> {
  late String? _homeroomId = widget.candidates.any((c) => c.userId == widget.classroom.homeroomTeacherId)
      ? widget.classroom.homeroomTeacherId
      : null;
  late final Set<String> _supportIds = {...widget.classroom.supportTeacherIds};
  late int _requiredTeachers = widget.classroom.requiredTeachers.clamp(1, 5);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Phân công GV lớp — ${widget.classroom.name}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _homeroomId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Giáo viên chủ nhiệm'),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('Chưa gán')),
              for (final c in widget.candidates)
                DropdownMenuItem<String?>(value: c.userId, child: Text('${c.fullName} (${c.employeeCode})')),
            ],
            onChanged: (v) => setState(() {
              _homeroomId = v;
              if (v != null) _supportIds.remove(v);
            }),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<int>(
            initialValue: _requiredTeachers,
            decoration: const InputDecoration(labelText: 'Định biên số giáo viên / lớp'),
            items: [for (var i = 1; i <= 5; i++) DropdownMenuItem(value: i, child: Text('$i giáo viên'))],
            onChanged: (v) => setState(() => _requiredTeachers = v ?? 1),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Giáo viên hỗ trợ / phụ trách cùng', style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in widget.candidates.where((c) => c.userId != _homeroomId))
                FilterChip(
                  label: Text(c.fullName),
                  selected: _supportIds.contains(c.userId),
                  onSelected: (sel) => setState(() {
                    if (sel) {
                      _supportIds.add(c.userId);
                    } else {
                      _supportIds.remove(c.userId);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lưu phân công lớp',
            onPressed: () => Navigator.of(context).pop(
              ClassroomStaffSelectionResult(
                homeroomTeacherId: _homeroomId,
                supportTeacherIds: _supportIds.toList(growable: false),
                requiredTeachers: _requiredTeachers,
                teachingWeekdays: widget.classroom.teachingWeekdays,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
