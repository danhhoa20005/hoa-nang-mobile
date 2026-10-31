import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/class_care_report.dart';
import '../bloc/care_report/care_report_bloc.dart';
import '../bloc/care_report/care_report_event.dart';
import '../bloc/care_report/care_report_state.dart';

/// Khu vực nhập và quản lý danh sách lưu ý riêng cho từng học sinh trong sổ chăm sóc lớp.
class StudentPrivateNoteField extends StatefulWidget {
  const StudentPrivateNoteField({super.key});

  @override
  State<StudentPrivateNoteField> createState() =>
      _StudentPrivateNoteFieldState();
}

class _StudentPrivateNoteFieldState extends State<StudentPrivateNoteField> {
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addNote() {
    final id = _idCtrl.text.trim();
    final note = _noteCtrl.text.trim();
    if (id.isEmpty || note.isEmpty) return;
    context.read<CareReportBloc>().add(
      CareReportPrivateNoteUpserted(
        studentId: id,
        studentName: _nameCtrl.text.trim(),
        note: note,
      ),
    );
    _idCtrl.clear();
    _nameCtrl.clear();
    _noteCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      CareReportBloc,
      CareReportState,
      List<StudentPrivateNote>
    >(
      selector: (state) => state.studentNotes,
      builder: (context, notes) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Lưu ý riêng cho từng trẻ (Tùy chọn)',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(child: _input(_idCtrl, 'Mã học sinh *')),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _input(_nameCtrl, 'Tên học sinh')),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              _input(_noteCtrl, 'Nội dung lưu ý riêng *'),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _addNote,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm lưu ý riêng'),
                ),
              ),
              for (final item in notes)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.studentName.isNotEmpty
                        ? '${item.studentName} (${item.studentId})'
                        : item.studentId,
                    style: AppTextStyles.labelMedium,
                  ),
                  subtitle: Text(item.note, style: AppTextStyles.bodyMedium),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.danger),
                    onPressed: () => context.read<CareReportBloc>().add(
                      CareReportPrivateNoteRemoved(item.studentId),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _input(TextEditingController ctrl, String label) => TextField(
    controller: ctrl,
    decoration: InputDecoration(labelText: label, isDense: true),
  );
}
