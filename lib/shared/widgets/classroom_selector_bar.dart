import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/classrooms/domain/entities/classroom.dart';

/// Thanh chuyển đổi lớp chuẩn Apple iOS Segmented Control (`segmented-controls.md`).
///
/// Khi số lớp `<= 3`, hiển thị các phân đoạn có độ rộng bằng nhau (`Expanded`)
/// nằm gọn trong khay bo tròn kiểu iOS để tất cả lớp học hiển thị trọn vẹn
/// trên màn hình điện thoại mà không bị cắt khuất.
class ClassroomSelectorBar extends StatelessWidget {
  const ClassroomSelectorBar({
    super.key,
    required this.classrooms,
    required this.selectedClassroomId,
    required this.onClassroomSelected,
  });

  final List<Classroom> classrooms;
  final String? selectedClassroomId;
  final ValueChanged<Classroom> onClassroomSelected;

  String _shortLabel(String rawName) {
    final trimmed = rawName.trim();
    if (classrooms.length > 1 && trimmed.toLowerCase().startsWith('lớp ')) {
      return trimmed.substring(4).trim();
    }
    return trimmed;
  }

  Widget _buildSegment(Classroom classroom, bool isSelected, bool isDark) {
    final activeBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final activeFg = isDark ? Colors.white : AppColors.primaryDark;
    final inactiveFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!isSelected) onClassroomSelected(classroom);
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
          _shortLabel(classroom.name),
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
    if (classrooms.isEmpty) return const SizedBox.shrink();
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
        child: classrooms.length <= 3
            ? Row(
                children: [
                  for (final c in classrooms)
                    Expanded(
                      child: _buildSegment(
                        c,
                        c.id == selectedClassroomId,
                        isDark,
                      ),
                    ),
                ],
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final c in classrooms)
                      _buildSegment(c, c.id == selectedClassroomId, isDark),
                  ],
                ),
              ),
      ),
    );
  }
}
