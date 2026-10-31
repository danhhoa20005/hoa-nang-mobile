import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../../../../shared/widgets/confirm_action_dialog.dart';
import '../bloc/class_attendance/class_attendance_bloc.dart';
import '../bloc/class_attendance/class_attendance_event.dart';
import '../bloc/class_attendance/class_attendance_state.dart';
import '../widgets/attendance_date_filter_bar.dart';
import '../widgets/student_attendance_row.dart';

/// Biểu mẫu điểm danh lớp hằng ngày dành cho Giáo viên.
///
/// Lắng nghe [ClassAttendanceBloc] để hiển thị danh sách học sinh trong lớp,
/// cập nhật trạng thái từng trẻ và gửi lưu điểm danh hàng loạt hoặc cập nhật bản ghi.
class ClassAttendanceForm extends StatelessWidget {
  const ClassAttendanceForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassAttendanceBloc, ClassAttendanceState>(
      listenWhen: (previous, current) =>
          previous.submissionStatus != current.submissionStatus,
      listener: (context, state) {
        if (state.submissionStatus == ClassAttendanceSubmissionStatus.success &&
            state.successMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.successMessage!)));
        } else if (state.submissionStatus ==
                ClassAttendanceSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            AttendanceDateFilterBar(
              selectedDate: state.selectedDate,
              onDateSelected: (date) {
                context.read<ClassAttendanceBloc>().add(
                  ClassAttendanceDateChanged(date),
                );
              },
            ),
            Expanded(child: _buildContent(context, state)),
            if (state.loadStatus == ClassAttendanceLoadStatus.success)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: state.canSubmit
                        ? () => _confirmAndSubmit(context)
                        : null,
                    icon:
                        state.submissionStatus ==
                            ClassAttendanceSubmissionStatus.submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      state.submissionStatus ==
                              ClassAttendanceSubmissionStatus.submitting
                          ? 'Đang lưu điểm danh...'
                          : 'Lưu điểm danh lớp',
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, ClassAttendanceState state) {
    return switch (state.loadStatus) {
      ClassAttendanceLoadStatus.initial || ClassAttendanceLoadStatus.loading =>
        const AppLoadingView(message: 'Đang tải danh sách điểm danh lớp...'),
      ClassAttendanceLoadStatus.failure => AppErrorView(
        message: state.errorMessage ?? 'Không thể tải điểm danh lớp.',
        onRetry: () => context.read<ClassAttendanceBloc>().add(
          ClassAttendanceDateChanged(state.selectedDate),
        ),
      ),
      ClassAttendanceLoadStatus.empty => const AppEmptyView(
        title: 'Chưa có danh sách học sinh',
        subtitle: 'Lớp học chưa có học sinh hoặc chưa có bản ghi điểm danh.',
      ),
      ClassAttendanceLoadStatus.success => ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final item = state.items[index];
          return StudentAttendanceRow.draft(
            draftItem: item,
            onStatusChanged: (status) {
              context.read<ClassAttendanceBloc>().add(
                ClassAttendanceStudentStatusChanged(
                  studentId: item.studentId,
                  status: status,
                ),
              );
            },
          );
        },
      ),
    };
  }

  Future<void> _confirmAndSubmit(BuildContext context) async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Xác nhận lưu điểm danh',
      message: 'Bạn có chắc chắn muốn lưu kết quả điểm danh của lớp hôm nay?',
      confirmLabel: 'Lưu điểm danh',
    );
    if (confirmed && context.mounted) {
      context.read<ClassAttendanceBloc>().add(const ClassAttendanceSubmitted());
    }
  }
}
