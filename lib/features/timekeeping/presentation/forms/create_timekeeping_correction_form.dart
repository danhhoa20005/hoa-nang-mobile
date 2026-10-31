import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/timekeeping_bloc.dart';
import '../bloc/timekeeping_event.dart';
import '../bloc/timekeeping_state.dart';

/// Biểu mẫu gửi đơn chấm công bù / điều chỉnh giờ công (`CreateTimekeepingCorrectionForm`).
class CreateTimekeepingCorrectionForm extends StatefulWidget {
  const CreateTimekeepingCorrectionForm({super.key});

  @override
  State<CreateTimekeepingCorrectionForm> createState() =>
      _CreateTimekeepingCorrectionFormState();
}

class _CreateTimekeepingCorrectionFormState
    extends State<CreateTimekeepingCorrectionForm> {
  final _reasonCtrl = TextEditingController();
  final _checkInCtrl = TextEditingController(text: '07:30');
  final _checkOutCtrl = TextEditingController(text: '17:00');

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _checkInCtrl.dispose();
    _checkOutCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi đơn chấm công bù',
      message:
          'Đơn đề xuất điều chỉnh giờ công sẽ được gửi tới Ban giám hiệu phê duyệt. Bạn có chắc chắn muốn gửi?',
      confirmLabel: 'Gửi đơn',
    );
    if (!confirmed || !mounted) return;

    context.read<TimekeepingBloc>().add(
      TimekeepingCorrectionSubmitted(
        reason: _reasonCtrl.text,
        requestedCheckInTime: _checkInCtrl.text,
        requestedCheckOutTime: _checkOutCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TimekeepingBloc, TimekeepingState>(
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
              title: 'Thông tin đề xuất điều chỉnh ngày công',
              icon: Icons.edit_calendar_outlined,
              children: [
                AppDateSelectorButton(
                  prefixLabel: 'Ngày công',
                  dateKey: state.selectedWorkDate,
                  onDateSelected: (nextDateKey) => context
                      .read<TimekeepingBloc>()
                      .add(CorrectionWorkDateSelected(nextDateKey)),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _checkInCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Giờ vào ca đề xuất (HH:mm)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _checkOutCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Giờ tan ca đề xuất (HH:mm)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _reasonCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Lý do chấm công bù / điều chỉnh (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Gửi đơn chờ phê duyệt',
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
