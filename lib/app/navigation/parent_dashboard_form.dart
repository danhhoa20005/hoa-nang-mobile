import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/students/presentation/bloc/student_list/student_list_bloc.dart';
import '../../features/students/presentation/bloc/student_list/student_list_event.dart';
import '../../features/students/presentation/bloc/student_list/student_list_state.dart';
import '../../features/students/presentation/widgets/student_card.dart';
import '../../shared/widgets/app_empty_view.dart';
import '../../shared/widgets/app_error_view.dart';
import '../../shared/widgets/app_loading_view.dart';
import '../../shared/widgets/child_selector_bar.dart';
import '../router/app_routes.dart';
import 'parent_dashboard_action_grid.dart';

/// Biểu mẫu Trang chủ Phụ huynh: cho phép đổi bé đang xem qua `ChildSelectorBar`
/// và truy cập mọi chức năng theo đúng `studentId` đã chọn.
class ParentDashboardForm extends StatelessWidget {
  const ParentDashboardForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentListBloc, StudentListState>(
      builder: (context, state) {
        return switch (state.status) {
          StudentListStatus.initial || StudentListStatus.loading =>
            const AppLoadingView(message: 'Đang tải danh sách bé liên kết...'),
          StudentListStatus.failure => AppErrorView(
            message:
                state.errorMessage ??
                'Không thể tải danh sách con của phụ huynh.',
            onRetry: () {
              context.read<StudentListBloc>().add(const StudentListRequested());
            },
          ),
          StudentListStatus.empty => AppEmptyView(
            title: 'Chưa có hồ sơ học sinh nào được liên kết.',
            subtitle:
                'Vui lòng liên hệ văn phòng nhà trường để gắn hồ sơ của bé vào tài khoản phụ huynh.',
            actionLabel: 'Tải lại',
            onAction: () {
              context.read<StudentListBloc>().add(const StudentListRequested());
            },
          ),
          StudentListStatus.success => Column(
            children: [
              ChildSelectorBar(
                students: state.students,
                selectedStudentId: state.selectedStudent?.id,
                onStudentSelected: (student) {
                  context.read<StudentListBloc>().add(
                    ActiveChildSelected(student),
                  );
                },
              ),
              if (state.selectedStudent != null)
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<StudentListBloc>().add(
                        const StudentListRequested(),
                      );
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        StudentCard(
                          student: state.selectedStudent!,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.studentDetail,
                              arguments: {
                                'studentId': state.selectedStudent!.id,
                                'studentName': state.selectedStudent!.fullName,
                                'canEditTeacherNote': false,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ParentDashboardActionGrid(
                          student: state.selectedStudent!,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        };
      },
    );
  }
}
