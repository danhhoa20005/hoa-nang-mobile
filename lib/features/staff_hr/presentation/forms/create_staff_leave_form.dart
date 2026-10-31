import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/staff_hr_bloc.dart';
import '../bloc/staff_hr_event.dart';
import '../bloc/staff_hr_state.dart';

/// Biểu mẫu gửi đơn xin nghỉ phép dành cho nhân sự (`CreateStaffLeaveForm`).
class CreateStaffLeaveForm extends StatefulWidget {
  const CreateStaffLeaveForm({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  final String employeeId;
  final String employeeName;

  @override
  State<CreateStaffLeaveForm> createState() => _CreateStaffLeaveFormState();
}

class _CreateStaffLeaveFormState extends State<CreateStaffLeaveForm> {
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Gửi đơn xin nghỉ phép',
      message:
          'Đơn xin nghỉ phép sẽ được gửi tới Ban giám hiệu để phê duyệt. Bạn có chắc chắn muốn gửi?',
      confirmLabel: 'Gửi đơn',
    );
    if (!confirmed || !mounted) return;

    context.read<StaffHrBloc>().add(
      StaffLeaveRequestSubmitted(
        employeeId: widget.employeeId,
        reason: _reasonCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StaffHrBloc, StaffHrState>(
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
              title: 'Đơn xin nghỉ phép — ${widget.employeeName}',
              icon: Icons.event_note_outlined,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: state.draftLeaveType,
                  decoration: const InputDecoration(
                    labelText: 'Loại nghỉ phép',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'annual',
                      child: Text('Nghỉ phép năm'),
                    ),
                    DropdownMenuItem(value: 'sick', child: Text('Nghỉ ốm')),
                    DropdownMenuItem(
                      value: 'personal',
                      child: Text('Việc riêng có lương'),
                    ),
                    DropdownMenuItem(
                      value: 'unpaid',
                      child: Text('Nghỉ không lương'),
                    ),
                    DropdownMenuItem(
                      value: 'compensatory',
                      child: Text('Nghỉ bù'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      context.read<StaffHrBloc>().add(
                        StaffLeaveDraftUpdated(leaveType: value),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppDateSelectorButton(
                      prefixLabel: 'Từ ngày',
                      dateKey: state.draftStartDate,
                      onDateSelected: (date) => context.read<StaffHrBloc>().add(
                        StaffLeaveDraftUpdated(startDate: date),
                      ),
                    ),
                    AppDateSelectorButton(
                      prefixLabel: 'Đến ngày',
                      dateKey: state.draftEndDate,
                      onDateSelected: (date) => context.read<StaffHrBloc>().add(
                        StaffLeaveDraftUpdated(endDate: date),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _reasonCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Lý do xin nghỉ phép (5–500 ký tự) (*)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'Gửi đơn xin nghỉ phép',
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
