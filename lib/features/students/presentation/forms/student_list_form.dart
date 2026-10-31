import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/student_list/student_list_bloc.dart';
import '../bloc/student_list/student_list_event.dart';
import '../bloc/student_list/student_list_state.dart';
import '../widgets/student_card.dart';

/// Biểu mẫu hiển thị Bộ lọc tìm kiếm, phân trang và Danh sách học sinh (`StudentListForm`).
class StudentListForm extends StatelessWidget {
  const StudentListForm({
    super.key,
    this.classroomId,
    this.canEditTeacherNote = false,
  });

  final String? classroomId;
  final bool canEditTeacherNote;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: TextField(
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Tìm theo họ tên hoặc mã học sinh (HS-YYYY-...)',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onSubmitted: (value) {
              context.read<StudentListBloc>().add(
                StudentListRequested(classroomId: classroomId, search: value),
              );
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<StudentListBloc, StudentListState>(
            builder: (context, state) {
              return switch (state.status) {
                StudentListStatus.initial ||
                StudentListStatus.loading => const AppLoadingView(
                  message: 'Đang tải danh sách học sinh...',
                ),
                StudentListStatus.failure => AppErrorView(
                  message:
                      state.errorMessage ?? 'Không thể tải danh sách học sinh.',
                  onRetry: () {
                    context.read<StudentListBloc>().add(
                      StudentListRequested(classroomId: classroomId),
                    );
                  },
                ),
                StudentListStatus.empty => AppEmptyView(
                  title: 'Không có học sinh nào phù hợp.',
                  subtitle:
                      'Hãy thử đổi từ khóa tìm kiếm hoặc làm mới lại danh sách.',
                  actionLabel: 'Tải lại',
                  onAction: () {
                    context.read<StudentListBloc>().add(
                      StudentListRequested(
                        classroomId: classroomId,
                        search: '',
                      ),
                    );
                  },
                ),
                StudentListStatus.success => RefreshIndicator(
                  onRefresh: () async {
                    context.read<StudentListBloc>().add(
                      StudentListRequested(classroomId: classroomId),
                    );
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.students.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      if (index >= state.students.length) {
                        return Center(
                          child: TextButton.icon(
                            onPressed: state.isLoadingMore
                                ? null
                                : () {
                                    context.read<StudentListBloc>().add(
                                      const StudentListNextPageRequested(),
                                    );
                                  },
                            icon: const Icon(Icons.expand_more_rounded),
                            label: Text(
                              state.isLoadingMore
                                  ? 'Đang tải thêm...'
                                  : 'Tải thêm học sinh (${state.students.length}/${state.totalCount})',
                            ),
                          ),
                        );
                      }

                      final student = state.students[index];
                      return StudentCard(
                        student: student,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.studentDetail,
                            arguments: {
                              'studentId': student.id,
                              'studentName': student.fullName,
                              'canEditTeacherNote': canEditTeacherNote,
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              };
            },
          ),
        ),
      ],
    );
  }
}
