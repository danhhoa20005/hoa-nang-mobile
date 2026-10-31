import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/student_detail/student_detail_bloc.dart';
import '../bloc/student_detail/student_detail_event.dart';
import '../bloc/student_detail/student_detail_state.dart';
import '../widgets/authorized_pickers_section.dart';
import '../widgets/student_basic_info_section.dart';
import '../widgets/student_health_alert_section.dart';
import '../widgets/student_teacher_note_section.dart';
import '../widgets/transfer_history_section.dart';

/// Biểu mẫu hiển thị Hồ sơ chi tiết học sinh và điều phối cập nhật ghi chú của Giáo viên.
class StudentDetailForm extends StatefulWidget {
  const StudentDetailForm({
    super.key,
    required this.studentId,
    this.canEditTeacherNote = false,
  });

  final String studentId;
  final bool canEditTeacherNote;

  @override
  State<StudentDetailForm> createState() => _StudentDetailFormState();
}

class _StudentDetailFormState extends State<StudentDetailForm> {
  final TextEditingController _noteController = TextEditingController();
  String? _loadedStudentId;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentDetailBloc, StudentDetailState>(
      listener: (context, state) {
        if (state.detail != null && _loadedStudentId != state.activeStudentId) {
          _loadedStudentId = state.activeStudentId;
          _noteController.text = state.detail!.notes;
        }
        if (state.feedbackMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.feedbackMessage!)));
        }
      },
      builder: (context, state) {
        if (state.status == StudentDetailStatus.initial ||
            state.status == StudentDetailStatus.loading) {
          return const AppLoadingView(message: 'Đang tải hồ sơ học sinh...');
        }

        if (state.status == StudentDetailStatus.failure ||
            state.detail == null) {
          return AppErrorView(
            message: state.errorMessage ?? 'Không thể tải hồ sơ học sinh.',
            onRetry: () {
              context.read<StudentDetailBloc>().add(
                StudentDetailRequested(widget.studentId),
              );
            },
          );
        }

        final detail = state.detail!;
        return RefreshIndicator(
          onRefresh: () async {
            context.read<StudentDetailBloc>().add(
              StudentDetailRequested(widget.studentId),
            );
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              StudentBasicInfoSection(detail: detail),
              if (!widget.canEditTeacherNote) ...[
                const SizedBox(height: AppSpacing.xs),
                AppPrimaryButton(
                  label: 'Đề xuất cập nhật thông tin hồ sơ',
                  icon: Icons.edit_note_rounded,
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.profileChangeList,
                      arguments: {
                        'studentId': detail.summary.id,
                        'studentName': detail.summary.fullName,
                      },
                    );
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              StudentHealthAlertSection(healthInfo: detail.healthInfo),
              const SizedBox(height: AppSpacing.md),
              AuthorizedPickersSection(pickers: detail.authorizedPickers),
              const SizedBox(height: AppSpacing.md),
              StudentTeacherNoteSection(
                noteController: _noteController,
                currentNote: detail.notes,
                canEdit: widget.canEditTeacherNote,
                isSaving: state.isSavingNote,
                onSave: () {
                  context.read<StudentDetailBloc>().add(
                    StudentTeacherNoteSubmitted(_noteController.text),
                  );
                },
              ),
              if (state.transferHistory.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                TransferHistorySection(records: state.transferHistory),
              ],
            ],
          ),
        );
      },
    );
  }
}
