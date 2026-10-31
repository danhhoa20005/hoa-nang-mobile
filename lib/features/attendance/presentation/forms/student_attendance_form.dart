import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/student_attendance/student_attendance_bloc.dart';
import '../bloc/student_attendance/student_attendance_event.dart';
import '../bloc/student_attendance/student_attendance_state.dart';
import '../widgets/attendance_date_filter_bar.dart';
import '../widgets/student_attendance_row.dart';

/// Biểu mẫu và bố cục màn hình Lịch sử điểm danh của học sinh trên điện thoại.
///
/// Lắng nghe [StudentAttendanceBloc] để kết xuất bộ lọc khoảng ngày,
/// dải 4 ô thống kê chuyên cần cân đối và danh sách các ngày điểm danh của trẻ.
class StudentAttendanceForm extends StatelessWidget {
  const StudentAttendanceForm({super.key});

  Widget _statPill(String label, int count, Color fgColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
          horizontal: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: AppTextStyles.titleMedium.copyWith(
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium.copyWith(color: fgColor),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentAttendanceBloc, StudentAttendanceState>(
      builder: (context, state) {
        return Column(
          children: [
            AttendanceDateFilterBar(
              startDate: state.startDate,
              endDate: state.endDate,
              onDateRangeChanged: (start, end) {
                context.read<StudentAttendanceBloc>().add(
                  StudentAttendanceDateRangeChanged(
                    startDate: start,
                    endDate: end,
                  ),
                );
              },
            ),
            if (state.status == StudentAttendanceLoadStatus.success)
              _buildSummaryStrip(context, state),
            Expanded(child: _buildBody(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildSummaryStrip(
    BuildContext context,
    StudentAttendanceState state,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      child: Row(
        children: [
          _statPill(
            'Có mặt',
            state.presentCount,
            AppColors.success,
            isDark ? AppColors.darkSurfaceVariant : AppColors.successLight,
          ),
          const SizedBox(width: AppSpacing.xs),
          _statPill(
            'Đi muộn',
            state.lateCount,
            AppColors.warning,
            isDark ? AppColors.darkSurfaceVariant : AppColors.warningLight,
          ),
          const SizedBox(width: AppSpacing.xs),
          _statPill(
            'Có phép',
            state.permissionCount,
            AppColors.primary,
            isDark ? AppColors.darkSurfaceVariant : AppColors.primaryLight,
          ),
          const SizedBox(width: AppSpacing.xs),
          _statPill(
            'Vắng',
            state.absentCount,
            AppColors.danger,
            isDark ? AppColors.darkSurfaceVariant : AppColors.dangerLight,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, StudentAttendanceState state) {
    return switch (state.status) {
      StudentAttendanceLoadStatus.initial ||
      StudentAttendanceLoadStatus.loading => const AppLoadingView(
        message: 'Đang tải lịch sử điểm danh...',
      ),
      StudentAttendanceLoadStatus.failure => AppErrorView(
        message: state.errorMessage ?? 'Không thể tải lịch sử điểm danh.',
        onRetry: () => context.read<StudentAttendanceBloc>().add(
          const StudentAttendanceRefreshed(),
        ),
      ),
      StudentAttendanceLoadStatus.empty => const AppEmptyView(
        title: 'Chưa có dữ liệu điểm danh',
        subtitle: 'Không có bản ghi điểm danh nào trong khoảng thời gian này.',
        icon: Icons.event_busy_outlined,
      ),
      StudentAttendanceLoadStatus.success => RefreshIndicator(
        onRefresh: () async {
          context.read<StudentAttendanceBloc>().add(
            const StudentAttendanceRefreshed(),
          );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: state.records.length,
          itemBuilder: (context, index) {
            return StudentAttendanceRow.history(record: state.records[index]);
          },
        ),
      ),
    };
  }
}
