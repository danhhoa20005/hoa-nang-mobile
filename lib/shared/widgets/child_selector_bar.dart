import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/students/domain/entities/student_summary.dart';

/// Thanh chuyển đổi con chuẩn Apple iOS Segmented Control (`segmented-controls.md`).
///
/// Khi phụ huynh có `<= 3` bé, các phân đoạn chia đều chiều ngang (`Expanded`)
/// trong khay chọn kiểu iOS giúp phụ huynh thấy rõ tất cả các con và chuyển đổi mượt mà.
class ChildSelectorBar extends StatelessWidget {
  const ChildSelectorBar({
    super.key,
    required this.students,
    required this.selectedStudentId,
    required this.onStudentSelected,
  });

  final List<StudentSummary> students;
  final String? selectedStudentId;
  final ValueChanged<StudentSummary> onStudentSelected;

  Widget _buildSegment(StudentSummary student, bool isSelected, bool isDark) {
    final activeBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final activeFg = isDark ? Colors.white : AppColors.primaryDark;
    final inactiveFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!isSelected) onStudentSelected(student);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          boxShadow: isSelected && !isDark
              ? const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          student.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? activeFg : inactiveFg,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.surfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: students.length <= 3
            ? Row(
                children: [
                  for (final s in students)
                    Expanded(
                      child: _buildSegment(
                        s,
                        s.id == selectedStudentId,
                        isDark,
                      ),
                    ),
                ],
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in students)
                      _buildSegment(s, s.id == selectedStudentId, isDark),
                  ],
                ),
              ),
      ),
    );
  }
}
