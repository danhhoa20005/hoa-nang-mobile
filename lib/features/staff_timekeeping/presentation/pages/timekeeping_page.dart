import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/my_timekeeping_bloc.dart';
import '../widgets/correction_request_sheet.dart';

/// Màn hình chấm công cá nhân giáo viên (`/teacher/timekeeping`).
class TimekeepingPage extends StatelessWidget {
  const TimekeepingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyTimekeepingBloc>()..add(const MyTimekeepingLoaded()),
      child: const TimekeepingView(),
    );
  }
}

/// Nội dung chấm công cá nhân (tách riêng cho widget test).
class TimekeepingView extends StatefulWidget {
  const TimekeepingView({super.key});

  @override
  State<TimekeepingView> createState() => _TimekeepingViewState();
}

class _TimekeepingViewState extends State<TimekeepingView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyTimekeepingBloc, MyTimekeepingState>(
      listenWhen: (a, b) =>
          (b.failure != null && b.status == LoadStatus.success && a.failure != b.failure) ||
          a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.timekeepingCorrectionSubmitted)));
          setState(() => _tab = 1);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.submitFailure!))));
        } else if (state.failure != null && state.status == LoadStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingTitle)),
        floatingActionButton: BlocSelector<MyTimekeepingBloc, MyTimekeepingState, bool>(
          selector: (s) => s.submitStatus == SubmitStatus.submitting,
          builder: (context, busy) {
            return FloatingActionButton.extended(
              onPressed: busy ? null : () => _openSheet(context),
              icon: busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.edit_calendar_outlined),
              label: Text(l10n.timekeepingAddCorrection),
            );
          },
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment<int>(value: 0, label: Text(l10n.timekeepingRecordsTab)),
                    ButtonSegment<int>(value: 1, label: Text(l10n.timekeepingCorrectionsTab)),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (v) {
                    if (v.isNotEmpty) setState(() => _tab = v.first);
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<MyTimekeepingBloc, MyTimekeepingState>(
                  builder: (context, state) {
                    return AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: _tab == 0 ? l10n.timekeepingEmptyRecords : l10n.timekeepingEmptyCorrections,
                      emptyIcon: Icons.access_time_outlined,
                      onRetry: () => context.read<MyTimekeepingBloc>().add(const MyTimekeepingLoaded()),
                      onRefresh: () async {
                        final bloc = context.read<MyTimekeepingBloc>();
                        bloc.add(const MyTimekeepingRefreshed());
                        await bloc.stream.firstWhere((s) => !s.status.isBusy);
                      },
                      builder: (context) => _tab == 0
                          ? _RecordsList(records: state.data.records, lastUpdated: state.lastUpdated)
                          : _CorrectionsList(corrections: state.data.corrections, lastUpdated: state.lastUpdated),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final bloc = context.read<MyTimekeepingBloc>();
    final input = await showCorrectionRequestSheet(context);
    if (input != null && context.mounted) {
      bloc.add(TimekeepingCorrectionSubmitted(input));
    }
  }
}

class _RecordsList extends StatelessWidget {
  const _RecordsList({required this.records, required this.lastUpdated});

  final List<TimekeepingRecord> records;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    if (records.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [AppEmptyState(title: l10n.timekeepingEmptyRecords, icon: Icons.access_time_outlined)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
      itemCount: records.length + (lastUpdated != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (lastUpdated != null && index == 0) return LastUpdatedLabel(time: lastUpdated);
        final rec = records[lastUpdated != null ? index - 1 : index];
        return _RecordCard(record: rec, locale: locale);
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.locale});

  final TimekeepingRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isIncomplete = record.status == 'incomplete';
    final dayText = record.workday == record.workday.roundToDouble()
        ? record.workday.toInt().toString()
        : record.workday.toStringAsFixed(1);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Formatters.date(record.workDate, locale), style: theme.textTheme.titleSmall),
                    if (record.shift != null)
                      Text(
                        '${record.shift!.name} (${record.shift!.startTime}–${record.shift!.endTime})',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              AppStatusChip(
                label: isIncomplete ? l10n.timekeepingIncomplete : l10n.timekeepingWorkdayValue(dayText),
                tone: isIncomplete ? StatusTone.warning : StatusTone.success,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(
            icon: Icons.login_rounded,
            label: l10n.timekeepingCheckIn,
            value: Formatters.time(record.checkInTime),
          ),
          InfoRow(
            icon: Icons.logout_rounded,
            label: l10n.timekeepingCheckOut,
            value: Formatters.time(record.checkOutTime),
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (record.finalized) AppStatusChip(label: l10n.timekeepingFinalized, tone: StatusTone.info, dense: true),
              if ((record.lateMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingLateMinutes(record.lateMinutes!),
                  tone: StatusTone.warning,
                  dense: true,
                ),
              if ((record.earlyLeaveMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingEarlyMinutes(record.earlyLeaveMinutes!),
                  tone: StatusTone.warning,
                  dense: true,
                ),
              if ((record.overtimeMinutes ?? 0) > 0)
                AppStatusChip(
                  label: l10n.timekeepingOvertimeMinutes(record.overtimeMinutes!),
                  tone: StatusTone.primary,
                  dense: true,
                ),
            ],
          ),
          if (record.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(record.note, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _CorrectionsList extends StatelessWidget {
  const _CorrectionsList({required this.corrections, required this.lastUpdated});

  final List<TimekeepingCorrection> corrections;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    if (corrections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [AppEmptyState(title: l10n.timekeepingEmptyCorrections, icon: Icons.edit_calendar_outlined)],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 88),
      itemCount: corrections.length + (lastUpdated != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (lastUpdated != null && index == 0) return LastUpdatedLabel(time: lastUpdated);
        final item = corrections[lastUpdated != null ? index - 1 : index];
        final typeLabel = item.adjustmentType == 'MISSING_CHECK_OUT'
            ? l10n.timekeepingMissingCheckOut
            : l10n.timekeepingMissingCheckIn;
        final statusChip = _correctionChip(context, item.status);
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${Formatters.date(item.workDate, locale)} · ${item.requestedTime}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  statusChip,
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(typeLabel, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
              if (item.reason.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(item.reason, style: theme.textTheme.bodyMedium),
              ],
              if (item.reviewNote.isNotEmpty) ...[
                const Divider(height: AppSpacing.md),
                Text(
                  item.reviewNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static Widget _correctionChip(BuildContext context, String status) {
    final l10n = context.l10n;
    return switch (status) {
      'draft' => AppStatusChip(label: l10n.timekeepingStatusDraft, tone: StatusTone.neutral, dense: true),
      'expired' => AppStatusChip(label: l10n.timekeepingStatusExpired, tone: StatusTone.neutral, dense: true),
      'revoked' => AppStatusChip(label: l10n.timekeepingStatusRevoked, tone: StatusTone.danger, dense: true),
      _ => StatusPresentation.request(context, status).chip(dense: true),
    };
  }
}
