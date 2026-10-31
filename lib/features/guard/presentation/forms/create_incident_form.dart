import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/guard_bloc.dart';
import '../bloc/guard_event.dart';
import '../bloc/guard_state.dart';

/// Biểu mẫu báo cáo sự cố an ninh cổng trường (`CreateIncidentForm`).
class CreateIncidentForm extends StatefulWidget {
  const CreateIncidentForm({super.key});

  @override
  State<CreateIncidentForm> createState() => _CreateIncidentFormState();
}

class _CreateIncidentFormState extends State<CreateIncidentForm> {
  String _category = 'other';
  String _severity = 'normal';
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();

  @override
  void dispose() {
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi báo cáo sự cố an ninh',
      message:
          'Báo cáo sự cố sẽ được lưu vào nhật ký trực cổng và thông báo tới Ban giám hiệu nếu ở mức nghiêm trọng/khẩn cấp.',
      confirmLabel: 'Gửi báo cáo',
    );
    if (!confirmed || !mounted) return;

    context.read<GuardBloc>().add(
      GuardIncidentCreated(
        category: _category,
        severity: _severity,
        location: _locationCtrl.text,
        description: _descCtrl.text,
        actionTaken: _actionCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GuardBloc, GuardState>(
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
              title: 'Chi tiết sự cố an ninh / an toàn',
              icon: Icons.warning_amber_rounded,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Loại sự cố'),
                  items: const [
                    DropdownMenuItem(
                      value: 'unauthorized_person',
                      child: Text('Người lạ xâm nhập'),
                    ),
                    DropdownMenuItem(
                      value: 'invalid_picker',
                      child: Text('Người đón chưa ủy quyền'),
                    ),
                    DropdownMenuItem(
                      value: 'child_safety',
                      child: Text('An toàn trẻ em'),
                    ),
                    DropdownMenuItem(
                      value: 'traffic',
                      child: Text('Ùn tắc cổng trường'),
                    ),
                    DropdownMenuItem(
                      value: 'equipment',
                      child: Text('Hư hỏng thiết bị'),
                    ),
                    DropdownMenuItem(value: 'other', child: Text('Sự cố khác')),
                  ],
                  onChanged: (v) {
                    if (v != null) _category = v;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _severity,
                  decoration: const InputDecoration(
                    labelText: 'Mức độ nghiêm trọng',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'normal',
                      child: Text('Bình thường'),
                    ),
                    DropdownMenuItem(
                      value: 'serious',
                      child: Text('Nghiêm trọng'),
                    ),
                    DropdownMenuItem(
                      value: 'emergency',
                      child: Text('Khẩn cấp'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) _severity = v;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Vị trí xảy ra sự cố (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _descCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả chi tiết sự việc (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _actionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Biện pháp đã xử lý tại chỗ (nếu có)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Gửi báo cáo sự cố',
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
