import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/parent_feedback/parent_feedback_bloc.dart';
import '../bloc/parent_feedback/parent_feedback_event.dart';
import '../bloc/parent_feedback/parent_feedback_state.dart';

/// Biểu mẫu soạn và gửi góp ý/phản hồi của Phụ huynh (`CreateParentFeedbackForm`).
class CreateParentFeedbackForm extends StatefulWidget {
  const CreateParentFeedbackForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  State<CreateParentFeedbackForm> createState() =>
      _CreateParentFeedbackFormState();
}

class _CreateParentFeedbackFormState extends State<CreateParentFeedbackForm> {
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi góp ý tới nhà trường',
      message:
          'Nội dung phản hồi sẽ được gửi riêng tới Ban quản lý nhà trường. Bạn có chắc chắn muốn gửi?',
      confirmLabel: 'Gửi phản hồi',
    );
    if (!confirmed || !mounted) return;

    context.read<ParentFeedbackBloc>().add(
      ParentFeedbackSubmitted(
        studentId: widget.studentId,
        subject: _subjectCtrl.text,
        message: _messageCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ParentFeedbackBloc, ParentFeedbackState>(
      listenWhen: (prev, curr) =>
          prev.actionMessage != curr.actionMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.actionMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.actionMessage!)));
          Navigator.of(context).pop(true);
          return;
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AppSectionCard(
              title: 'Nội dung góp ý cho bé ${widget.studentName}',
              icon: Icons.mark_email_unread_outlined,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: state.selectedCategory,
                  decoration: const InputDecoration(labelText: 'Nhóm phản hồi'),
                  items: const [
                    DropdownMenuItem(
                      value: 'general',
                      child: Text('Góp ý chung'),
                    ),
                    DropdownMenuItem(
                      value: 'health',
                      child: Text('Sức khỏe & dinh dưỡng'),
                    ),
                    DropdownMenuItem(
                      value: 'tuition',
                      child: Text('Học phí & khoản thu'),
                    ),
                    DropdownMenuItem(
                      value: 'service',
                      child: Text('Dịch vụ chăm sóc'),
                    ),
                    DropdownMenuItem(
                      value: 'complaint',
                      child: Text('Khiếu nại / góp ý khẩn'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      context.read<ParentFeedbackBloc>().add(
                        ParentFeedbackCategoryChanged(value),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _subjectCtrl,
                  maxLength: 160,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề phản hồi (3–160 ký tự)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _messageCtrl,
                  minLines: 4,
                  maxLines: 6,
                  maxLength: 3000,
                  decoration: const InputDecoration(
                    labelText: 'Nội dung chi tiết (10–3000 ký tự)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Gửi tới Ban quản lý',
                  icon: Icons.send_rounded,
                  isLoading: state.isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
