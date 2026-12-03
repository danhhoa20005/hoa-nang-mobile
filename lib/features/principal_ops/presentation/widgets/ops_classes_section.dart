import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_kpi_widgets.dart';

/// Mục Lớp học & Học sinh trong tab Điều hành trường sử dụng thẻ nhóm [HnGroupedCard].
class OpsClassesSection extends StatelessWidget {
  const OpsClassesSection({
    super.key,
    required this.classrooms,
    required this.students,
    required this.selectedClassroomId,
    required this.searchController,
    required this.busy,
    required this.onSelectClassroomFilter,
    required this.onSearchChanged,
    required this.onClearStudentFilters,
    required this.onAssignHomeroom,
    required this.onChangeStudentStatus,
    required this.onTransferStudent,
    this.searchQuery = '',
  });

  final List<PrincipalClassroom> classrooms;
  final List<PrincipalStudent> students;
  final String? selectedClassroomId;
  final TextEditingController searchController;
  final bool busy;
  final ValueChanged<String?> onSelectClassroomFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearStudentFilters;
  final ValueChanged<PrincipalClassroom> onAssignHomeroom;
  final ValueChanged<PrincipalStudent> onChangeStudentStatus;
  final ValueChanged<PrincipalStudent> onTransferStudent;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Danh sách lớp học (${classrooms.length})', topPadding: AppSpacing.xs),
        if (classrooms.isEmpty)
          const PrincipalEmptyQueueCard(
            message: 'Chưa có lớp học nào đang hoạt động.',
            icon: Icons.meeting_room_outlined,
          )
        else
          HnGroupedCard(
            children: [
              for (final cls in classrooms)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HnGroupedRow(
                        title: cls.name,
                        subtitle:
                            '${cls.ageGroup} · ${cls.schoolYear} · GVCN: ${cls.homeroomTeacherName.isEmpty ? 'Chưa phân công' : cls.homeroomTeacherName}',
                        icon: Icons.meeting_room_rounded,
                        tintContainer: pBg,
                        tintForeground: pFg,
                        trailing: AppStatusChip(
                          label: '${cls.currentStudents}/${cls.maxSize} bé',
                          tone: cls.currentStudents >= cls.maxSize ? StatusTone.warning : StatusTone.primary,
                          dense: true,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton(
                          label: cls.homeroomTeacherName.isEmpty ? 'Phân công GVCN' : 'Đổi GVCN',
                          icon: Icons.person_add_alt_1_rounded,
                          variant: AppButtonVariant.outlined,
                          expand: false,
                          onPressed: busy ? null : () => onAssignHomeroom(cls),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        AppSectionHeader(title: 'Danh sách học sinh (${students.length})', topPadding: AppSpacing.md),
        AppSearchBar(
          controller: searchController,
          hint: 'Tìm theo họ tên hoặc mã học sinh...',
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: 'Tất cả lớp',
                selected: selectedClassroomId == null,
                onSelected: (_) => onSelectClassroomFilter(null),
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final cls in classrooms) ...[
                AppFilterChip(
                  label: cls.name,
                  selected: selectedClassroomId == cls.id,
                  onSelected: (_) => onSelectClassroomFilter(cls.id),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (students.isEmpty &&
            (selectedClassroomId != null || searchQuery.trim().isNotEmpty || searchController.text.trim().isNotEmpty))
          AppFilterEmptyState(
            title: 'Không tìm thấy học sinh phù hợp',
            message: 'Thử đổi lớp học hoặc xóa từ khóa tìm kiếm để xem lại toàn bộ danh sách.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: onClearStudentFilters,
          )
        else if (students.isEmpty)
          const PrincipalEmptyQueueCard(
            message: 'Chưa có học sinh nào trong danh sách.',
            icon: Icons.child_care_outlined,
          )
        else
          HnGroupedCard(
            children: [
              for (final st in students)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HnGroupedRow(
                        title: st.fullName,
                        subtitle: '${st.studentCode} · ${st.className.isEmpty ? 'Chưa xếp lớp' : st.className}',
                        icon: Icons.child_care_rounded,
                        tintContainer: iBg,
                        tintForeground: iFg,
                        trailing: _studentStatusChip(st.status),
                      ),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          AppButton(
                            label: 'Đổi trạng thái',
                            icon: Icons.swap_horiz_rounded,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: busy ? null : () => onChangeStudentStatus(st),
                          ),
                          AppButton(
                            label: 'Chuyển lớp',
                            icon: Icons.drive_file_move_outlined,
                            variant: AppButtonVariant.tonal,
                            expand: false,
                            onPressed: (busy || classrooms.length < 2) ? null : () => onTransferStudent(st),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  static AppStatusChip _studentStatusChip(String status) => switch (status) {
    'enrolled' => const AppStatusChip(label: 'Đang học', tone: StatusTone.success, dense: true),
    'temporarily_absent' => const AppStatusChip(label: 'Tạm nghỉ', tone: StatusTone.warning, dense: true),
    'pending_admission' => const AppStatusChip(label: 'Chờ nhập học', tone: StatusTone.info, dense: true),
    'transferred' => const AppStatusChip(label: 'Chuyển trường', tone: StatusTone.neutral, dense: true),
    'graduated' => const AppStatusChip(label: 'Đã tốt nghiệp', tone: StatusTone.primary, dense: true),
    _ => const AppStatusChip(label: 'Thôi học', tone: StatusTone.danger, dense: true),
  };
}
