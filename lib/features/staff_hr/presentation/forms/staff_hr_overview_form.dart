import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/staff_hr_bloc.dart';
import '../bloc/staff_hr_event.dart';
import '../bloc/staff_hr_state.dart';
import '../widgets/staff_leave_request_card.dart';
import '../widgets/staff_payroll_summary_card.dart';

/// Biểu mẫu tổng quan Nhân sự Cá nhân: Phiếu lương & Đơn nghỉ phép (`StaffHrOverviewForm`).
class StaffHrOverviewForm extends StatelessWidget {
  const StaffHrOverviewForm({super.key});

  void _reload(BuildContext context) {
    context.read<StaffHrBloc>().add(const StaffHrOverviewRequested());
  }

  Future<void> _openCreateLeave(
    BuildContext context,
    String employeeId,
    String employeeName,
  ) async {
    final created = await Navigator.of(context).pushNamed(
      AppRoutes.createStaffLeave,
      arguments: {'employeeId': employeeId, 'employeeName': employeeName},
    );
    if (created == true && context.mounted) {
      _reload(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StaffHrBloc, StaffHrState>(
      builder: (context, state) {
        return switch (state.status) {
          StaffHrStatus.initial || StaffHrStatus.loading =>
            const AppLoadingView(message: 'Đang tải hồ sơ nhân sự cá nhân...'),
          StaffHrStatus.failure => AppErrorView(
            message:
                state.errorMessage ??
                'Không thể tải thông tin nhân sự cá nhân.',
            onRetry: () => _reload(context),
          ),
          StaffHrStatus.success => RefreshIndicator(
            onRefresh: () async => _reload(context),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (state.employee != null)
                  AppSectionCard(
                    title: state.employee!.fullName,
                    icon: Icons.badge_outlined,
                    children: [
                      AppKeyValueRow(
                        label: 'Mã nhân sự',
                        value: state.employee!.employeeCode,
                      ),
                      AppKeyValueRow(
                        label: 'Vị trí công tác',
                        value: state.employee!.position,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (state.employee!.id.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: () => _openCreateLeave(
                              context,
                              state.employee!.id,
                              state.employee!.fullName,
                            ),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 18,
                            ),
                            label: const Text('Tạo đơn xin nghỉ phép'),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.md),
                StaffPayrollSummaryCard(
                  month: state.selectedMonth,
                  year: state.selectedYear,
                  payroll: state.payroll,
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.leaveRequests.isEmpty)
                  const AppEmptyView(
                    title: 'Chưa có đơn xin nghỉ phép nào.',
                    subtitle:
                        'Nhấn "Tạo đơn xin nghỉ phép" khi bạn cần đăng ký nghỉ phép năm hoặc nghỉ việc riêng.',
                  )
                else
                  for (final req in state.leaveRequests) ...[
                    StaffLeaveRequestCard(item: req),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
          ),
        };
      },
    );
  }
}
