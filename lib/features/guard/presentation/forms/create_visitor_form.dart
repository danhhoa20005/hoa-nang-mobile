import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/guard_bloc.dart';
import '../bloc/guard_event.dart';
import '../bloc/guard_state.dart';

/// Biểu mẫu ghi nhận khách đến liên hệ công tác tại cổng trường (`CreateVisitorForm`).
class CreateVisitorForm extends StatefulWidget {
  const CreateVisitorForm({super.key});

  @override
  State<CreateVisitorForm> createState() => _CreateVisitorFormState();
}

class _CreateVisitorFormState extends State<CreateVisitorForm> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _purposeCtrl.dispose();
    _hostCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<GuardBloc>().add(
      GuardVisitorCreated(
        fullName: _nameCtrl.text,
        purpose: _purposeCtrl.text,
        hostName: _hostCtrl.text,
        phone: _phoneCtrl.text,
        organization: _orgCtrl.text,
        vehiclePlate: _plateCtrl.text,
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
              title: 'Thông tin khách vào cổng trường',
              icon: Icons.person_add_alt_1_rounded,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên khách (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _purposeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Mục đích liên hệ / công tác (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _hostCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Người / bộ phận cần gặp (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại liên hệ',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _orgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Đơn vị / cơ quan',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _plateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Biển số phương tiện (nếu có)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Ghi nhận khách vào trường',
                  icon: Icons.check_circle_outline_rounded,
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
