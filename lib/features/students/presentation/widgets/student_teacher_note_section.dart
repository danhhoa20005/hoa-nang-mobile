import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_section_card.dart';

/// Khu vực hiển thị và chỉnh sửa Ghi chú chăm sóc tại lớp của Giáo viên.
///
/// Tái sử dụng [AppSectionCard] và [AppPrimaryButton] từ `lib/shared/widgets/`.
class StudentTeacherNoteSection extends StatelessWidget {
  const StudentTeacherNoteSection({
    super.key,
    required this.noteController,
    required this.currentNote,
    required this.canEdit,
    required this.isSaving,
    required this.onSave,
  });

  final TextEditingController noteController;
  final String currentNote;
  final bool canEdit;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: 'Ghi chú chăm sóc tại lớp',
      icon: Icons.edit_note_outlined,
      iconColor: AppColors.primary,
      children: [
        if (canEdit) ...[
          TextField(
            controller: noteController,
            maxLines: 3,
            maxLength: 2000,
            enabled: !isSaving,
            decoration: const InputDecoration(
              hintText: 'Nhập ghi chú theo dõi học sinh tại lớp...',
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: AppPrimaryButton(
              label: 'Lưu ghi chú giáo viên',
              loadingLabel: 'Đang lưu...',
              icon: Icons.save_outlined,
              isLoading: isSaving,
              onPressed: onSave,
            ),
          ),
        ] else
          Text(
            currentNote.trim().isEmpty
                ? 'Chưa có ghi chú riêng từ giáo viên.'
                : currentNote,
            style: AppTextStyles.bodyMedium,
          ),
      ],
    );
  }
}
