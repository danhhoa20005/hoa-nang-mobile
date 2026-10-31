import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../bloc/leave_request/leave_request_bloc.dart';
import '../bloc/leave_request/leave_request_event.dart';
import '../bloc/leave_request/leave_request_state.dart';

/// Biểu mẫu tạo mới đơn xin nghỉ học dành cho Phụ huynh.
///
/// Lắng nghe [LeaveRequestBloc] để chọn khoảng ngày nghỉ, nhập lý do (5–1000 ký tự)
/// và gửi yêu cầu `POST /api/attendance/leave-requests`.
class CreateLeaveRequestForm extends StatelessWidget {
  const CreateLeaveRequestForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  /// Mã định danh học sinh xin nghỉ.
  final String studentId;

  /// Họ và tên học sinh xin nghỉ.
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LeaveRequestBloc, LeaveRequestState>(
      listenWhen: (previous, current) =>
          previous.submissionStatus != current.submissionStatus,
      listener: (context, state) {
        if (state.submissionStatus == LeaveRequestSubmissionStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Đã gửi đơn xin nghỉ học thành công.'),
              ),
            );
          Navigator.of(context).maybePop(state.createdRequest);
        } else if (state.submissionStatus ==
                LeaveRequestSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.submissionStatus == LeaveRequestSubmissionStatus.submitting;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Học sinh: $studentName', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () => _pickDate(
                              context,
                              state.startDate,
                              (date) => context.read<LeaveRequestBloc>().add(
                                LeaveRequestStartDateChanged(date),
                              ),
                            ),
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        'Từ: ${SchoolDateUtils.formatVietnameseDate(state.startDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () => _pickDate(
                              context,
                              state.endDate,
                              (date) => context.read<LeaveRequestBloc>().add(
                                LeaveRequestEndDateChanged(date),
                              ),
                            ),
                      icon: const Icon(Icons.event, size: 18),
                      label: Text(
                        'Đến: ${SchoolDateUtils.formatVietnameseDate(state.endDate)}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !isSubmitting,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Lý do xin nghỉ học (5 – 1000 ký tự)',
                  hintText: 'Nhập lý do xin nghỉ học cho bé...',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => context.read<LeaveRequestBloc>().add(
                  LeaveRequestReasonChanged(value),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: state.canSubmit
                    ? () => context.read<LeaveRequestBloc>().add(
                        LeaveRequestSubmitted(studentId: studentId),
                      )
                    : null,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(
                  isSubmitting ? 'Đang gửi đơn...' : 'Gửi đơn xin nghỉ',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    String currentKey,
    ValueChanged<String> onSelected,
  ) async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(currentKey) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      onSelected(SchoolDateUtils.formatWorkDateKey(picked));
    }
  }
}
