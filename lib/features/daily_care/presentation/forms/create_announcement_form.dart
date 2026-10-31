import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/class_announcement/class_announcement_bloc.dart';
import '../bloc/class_announcement/class_announcement_event.dart';
import '../bloc/class_announcement/class_announcement_state.dart';

/// Biểu mẫu dành cho giáo viên soạn và đăng Thông báo lớp mới (`title` ≤ 160, `content` ≤ 2000).
///
/// Tái sử dụng [AppPrimaryButton] từ `lib/shared/widgets/`.
class CreateAnnouncementForm extends StatelessWidget {
  const CreateAnnouncementForm({
    super.key,
    required this.classroomId,
    required this.className,
  });

  final String classroomId;
  final String className;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassAnnouncementBloc, ClassAnnouncementState>(
      listenWhen: (prev, curr) =>
          prev.submissionStatus != curr.submissionStatus,
      listener: (context, state) {
        if (state.submissionStatus ==
            ClassAnnouncementSubmissionStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Đã đăng thông báo lớp thành công.'),
              ),
            );
          Navigator.of(context).pop(true);
        } else if (state.submissionStatus ==
                ClassAnnouncementSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.submissionStatus ==
            ClassAnnouncementSubmissionStatus.submitting;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Gửi tới lớp: $className', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !isSubmitting,
                maxLength: ClassAnnouncementState.maxTitleLength,
                onChanged: (value) => context.read<ClassAnnouncementBloc>().add(
                  ClassAnnouncementDraftChanged(title: value),
                ),
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề thông báo *',
                  hintText: 'Nhập tiêu đề ngắn gọn (tối đa 160 ký tự)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !isSubmitting,
                maxLines: 6,
                maxLength: ClassAnnouncementState.maxContentLength,
                onChanged: (value) => context.read<ClassAnnouncementBloc>().add(
                  ClassAnnouncementDraftChanged(content: value),
                ),
                decoration: const InputDecoration(
                  labelText: 'Nội dung chi tiết *',
                  hintText:
                      'Nhập nội dung dặn dò phụ huynh (tối đa 2000 ký tự)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Đăng thông báo',
                loadingLabel: 'Đang đăng thông báo...',
                icon: Icons.send_rounded,
                isLoading: isSubmitting,
                enabled: state.canSubmit,
                onPressed: () => context.read<ClassAnnouncementBloc>().add(
                  const ClassAnnouncementSubmitted(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
