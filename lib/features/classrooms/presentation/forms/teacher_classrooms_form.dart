import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/classroom.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../bloc/classroom_state.dart';
import '../widgets/classroom_summary_card.dart';

/// Biểu mẫu hiển thị danh sách Lớp được phân công cho Giáo viên (`TeacherClassroomsForm`).
///
/// Tái sử dụng [ClassroomSelectorBar], [AppLoadingView], [AppErrorView], [AppEmptyView]
/// từ `lib/shared/widgets/` và thẻ [ClassroomSummaryCard] từ `widgets/`.
class TeacherClassroomsForm extends StatelessWidget {
  const TeacherClassroomsForm({super.key});

  void _reload(BuildContext context) {
    context.read<ClassroomBloc>().add(const AssignedClassroomsRequested());
  }

  void _pushClassRoute(
    BuildContext context,
    String routeName,
    Classroom classroom, [
    Map<String, dynamic> extra = const {},
  ]) {
    Navigator.of(context).pushNamed(
      routeName,
      arguments: {
        'classroomId': classroom.id,
        'className': classroom.name,
        ...extra,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassroomBloc, ClassroomState>(
      builder: (context, state) {
        return switch (state.status) {
          ClassroomStatus.initial ||
          ClassroomStatus.loading => const AppLoadingView(
            message: 'Đang tải danh sách lớp được phân công...',
          ),
          ClassroomStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Không thể tải danh sách lớp học.',
            onRetry: () => _reload(context),
          ),
          ClassroomStatus.empty => AppEmptyView(
            title: 'Tài khoản chưa được phân công lớp học nào.',
            subtitle:
                'Vui lòng liên hệ Ban giám hiệu hoặc bộ phận Nhân sự để được phân công lớp.',
            actionLabel: 'Kiểm tra lại',
            onAction: () => _reload(context),
          ),
          ClassroomStatus.success => Column(
            children: [
              ClassroomSelectorBar(
                classrooms: state.classrooms,
                selectedClassroomId: state.selectedClassroom?.id,
                onClassroomSelected: (classroom) {
                  context.read<ClassroomBloc>().add(
                    ActiveClassroomSelected(classroom),
                  );
                },
              ),
              if (state.selectedClassroom != null)
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => _reload(context),
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        ClassroomSummaryCard(
                          classroom: state.selectedClassroom!,
                          onViewStudents: () => _pushClassRoute(
                            context,
                            AppRoutes.studentList,
                            state.selectedClassroom!,
                            {'canEditTeacherNote': true},
                          ),
                          onTakeAttendance: () => _pushClassRoute(
                            context,
                            AppRoutes.classAttendance,
                            state.selectedClassroom!,
                          ),
                          onOpenCareReports: () => _pushClassRoute(
                            context,
                            AppRoutes.dailyCare,
                            state.selectedClassroom!,
                            {'canEdit': true},
                          ),
                          onOpenAnnouncements: () => _pushClassRoute(
                            context,
                            AppRoutes.classAnnouncements,
                            state.selectedClassroom!,
                            {'canCreate': true},
                          ),
                          onOpenPickups: () => _pushClassRoute(
                            context,
                            AppRoutes.pickupList,
                            state.selectedClassroom!,
                            {'canConfirm': true},
                          ),
                          onOpenChat: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.chatList),
                          onOpenTimekeeping: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.staffTimekeeping),
                          onOpenWeeklyMenu: () => _pushClassRoute(
                            context,
                            AppRoutes.weeklyMenu,
                            state.selectedClassroom!,
                            {'includeDietaryAlerts': true},
                          ),
                          onOpenStaffHr: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.staffHrOverview),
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
