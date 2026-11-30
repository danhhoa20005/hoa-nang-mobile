import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_staffing_bloc.dart';

/// Màn hình lịch phân công cá nhân (`/teacher/schedule`).
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyStaffingBloc>()..add(MyStaffingLoaded(SchoolTime.now())),
      child: const ScheduleView(),
    );
  }
}

/// Nội dung lịch phân công (tách riêng cho widget test).
class ScheduleView extends StatelessWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyStaffingBloc, MyStaffingState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingScheduleTitle)),
        body: SafeArea(
          child: BlocBuilder<MyStaffingBloc, MyStaffingState>(
            builder: (context, state) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    child: AppDateSelector(
                      date: state.selectedDate,
                      onChanged: (d) => context.read<MyStaffingBloc>().add(MyStaffingLoaded(d)),
                    ),
                  ),
                  Expanded(
                    child: AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: l10n.timekeepingScheduleEmpty,
                      emptyIcon: Icons.calendar_month_outlined,
                      onRetry: () => context.read<MyStaffingBloc>().add(MyStaffingLoaded(state.selectedDate)),
                      onRefresh: () async {
                        final bloc = context.read<MyStaffingBloc>()..add(const MyStaffingRefreshed());
                        await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                      },
                      builder: (context) => _ScheduleBody(data: state.data!, lastUpdated: state.lastUpdated),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({required this.data, required this.lastUpdated});

  final MyStaffingData data;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null) LastUpdatedLabel(time: lastUpdated),
        if (data.classrooms.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingClassroomsSection),
          for (final item in data.classrooms)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _ClassroomCard(item: item),
            ),
        ],
        if (data.shifts.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingShiftsSection),
          for (final shift in data.shifts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Row(
                  children: [
                    Icon(Icons.schedule_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(shift.name, style: theme.textTheme.titleSmall),
                          Text('${shift.startTime} – ${shift.endTime}', style: theme.textTheme.bodyMedium),
                          if (shift.validFrom.isNotEmpty && shift.validUntil.isNotEmpty)
                            Text(
                              '${Formatters.dateKeyDisplay(shift.validFrom)} → ${Formatters.dateKeyDisplay(shift.validUntil)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (data.replacements.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingReplacementsSection),
          for (final rep in data.replacements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rep.targetName.isEmpty ? Formatters.dateKeyDisplay(rep.date) : rep.targetName,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        AppStatusChip(label: l10n.timekeepingCoveringBadge, tone: StatusTone.info, dense: true),
                      ],
                    ),
                    if (rep.absentEmployeeName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.timekeepingReplacingLabel(rep.absentEmployeeName),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                    if (rep.note.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(rep.note, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
        ],
        if (data.duties.isNotEmpty) ...[
          AppSectionHeader(title: l10n.timekeepingDutiesSection),
          for (final duty in data.duties)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${duty.name} (${duty.startTime}–${duty.endTime})', style: theme.textTheme.titleSmall),
                    if (duty.employeeName.isNotEmpty)
                      Text(
                        duty.employeeName,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    if (duty.replacementName.isNotEmpty)
                      Text(l10n.timekeepingReplacingLabel(duty.replacementName), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ClassroomCard extends StatelessWidget {
  const _ClassroomCard({required this.item});

  final StaffingClassroom item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (quotaLabel, quotaTone) = switch (item.quotaStatus) {
      'shortage' => (l10n.timekeepingQuotaShortage, StatusTone.warning),
      'surplus' => (l10n.timekeepingQuotaSurplus, StatusTone.info),
      'off' => (l10n.timekeepingDayOffBadge, StatusTone.neutral),
      _ => (l10n.timekeepingQuotaSufficient, StatusTone.success),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.name, style: theme.textTheme.titleSmall)),
              if (item.isCovering) ...[
                AppStatusChip(label: l10n.timekeepingCoveringBadge, tone: StatusTone.info, dense: true),
                const SizedBox(width: AppSpacing.xs),
              ],
              AppStatusChip(label: quotaLabel, tone: quotaTone, dense: true),
            ],
          ),
          if (item.assignedNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.assignedNames.join(', '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
