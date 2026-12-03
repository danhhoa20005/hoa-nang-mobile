import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../bloc/principal_module_drilldown_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet Điểm danh toàn trường chỉ đọc (`PR08`) kèm xem chi tiết từng lớp (`GET /reports/class/:classroomId`).
Future<void> showPrincipalAttendanceDrilldownSheet(
  BuildContext context, {
  ExecutiveSummary? initialSummary,
  PrincipalModuleDrilldownBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalModuleDrilldownBloc>();
  if (initialSummary == null) {
    activeBloc.add(const AttendanceOverviewLoaded());
  }
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalModuleDrilldownBloc>.value(
      value: activeBloc,
      child: _AttendanceDrilldownBody(initialSummary: initialSummary),
    ),
  );
  if (owned) await activeBloc.close();
}

class _AttendanceDrilldownBody extends StatefulWidget {
  const _AttendanceDrilldownBody({this.initialSummary});

  final ExecutiveSummary? initialSummary;

  @override
  State<_AttendanceDrilldownBody> createState() => _AttendanceDrilldownBodyState();
}

class _AttendanceDrilldownBodyState extends State<_AttendanceDrilldownBody> {
  ClassAttendanceSummaryItem? _selectedClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      builder: (context, state) {
        final summary = state.executiveSummary ?? widget.initialSummary;
        final bloc = context.read<PrincipalModuleDrilldownBloc>();
        final effectiveStatus = summary != null ? LoadStatus.success : state.status;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    if (_selectedClass != null)
                      IconButton(
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        tooltip: 'Quay lại danh sách lớp',
                        onPressed: () => setState(() => _selectedClass = null),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedClass == null ? 'Điểm danh toàn trường (Chỉ đọc)' : _selectedClass!.className,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (summary != null && summary.today.isNotEmpty)
                            Text(
                              'Ngày ${Formatters.dateKeyDisplay(summary.today)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: _selectedClass != null
                    ? _ClassAttendanceDetailView(
                        classroom: _selectedClass!,
                        dateKey: summary?.today,
                        status: state.detailStatus,
                        report: state.classAttendance,
                        failure: state.detailFailure,
                        onRetry: () => bloc.add(
                          ClassAttendanceDetailLoaded(classroomId: _selectedClass!.classroomId, date: summary?.today),
                        ),
                      )
                    : AsyncContent(
                        status: effectiveStatus,
                        failure: state.failure,
                        onRetry: () => bloc.add(const AttendanceOverviewLoaded()),
                        builder: (context) => _OverviewList(
                          summary: summary!,
                          onSelectClass: (cls) {
                            setState(() => _selectedClass = cls);
                            bloc.add(ClassAttendanceDetailLoaded(classroomId: cls.classroomId, date: summary.today));
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OverviewList extends StatelessWidget {
  const _OverviewList({required this.summary, required this.onSelectClass});

  final ExecutiveSummary summary;
  final ValueChanged<ClassAttendanceSummaryItem> onSelectClass;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final st = summary.students;
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HnStatStrip(
            items: [
              HnStatItem(label: 'Có mặt', value: '${st.attendedToday}/${st.totalEnrolled}', accentColor: sem.success),
              HnStatItem(
                label: 'Vắng mặt',
                value: '${st.excusedAbsentToday + st.unexcusedAbsentToday}',
                accentColor: sem.warning,
              ),
              HnStatItem(
                label: 'Chưa ĐD',
                value: '${st.notCheckedInToday}',
                accentColor: st.notCheckedInToday > 0 ? sem.danger : sem.success,
              ),
            ],
          ),
          if (st.nurseryBlock != null || st.kindergartenBlock != null) ...[
            const AppSectionHeader(title: 'Theo khối độ tuổi', topPadding: AppSpacing.md),
            PrincipalKpiGrid(
              items: [
                if (st.nurseryBlock != null)
                  PrincipalKpiData(
                    label: st.nurseryBlock!.label.isEmpty ? 'Khối Nhà trẻ' : st.nurseryBlock!.label,
                    value: '${st.nurseryBlock!.rate}%',
                    subtitle: '${st.nurseryBlock!.attendedToday}/${st.nurseryBlock!.enrolled} bé đi học',
                    icon: Icons.child_friendly_rounded,
                    tone: StatusTone.primary,
                  ),
                if (st.kindergartenBlock != null)
                  PrincipalKpiData(
                    label: st.kindergartenBlock!.label.isEmpty ? 'Khối Mẫu giáo' : st.kindergartenBlock!.label,
                    value: '${st.kindergartenBlock!.rate}%',
                    subtitle: '${st.kindergartenBlock!.attendedToday}/${st.kindergartenBlock!.enrolled} bé đi học',
                    icon: Icons.school_rounded,
                    tone: StatusTone.info,
                  ),
              ],
            ),
          ],
          AppSectionHeader(title: 'Điểm danh từng lớp (${st.byClass.length})', topPadding: AppSpacing.md),
          if (st.byClass.isEmpty)
            const PrincipalEmptyQueueCard(message: 'Chưa có bảng chi tiết điểm danh theo lớp.')
          else
            HnGroupedCard(
              children: [
                for (final cls in st.byClass)
                  HnGroupedRow(
                    title: cls.className,
                    subtitle:
                        'Có mặt ${cls.attendedToday}/${cls.enrolled} · Vắng ${cls.absentToday} · Chưa ĐD ${cls.notCheckedInToday}',
                    icon: Icons.meeting_room_rounded,
                    tintContainer: cls.notCheckedInToday == 0 ? sBg : wBg,
                    tintForeground: cls.notCheckedInToday == 0 ? sFg : wFg,
                    trailing: AppStatusChip(
                      label: '${cls.attendanceRate}%',
                      tone: cls.attendanceRate >= 85 ? StatusTone.success : StatusTone.warning,
                      dense: true,
                    ),
                    showChevron: true,
                    onTap: () => onSelectClass(cls),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ClassAttendanceDetailView extends StatelessWidget {
  const _ClassAttendanceDetailView({
    required this.classroom,
    required this.status,
    required this.onRetry,
    this.dateKey,
    this.report,
    this.failure,
  });

  final ClassAttendanceSummaryItem classroom;
  final String? dateKey;
  final LoadStatus status;
  final ClassAttendanceReport? report;
  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    return AsyncContent(
      status: status,
      failure: failure,
      onRetry: onRetry,
      builder: (context) {
        final data = report;
        if (data == null) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: PrincipalEmptyQueueCard(message: 'Chưa có dữ liệu điểm danh lớp.'),
          );
        }
        final exceptions = data.details.where((d) => d.status != 'present').toList(growable: false);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnStatStrip(
                items: [
                  HnStatItem(label: 'Có mặt', value: '${data.present}', accentColor: sem.success),
                  HnStatItem(label: 'Đi muộn', value: '${data.late}', accentColor: sem.info),
                  HnStatItem(label: 'Vắng', value: '${data.absent + data.absentPermission}', accentColor: sem.danger),
                ],
              ),
              AppSectionHeader(title: 'Ngoại lệ điểm danh (${exceptions.length})', topPadding: AppSpacing.md),
              if (exceptions.isEmpty)
                const PrincipalEmptyQueueCard(message: 'Tất cả học sinh lớp này đều đi học đúng giờ.')
              else
                HnGroupedCard(
                  children: [
                    for (final row in exceptions) ...[
                      HnGroupedRow(
                        title: row.studentName,
                        subtitle: [
                          if (row.checkInTime != null) 'Đến lúc ${Formatters.time(row.checkInTime)}',
                          if (row.note.isNotEmpty) row.note,
                        ].join(' · '),
                        icon: Icons.child_care_rounded,
                        trailing: _statusChip(row.status),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  static AppStatusChip _statusChip(String status) {
    final (label, tone) = PrincipalApprovalLabels.attendanceStatus(status);
    return AppStatusChip(label: label, tone: tone, dense: true);
  }
}
