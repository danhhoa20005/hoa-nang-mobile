import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/timekeeping_bloc.dart';
import '../bloc/timekeeping_event.dart';
import '../bloc/timekeeping_state.dart';
import '../widgets/staff_attendance_record_card.dart';
import '../widgets/staff_check_in_card.dart';

/// Biểu mẫu bảng chấm công cá nhân của Giáo viên và Bảo vệ (`StaffTimekeepingForm` — `P2-02`).
class StaffTimekeepingForm extends StatefulWidget {
  const StaffTimekeepingForm({super.key});

  @override
  State<StaffTimekeepingForm> createState() => _StaffTimekeepingFormState();
}

class _StaffTimekeepingFormState extends State<StaffTimekeepingForm> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    context.read<TimekeepingBloc>().add(const MyTimekeepingRequested());
  }

  Future<void> _openCorrection() async {
    final created = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.createTimekeepingCorrection);
    if (created == true && mounted) {
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TimekeepingBloc, TimekeepingState>(
      listenWhen: (prev, curr) =>
          prev.actionMessage != curr.actionMessage ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        final msg = state.actionMessage ?? state.errorMessage;
        if (msg != null && state.status == TimekeepingStatus.success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
          if (state.actionMessage != null) _noteCtrl.clear();
        }
      },
      builder: (context, state) {
        return switch (state.status) {
          TimekeepingStatus.initial || TimekeepingStatus.loading =>
            const AppLoadingView(message: 'Đang tải bảng chấm công cá nhân...'),
          TimekeepingStatus.failure => AppErrorView(
            message:
                state.errorMessage ??
                'Không thể tải dữ liệu chấm công cá nhân.',
            onRetry: _reload,
          ),
          TimekeepingStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                StaffCheckInCard(
                  noteController: _noteCtrl,
                  isSubmitting: state.isSubmitting,
                  onCheckIn: () {
                    context.read<TimekeepingBloc>().add(
                      ManualCheckInSubmitted(note: _noteCtrl.text),
                    );
                  },
                  onOpenCorrection: _openCorrection,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Lịch sử ngày công gần đây (${state.records.length})',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                if (state.records.isEmpty)
                  const AppEmptyView(
                    title: 'Chưa có bản ghi chấm công nào trong tháng.',
                    icon: Icons.calendar_today_outlined,
                  )
                else
                  for (final rec in state.records)
                    StaffAttendanceRecordCard(record: rec),
                if (state.corrections.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Đơn chấm công bù đã gửi (${state.corrections.length})',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final corr in state.corrections)
                    AppSectionCard(
                      title:
                          'Ngày công: ${SchoolDateUtils.formatVietnameseDate(corr.workDate)}',
                      icon: Icons.edit_calendar_outlined,
                      iconColor: AppColors.warning,
                      trailing: AppStatusBadge.fromStatus(
                        status: corr.status,
                        label: corr.statusLabel,
                      ),
                      children: [
                        AppKeyValueRow(label: 'Lý do', value: corr.reason),
                      ],
                    ),
                ],
              ],
            ),
          ),
        };
      },
    );
  }
}
