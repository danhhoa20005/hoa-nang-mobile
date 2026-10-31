import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_empty_view.dart';
import '../../../../shared/widgets/app_error_view.dart';
import '../../../../shared/widgets/app_loading_view.dart';
import '../bloc/care_report/care_report_bloc.dart';
import '../bloc/care_report/care_report_event.dart';
import '../bloc/care_report/care_report_state.dart';
import '../widgets/care_metric_card.dart';

/// Biểu mẫu hiển thị danh sách Sổ chăm sóc cá nhân và Sổ chăm sóc lớp học.
///
/// Lắng nghe [CareReportBloc] để hiển thị đủ các trạng thái tải, rỗng, lỗi và
/// danh sách báo cáo chăm sóc hằng ngày.
class DailyCareForm extends StatelessWidget {
  const DailyCareForm({
    super.key,
    this.studentId,
    this.studentName,
    this.classroomId,
    this.className,
    this.canEdit = false,
  });

  final String? studentId;
  final String? studentName;
  final String? classroomId;
  final String? className;
  final bool canEdit;

  Future<void> _openEditor(BuildContext context) async {
    final activeClassroomId = classroomId ?? '';
    if (activeClassroomId.trim().isEmpty) return;

    final saved = await Navigator.of(context).pushNamed(
      AppRoutes.saveCareReport,
      arguments: {
        'classroomId': activeClassroomId,
        'className': className ?? 'Lớp học',
        'studentId': studentId,
        'studentName': studentName,
      },
    );
    if (saved == true && context.mounted) {
      context.read<CareReportBloc>().add(
        CareReportsRequested(studentId: studentId, classroomId: classroomId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canEdit && (classroomId ?? '').trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: ElevatedButton.icon(
              onPressed: () => _openEditor(context),
              icon: const Icon(Icons.edit_note_rounded),
              label: Text(
                (studentId ?? '').trim().isNotEmpty
                    ? 'Ghi sổ chăm sóc cá nhân'
                    : 'Ghi sổ chăm sóc lớp',
              ),
            ),
          ),
        Expanded(
          child: BlocBuilder<CareReportBloc, CareReportState>(
            builder: (context, state) {
              if (state.loadStatus == CareReportLoadStatus.initial ||
                  state.loadStatus == CareReportLoadStatus.loading) {
                return const AppLoadingView(message: 'Đang tải sổ chăm sóc...');
              }

              if (state.loadStatus == CareReportLoadStatus.failure) {
                return AppErrorView(
                  message:
                      state.errorMessage ??
                      'Không thể tải dữ liệu sổ chăm sóc.',
                  onRetry: () => context.read<CareReportBloc>().add(
                    CareReportsRequested(
                      studentId: studentId,
                      classroomId: classroomId,
                    ),
                  ),
                );
              }

              if (state.loadStatus == CareReportLoadStatus.empty) {
                return AppEmptyView(
                  title: 'Chưa có sổ chăm sóc nào',
                  subtitle:
                      'Các nhận xét ăn, ngủ, sức khỏe và hoạt động trong ngày sẽ hiển thị tại đây.',
                  icon: Icons.menu_book_outlined,
                  actionLabel: 'Làm mới',
                  onAction: () => context.read<CareReportBloc>().add(
                    CareReportsRequested(
                      studentId: studentId,
                      classroomId: classroomId,
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  context.read<CareReportBloc>().add(
                    CareReportsRequested(
                      studentId: studentId,
                      classroomId: classroomId,
                    ),
                  );
                },
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    if (state.studentReports.isNotEmpty) ...[
                      Text(
                        studentName != null && studentName!.trim().isNotEmpty
                            ? 'Sổ chăm sóc bé $studentName'
                            : 'Sổ chăm sóc cá nhân',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final report in state.studentReports)
                        CareMetricCard(
                          reportTitle: 'Nhận xét cá nhân',
                          reportDate: report.reportDate,
                          activities: report.activities,
                          meals: report.meals,
                          sleep: report.sleep,
                          health: report.health,
                          recordedByName: report.recordedByName,
                        ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (state.classReports.isNotEmpty) ...[
                      Text(
                        className != null && className!.trim().isNotEmpty
                            ? 'Sổ chăm sóc chung — $className'
                            : 'Sổ chăm sóc chung của lớp',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final report in state.classReports)
                        CareMetricCard(
                          reportTitle: report.className.isNotEmpty
                              ? 'Lớp ${report.className}'
                              : 'Báo cáo chăm sóc lớp',
                          reportDate: report.reportDate,
                          activities: report.activities,
                          meals: report.meals,
                          sleep: report.sleep,
                          health: report.health,
                          recordedByName: report.recordedByName,
                          studentNotes: report.studentNotes,
                        ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
