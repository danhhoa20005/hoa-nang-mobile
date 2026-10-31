import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../bloc/care_report/care_report_bloc.dart';
import '../bloc/care_report/care_report_event.dart';
import '../bloc/care_report/care_report_state.dart';
import '../widgets/student_private_note_field.dart';

/// Biểu mẫu dành cho giáo viên ghi nhận hoặc cập nhật Sổ chăm sóc cá nhân / lớp.
class SaveCareReportForm extends StatelessWidget {
  const SaveCareReportForm({
    super.key,
    required this.classroomId,
    required this.className,
    this.studentId,
    this.studentName,
  });

  final String classroomId;
  final String className;
  final String? studentId;
  final String? studentName;

  Future<void> _pickReportDate(BuildContext context, String currentKey) async {
    final nowSchool = SchoolDateUtils.toSchoolDateTime(DateTime.now());
    final initial = DateTime.tryParse(currentKey) ?? nowSchool;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(nowSchool) ? nowSchool : initial,
      firstDate: DateTime(nowSchool.year - 1, 1, 1),
      lastDate: DateTime(nowSchool.year, nowSchool.month, nowSchool.day),
    );
    if (picked != null && context.mounted) {
      context.read<CareReportBloc>().add(
        CareReportFieldChanged(
          reportDate: SchoolDateUtils.formatWorkDateKey(picked),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPersonal = studentId != null && studentId!.trim().isNotEmpty;
    return BlocConsumer<CareReportBloc, CareReportState>(
      listenWhen: (prev, curr) =>
          prev.submissionStatus != curr.submissionStatus,
      listener: (context, state) {
        if (state.submissionStatus == CareReportSubmissionStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Đã lưu báo cáo chăm sóc thành công.'),
              ),
            );
          Navigator.of(context).pop(true);
        } else if (state.submissionStatus ==
                CareReportSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.submissionStatus == CareReportSubmissionStatus.submitting;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isPersonal
                    ? 'Học sinh: ${studentName ?? studentId}'
                    : 'Lớp học: $className',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: isSubmitting
                    ? null
                    : () => _pickReportDate(context, state.reportDate),
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  'Ngày báo cáo: ${SchoolDateUtils.formatVietnameseDate(state.reportDate)}',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildMultilineInput(
                label: 'Hoạt động học tập & vui chơi *',
                enabled: !isSubmitting,
                onChanged: (value) => context.read<CareReportBloc>().add(
                  CareReportFieldChanged(activities: value),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildMultilineInput(
                label: 'Tình hình ăn uống *',
                enabled: !isSubmitting,
                onChanged: (value) => context.read<CareReportBloc>().add(
                  CareReportFieldChanged(meals: value),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildMultilineInput(
                label: 'Giấc ngủ trưa *',
                enabled: !isSubmitting,
                onChanged: (value) => context.read<CareReportBloc>().add(
                  CareReportFieldChanged(sleep: value),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildMultilineInput(
                label: 'Tình trạng sức khỏe *',
                enabled: !isSubmitting,
                onChanged: (value) => context.read<CareReportBloc>().add(
                  CareReportFieldChanged(health: value),
                ),
              ),
              if (!isPersonal) ...[
                const SizedBox(height: AppSpacing.md),
                const StudentPrivateNoteField(),
              ],
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: state.canSubmit
                    ? () => context.read<CareReportBloc>().add(
                        const CareReportSubmitted(),
                      )
                    : null,
                child: isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : const Text('Lưu báo cáo chăm sóc'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMultilineInput({
    required String label,
    required bool enabled,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      enabled: enabled,
      maxLines: 2,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
