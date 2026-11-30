import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_bloc.dart';

/// Nội dung thống kê + bộ lọc + danh sách bàn giao trả trẻ của lớp.
class TeacherRosterList extends StatelessWidget {
  const TeacherRosterList({
    super.key,
    required this.state,
    required this.busy,
    required this.onHandover,
    required this.onUndo,
  });

  final TeacherPickupState state;
  final bool busy;
  final ValueChanged<PickupRosterItem> onHandover;
  final ValueChanged<PickupRosterItem> onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = state.summary;
    final items = state.visibleRoster;
    final isToday = (state.classRoster?.pickupDate ?? '') == SchoolTime.todayKey();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        if (state.needsVerificationReload) ...[
          AppCard(
            color: context.semantic.warningContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pickupsUnknownOutcomeMessage),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.pickupsReloadCheck,
                  icon: Icons.refresh,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () => context.read<TeacherPickupBloc>().add(const TeacherPickupRefreshed()),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.pickupsSummaryTotal,
                value: '${summary.totalStudents}',
                icon: Icons.groups_outlined,
                tone: StatusTone.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: StatTile(
                label: l10n.pickupsSummaryPresent,
                value: '${summary.presentCount}',
                icon: Icons.how_to_reg_outlined,
                tone: StatusTone.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.pickupsSummaryWaiting,
                value: '${summary.waitingCount}',
                icon: Icons.schedule_outlined,
                tone: StatusTone.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: StatTile(
                label: l10n.pickupsSummaryDeparted,
                value: '${summary.departedCount}',
                icon: Icons.verified_outlined,
                tone: StatusTone.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.pickupsFilterWaiting,
                count: state.countFor(PickupRosterFilter.waiting),
                selected: state.filter == PickupRosterFilter.waiting,
                onSelected: (_) =>
                    context.read<TeacherPickupBloc>().add(const TeacherPickupFilterChanged(PickupRosterFilter.waiting)),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterDeparted,
                count: state.countFor(PickupRosterFilter.departed),
                selected: state.filter == PickupRosterFilter.departed,
                onSelected: (_) => context.read<TeacherPickupBloc>().add(
                  const TeacherPickupFilterChanged(PickupRosterFilter.departed),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsFilterAbsent,
                count: state.countFor(PickupRosterFilter.absent),
                selected: state.filter == PickupRosterFilter.absent,
                onSelected: (_) =>
                    context.read<TeacherPickupBloc>().add(const TeacherPickupFilterChanged(PickupRosterFilter.absent)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          hint: l10n.pickupsSearchHint,
          onChanged: (q) => context.read<TeacherPickupBloc>().add(TeacherPickupSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          AppEmptyState(title: l10n.pickupsRosterEmpty, icon: Icons.person_search_outlined)
        else
          for (final item in items) ...[
            _RosterStudentTile(
              item: item,
              busy: busy,
              allowUndo: isToday && item.canUndo,
              onHandover: () => onHandover(item),
              onUndo: () => onUndo(item),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _RosterStudentTile extends StatelessWidget {
  const _RosterStudentTile({
    required this.item,
    required this.busy,
    required this.allowUndo,
    required this.onHandover,
    required this.onUndo,
  });

  final PickupRosterItem item;
  final bool busy;
  final bool allowUndo;
  final VoidCallback onHandover;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final attendance = StatusPresentation.attendance(context, item.attendanceStatus);
    final scheduled = item.scheduledPickup;
    final subtitleParts = <String>[
      if (item.studentCode.isNotEmpty) item.studentCode,
      if (item.departed && item.departedPickerName.isNotEmpty)
        l10n.pickupsDepartedBy(
          [
            item.departedPickerName,
            if (item.departedRelationship.isNotEmpty) '(${item.departedRelationship})',
          ].join(' '),
        ),
      if (item.departed && item.departedAt != null) Formatters.time(item.departedAt),
      if (item.departed && item.departedConfirmedBy.isNotEmpty) item.departedConfirmedBy,
    ];
    return StudentCard(
      name: item.fullName,
      subtitle: subtitleParts.isEmpty ? null : subtitleParts.join(' · '),
      badges: [
        attendance.chip(dense: true),
        if (item.departed)
          StatusPresentation.request(context, 'confirmed').chip(dense: true)
        else if (item.hasActiveSchedule && scheduled != null)
          AppStatusChip(
            label: l10n.pickupsScheduledBadge(scheduled.picker.fullName),
            tone: StatusTone.info,
            icon: Icons.event_available_outlined,
            dense: true,
          ),
      ],
      trailing: item.departed
          ? (allowUndo
                ? AppButton(
                    label: l10n.pickupsUndoAction,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: busy ? null : onUndo,
                  )
                : null)
          : AppButton(
              label: l10n.pickupsHandoverAction,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: busy ? null : onHandover,
            ),
      onTap: (!item.departed && !busy) ? onHandover : null,
    );
  }
}
