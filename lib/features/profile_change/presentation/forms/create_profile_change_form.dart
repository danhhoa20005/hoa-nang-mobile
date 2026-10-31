import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/profile_change_bloc.dart';
import '../bloc/profile_change_event.dart';
import '../bloc/profile_change_state.dart';

/// Biểu mẫu tạo yêu cầu chỉnh sửa hồ sơ học sinh (`CreateProfileChangeForm`).
///
/// Tái sử dụng [AppSectionCard], [AppPrimaryButton] và [ConfirmActionDialog] từ `lib/shared/widgets/`.
class CreateProfileChangeForm extends StatefulWidget {
  const CreateProfileChangeForm({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  State<CreateProfileChangeForm> createState() =>
      _CreateProfileChangeFormState();
}

class _CreateProfileChangeFormState extends State<CreateProfileChangeForm> {
  final _addressCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();
  final _diseaseCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();

  @override
  void dispose() {
    _addressCtrl.dispose();
    _allergiesCtrl.dispose();
    _diseaseCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi yêu cầu cập nhật hồ sơ',
      message:
          'Yêu cầu cập nhật thông tin của bé ${widget.studentName} sẽ được gửi tới Ban giám hiệu phê duyệt. Bạn có chắc chắn muốn gửi?',
      confirmLabel: 'Gửi yêu cầu',
    );
    if (!confirmed || !mounted) return;

    context.read<ProfileChangeBloc>().add(
      ProfileChangeRequestSubmitted(
        studentId: widget.studentId,
        address: _addressCtrl.text,
        allergies: _allergiesCtrl.text,
        disease: _diseaseCtrl.text,
        emergencyContact: _emergencyCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileChangeBloc, ProfileChangeState>(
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
              title: 'Thông tin đề xuất thay đổi cho bé ${widget.studentName}',
              icon: Icons.fact_check_outlined,
              children: [
                TextField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ cư trú mới (nếu thay đổi)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _allergiesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Thông tin dị ứng thực phẩm / thuốc (nếu có)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _diseaseCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tiền sử bệnh lý / lưu ý y tế (nếu có)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _emergencyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại / người liên hệ khẩn cấp',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Gửi nhà trường phê duyệt',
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
