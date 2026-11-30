import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/parent_attendance_bloc.dart';
import '../widgets/attendance_calendar.dart';
import '../widgets/attendance_record_tile.dart';
import '../widgets/attendance_tally_grid.dart';

/// `/parent/attendance` — lịch điểm danh tháng của con đang chọn (chỉ đọc).
class ParentAttendancePage extends StatelessWidget {
  const ParentAttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final childId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ParentAttendanceBloc>();
        if (childId != null) bloc.add(ParentAttendanceStarted(childId));
        return bloc;
      },
      child: BlocListener<ChildSelectorBloc, ChildSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId != null,
        listener: (context, s) => context.read<ParentAttendanceBloc>().add(ParentAttendanceStarted(s.selectedId!)),
        child: const ParentAttendanceView(),
      ),
    );
  }
}

class ParentAttendanceView extends StatelessWidget {
  const ParentAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendanceParentTitle)),
      body: BlocConsumer<ParentAttendanceBloc, ParentAttendanceState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status.hasContent,
        listener: (context, s) =>
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
        builder: (context, state) {
          if (state.studentId == null) {
            return AppEmptyState(title: l10n.attendanceNoChild, icon: Icons.child_care_outlined);
          }
          final bloc = context.read<ParentAttendanceBloc>();
          final now = SchoolTime.now();
          final month = state.month ?? DateTime(now.year, now.month);
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0),
                child: ChildSwitcher(),
              ),
              _MonthBar(month: month),
              Expanded(
                child: AsyncContent(
                  status: state.status == LoadStatus.empty ? LoadStatus.success : state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => bloc.add(const ParentAttendanceRefreshed()),
                  onRefresh: () async {
                    bloc.add(const ParentAttendanceRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => _Body(state: state, month: month),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
          child: AppButton(
            label: l10n.attendanceRequestLeave,
            icon: Icons.event_busy_outlined,
            variant: AppButtonVariant.tonal,
            onPressed: () => context.push(AttendancePaths.parentLeaveRequestNew),
          ),
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final now = SchoolTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));
    final bloc = context.read<ParentAttendanceBloc>();
    return Row(
      children: [
        IconButton(
          tooltip: l10n.attendancePrevMonth,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => bloc.add(ParentAttendanceMonthChanged(DateTime(month.year, month.month - 1))),
        ),
        Expanded(
          child: Text(
            toBeginningOfSentenceCase(DateFormat.yMMMM(locale).format(month)),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.attendanceNextMonth,
          icon: const Icon(Icons.chevron_right),
          onPressed: canNext
              ? () => bloc.add(ParentAttendanceMonthChanged(DateTime(month.year, month.month + 1)))
              : null,
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.month});

  final ParentAttendanceState state;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        LastUpdatedLabel(time: state.lastUpdated),
        const SizedBox(height: AppSpacing.xs),
        AppSectionHeader(title: l10n.attendanceSummaryTitle),
        AttendanceTallyGrid(tally: state.tally),
        const SizedBox(height: AppSpacing.md),
        AppSectionHeader(title: l10n.attendanceCalendarTitle),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AttendanceCalendar(month: month, byDateKey: state.byDateKey, todayKey: SchoolTime.todayKey()),
              const SizedBox(height: AppSpacing.sm),
              const AttendanceLegend(),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppSectionHeader(title: l10n.attendanceDetailsTitle),
        if (state.records.isEmpty)
          AppEmptyState(title: l10n.attendanceEmptyMonth, icon: Icons.event_note_outlined)
        else
          for (final r in state.records)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AttendanceRecordTile(record: r),
            ),
      ],
    );
  }
}
