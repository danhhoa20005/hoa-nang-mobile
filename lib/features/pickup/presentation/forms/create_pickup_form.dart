import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_date_selector_button.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/pickup_record.dart';
import '../bloc/pickup_bloc.dart';
import '../bloc/pickup_event.dart';
import '../bloc/pickup_state.dart';
import '../widgets/authorized_picker_selector.dart';

/// Biểu mẫu phụ huynh đăng ký lịch đón trẻ mới ([CreatePickupForm]).
///
/// Tái sử dụng [AppDateSelectorButton] và [AppPrimaryButton] từ `lib/shared/widgets/`.
class CreatePickupForm extends StatelessWidget {
  const CreatePickupForm({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.pickers,
  });

  final String studentId;
  final String studentName;
  final List<PickupPickerCandidate> pickers;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return BlocConsumer<PickupBloc, PickupState>(
      listenWhen: (prev, curr) =>
          prev.submissionStatus != curr.submissionStatus,
      listener: (context, state) {
        if (state.submissionStatus == PickupSubmissionStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  state.actionMessage ?? 'Đã đăng ký lịch đón thành công.',
                ),
              ),
            );
          Navigator.of(context).pop(true);
        } else if (state.submissionStatus == PickupSubmissionStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Học sinh: $studentName',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('1. Chọn ngày đón', style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              AppDateSelectorButton(
                dateKey: state.pickupDate,
                enabled: !state.isSubmitting,
                firstDate: DateTime(now.year, now.month, now.day),
                lastDate: now.add(const Duration(days: 60)),
                onDateSelected: (date) =>
                    context.read<PickupBloc>().add(PickupDateChanged(date)),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                '2. Chọn người được ủy quyền đón',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              AuthorizedPickerSelector(
                pickers: pickers,
                selectedPickerId: state.selectedPickerId,
                onSelected: (pickerId) => context.read<PickupBloc>().add(
                  PickupPickerSelected(pickerId),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !state.isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Giờ đón dự kiến (HH:mm, ví dụ 16:30)',
                  hintText: '16:30',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => context.read<PickupBloc>().add(
                  PickupExpectedTimeChanged(value),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: !state.isSubmitting,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú dặn dò giáo viên (tùy chọn)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) =>
                    context.read<PickupBloc>().add(PickupNoteChanged(value)),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Đăng ký lịch đón',
                loadingLabel: 'Đang gửi...',
                icon: Icons.check_circle_outline,
                isLoading: state.isSubmitting,
                enabled: pickers.isNotEmpty,
                onPressed: () => context.read<PickupBloc>().add(
                  PickupCreateSubmitted(studentId: studentId),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
