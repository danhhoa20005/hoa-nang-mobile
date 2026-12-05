import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../attendance/presentation/widgets/attendance_calendar.dart';
import '../../../attendance/presentation/widgets/attendance_record_tile.dart';
import '../../../attendance/presentation/widgets/attendance_tally_grid.dart';
import '../bloc/student_monthly_attendance_bloc.dart';

/// Mở bottom sheet xem lịch sử điểm danh cá nhân theo từng tháng (hỗ trợ chuyển tháng trước/sau).
Future<void> showStudentMonthlyAttendanceSheet(
  BuildContext context, {
  required String studentId,
  required String studentName,
  StudentMonthlyAttendanceBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<StudentMonthlyAttendanceBloc>(
      create: (_) =>
          (bloc ?? sl<StudentMonthlyAttendanceBloc>())..add(StudentMonthlyAttendanceStarted(studentId: studentId)),
      child: _StudentMonthlyAttendanceSheet(studentName: studentName),
    ),
  );
}

class _StudentMonthlyAttendanceSheet extends StatelessWidget {
  const _StudentMonthlyAttendanceSheet({required this.studentName});

  final String studentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final todayKey = SchoolTime.todayKey();
    final now = SchoolTime.now();
    final currentMonth = DateTime(now.year, now.month);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SafeArea(
        child: BlocBuilder<StudentMonthlyAttendanceBloc, StudentMonthlyAttendanceState>(
          builder: (context, state) {
            final bloc = context.read<StudentMonthlyAttendanceBloc>();
            final prevMonth = DateTime(state.month.year, state.month.month - 1);
            final nextMonth = DateTime(state.month.year, state.month.month + 1);
            final canNext = !nextMonth.isAfter(currentMonth);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.rdClsOpenMonthlyAttBtn, style: theme.textTheme.titleMedium),
                            Text(
                              studentName,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.commonClose,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l10n.attendancePrevMonth,
                          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                          onPressed: () => bloc.add(StudentMonthlyAttendanceMonthChanged(prevMonth)),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Text(
                            DateFormat.yMMMM(locale).format(state.month),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.attendanceNextMonth,
                          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                          onPressed: canNext ? () => bloc.add(StudentMonthlyAttendanceMonthChanged(nextMonth)) : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: switch (state.status) {
                    LoadStatus.initial || LoadStatus.loading => const Padding(
                      padding: AppSpacing.page,
                      child: AppSkeleton(itemCount: 3, lines: 2, showAvatar: false),
                    ),
                    LoadStatus.failure when state.failure != null => AppErrorState(
                      failure: state.failure!,
                      onRetry: () => bloc.add(const StudentMonthlyAttendanceRetried()),
                    ),
                    _ => ListView(
                      controller: scrollController,
                      padding: AppSpacing.page,
                      children: [
                        AttendanceTallyGrid(tally: state.tally),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AttendanceCalendar(
                                month: state.month,
                                byDateKey: state.byDateKey,
                                todayKey: todayKey,
                                onDayTap: (day) => showAttendanceDayDetailSheet(
                                  context,
                                  day: day,
                                  record: state.byDateKey[SchoolTime.dateKey(day)],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const AttendanceLegend(),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (state.records.isEmpty)
                          AppCard(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Text(l10n.attendanceEmptyMonth, style: theme.textTheme.bodyMedium),
                          )
                        else
                          for (final record in state.records)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: AttendanceRecordTile(record: record),
                            ),
                      ],
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
