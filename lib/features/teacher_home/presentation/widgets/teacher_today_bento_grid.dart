import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import 'teacher_home_sections.dart';

/// Khối sĩ số phẳng gộp thanh đo phân đoạn (`T-02` / `T-03`) và danh sách đầu việc đã xác minh (`T-01`).
class TeacherTodayBentoGrid extends StatelessWidget {
  const TeacherTodayBentoGrid({super.key, required this.state, required this.onRetryOverview});

  final TeacherHomeState state;
  final VoidCallback onRetryOverview;

  @override
  Widget build(BuildContext context) {
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final canReports = isTenantModuleEnabled(context, TenantModules.reports);
    final showOverview = canAttendance || canReports;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showOverview) ...[
          _AttendanceHeroAndMeter(
            slice: state.classOverview,
            pickupSlice: isTenantModuleEnabled(context, TenantModules.pickups) ? state.pickup : null,
            canOpenAttendance: canAttendance,
            onRetry: onRetryOverview,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _TeacherDailyChecklist(state: state),
      ],
    );
  }
}

class _AttendanceHeroAndMeter extends StatelessWidget {
  const _AttendanceHeroAndMeter({
    required this.slice,
    required this.pickupSlice,
    required this.canOpenAttendance,
    required this.onRetry,
  });

  final SectionSlice<ClassOverview> slice;
  final SectionSlice<PickupOverview>? pickupSlice;
  final bool canOpenAttendance;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;

    return TeacherSectionFrame<ClassOverview>(
      slice: slice,
      onRetry: onRetry,
      skeletonLines: 3,
      builder: (context, data) {
        final attended = data.present + data.late;
        final absentTotal = data.absent + data.absentPermission;
        final allDone = data.hasExactHeadcount && data.totalStudents > 0 && data.notRecordedCount == 0;
        final pickupData = (pickupSlice != null && pickupSlice!.failure == null) ? pickupSlice!.data : null;

        final String? heroSubtitle;
        if (!data.hasExactHeadcount) {
          heroSubtitle = null;
        } else if (data.totalStudents <= 0) {
          heroSubtitle = l10n.teacherHomeNoStudentsYet;
        } else if (data.notRecordedCount > 0) {
          heroSubtitle = l10n.teacherHomeNotRecordedCount(data.notRecordedCount);
        } else {
          heroSubtitle = l10n.teacherHomeAttendanceCompleted;
        }

        final chips = <Widget>[
          if (data.late > 0)
            AppStatusChip(
              label: l10n.ptUpTeacherLateIncludedNote(data.late),
              tone: StatusTone.warning,
              icon: Icons.schedule_rounded,
              dense: true,
            ),
          if (pickupData != null)
            AppStatusChip(
              label: l10n.ptUpTeacherDepartedBadge(pickupData.departedCount),
              tone: StatusTone.info,
              icon: Icons.directions_walk_rounded,
              dense: true,
            ),
        ];

        final segments = <LucianMeterSegment>[
          LucianMeterSegment(
            label: l10n.statusPresent,
            value: data.present.toDouble(),
            valueText: '${data.present}',
            color: semantic.success,
          ),
          if (data.late > 0)
            LucianMeterSegment(
              label: l10n.statusLate,
              value: data.late.toDouble(),
              valueText: '${data.late}',
              color: semantic.warning,
            ),
          LucianMeterSegment(
            label: l10n.statusAbsent,
            value: absentTotal.toDouble(),
            valueText: '$absentTotal',
            color: semantic.danger,
          ),
          if (data.hasExactHeadcount)
            LucianMeterSegment(
              label: l10n.statusNotRecorded,
              value: data.notRecordedCount.toDouble(),
              valueText: '${data.notRecordedCount}',
              color: scheme.outlineVariant,
              isRemainder: true,
            ),
        ];

        return AppCard(
          color: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle,
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          onTap: canOpenAttendance ? () => pushFromTeacherHome(context, TeacherHomePaths.attendance) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppReadableText(
                            l10n.teacherHomeTodayAttendanceEyebrow.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              fontSize: 10.5,
                            ),
                            preferSingleLine: true,
                          ),
                        ),
                        if (allDone)
                          AppStatusChip(label: l10n.teacherHomeCompleteBadge, tone: StatusTone.success, dense: true),
                        if (canOpenAttendance) ...[
                          const SizedBox(width: AppSpacing.xxs),
                          Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (data.hasExactHeadcount)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        children: [
                          LucianRollingMetric(
                            value: '$attended/${data.totalStudents}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 23,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            l10n.teacherHomePresentSuffix,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    else
                      AppReadableText(
                        l10n.ptUpTeacherHeadcountRecordedOnly(data.recordedCount),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        preferSingleLine: false,
                      ),
                    if (heroSubtitle != null) ...[
                      const SizedBox(height: 2),
                      AppReadableText(
                        heroSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        preferSingleLine: false,
                      ),
                    ],
                    if (chips.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: chips),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              LucianSegmentedMeter(
                title: l10n.teacherHomeClassOverviewTitle,
                summaryText: data.hasExactHeadcount
                    ? l10n.teacherHomeStudentsFraction(data.recordedCount, data.totalStudents)
                    : l10n.teacherHomeStudentsCountChip(data.recordedCount),
                segments: segments,
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _ChecklistVerifyState { done, todo, unverified, neutral }

class _ChecklistEntry {
  const _ChecklistEntry({required this.item, required this.verifyState, this.ctaLabel, this.ctaIcon});

  final LucianChecklistItem item;
  final _ChecklistVerifyState verifyState;
  final String? ctaLabel;
  final IconData? ctaIcon;
}

class _TeacherDailyChecklist extends StatelessWidget {
  const _TeacherDailyChecklist({required this.state});

  final TeacherHomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = <_ChecklistEntry>[
      if (isTenantModuleEnabled(context, TenantModules.attendance)) _buildAttendanceEntry(context),
      if (isTenantModuleEnabled(context, TenantModules.dailyCare)) _buildCareEntry(context),
      if (isTenantModuleEnabled(context, TenantModules.pickups)) _buildPickupEntry(context),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();

    final items = [for (final e in entries) e.item];
    final doneCount = entries.where((e) => e.verifyState == _ChecklistVerifyState.done).length;
    final todoEntries = entries.where((e) => e.verifyState == _ChecklistVerifyState.todo).toList(growable: false);
    final unverifiedCount = entries.where((e) => e.verifyState == _ChecklistVerifyState.unverified).length;
    final todoCount = todoEntries.length;

    final String summary;
    if (doneCount == entries.length) {
      summary = l10n.commonChecklistAllDone;
    } else if (unverifiedCount > 0) {
      summary = l10n.ptUpTeacherChecklistPartialSummary(todoCount, unverifiedCount);
    } else {
      summary = l10n.teacherHomeChecklistRemaining(todoCount);
    }

    final firstTodo = todoEntries.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianChecklistCard(title: l10n.teacherHomeChecklistTitle, subtitle: summary, items: items),
        if (firstTodo != null && firstTodo.ctaLabel != null && firstTodo.item.onTap != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: firstTodo.ctaLabel!,
            icon: firstTodo.ctaIcon,
            variant: AppButtonVariant.tonal,
            onPressed: firstTodo.item.onTap,
          ),
        ],
      ],
    );
  }

  _ChecklistEntry _buildAttendanceEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.classOverview;
    final overview = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.classOverview));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      pushFromTeacherHome(context, TeacherHomePaths.attendance);
    }

    if (overview == null || slice.failure != null || !overview.hasExactHeadcount) {
      final sub = (overview != null && !overview.hasExactHeadcount && slice.failure == null)
          ? l10n.ptUpTeacherHeadcountRecordedOnly(overview.recordedCount)
          : l10n.ptUpTeacherChecklistUnverifiedSub;
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'attendance',
          title: l10n.teacherHomeChecklistAttendanceTitle,
          subtitle: sub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (overview.totalStudents <= 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'attendance',
          title: l10n.teacherHomeChecklistAttendanceTitle,
          subtitle: l10n.teacherHomeNoStudentsYet,
          completed: false,
          tag: l10n.teacherHomeTagOpen,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    final done = overview.notRecordedCount == 0;
    return _ChecklistEntry(
      verifyState: done ? _ChecklistVerifyState.done : _ChecklistVerifyState.todo,
      ctaLabel: l10n.teacherHomeChecklistAttendanceFallback,
      ctaIcon: Icons.fact_check_outlined,
      item: LucianChecklistItem(
        id: 'attendance',
        title: l10n.teacherHomeChecklistAttendanceTitle,
        subtitle: l10n.teacherHomeChecklistAttendanceSubtitle(overview.recordedCount, overview.totalStudents),
        completed: done,
        tag: done ? l10n.teacherHomeTagDone : l10n.teacherHomeTagRemaining(overview.notRecordedCount),
        tagColor: done ? semantic.success : semantic.warning,
        onTap: onTap,
      ),
    );
  }

  _ChecklistEntry _buildCareEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.todayCare;
    final care = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.todayCare));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      context.go(TeacherHomePaths.careTab);
    }

    if (care == null || slice.failure != null) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'care',
          title: l10n.ptUpTeacherChecklistCareTitle,
          subtitle: l10n.ptUpTeacherChecklistUnverifiedSub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    final done = care.hasSentClassReport;
    return _ChecklistEntry(
      verifyState: done ? _ChecklistVerifyState.done : _ChecklistVerifyState.todo,
      ctaLabel: l10n.teacherHomeChecklistCareTitle,
      ctaIcon: Icons.volunteer_activism_outlined,
      item: LucianChecklistItem(
        id: 'care',
        title: l10n.ptUpTeacherChecklistCareTitle,
        subtitle: done
            ? l10n.ptUpTeacherChecklistCareDoneSub(Formatters.time(care.sentAt), care.filledCommonCount)
            : l10n.ptUpTeacherChecklistCareTodoSub,
        completed: done,
        tag: done ? l10n.teacherHomeTagDone : l10n.teacherHomeTagTodo,
        tagColor: done ? semantic.success : semantic.warning,
        onTap: onTap,
      ),
    );
  }

  _ChecklistEntry _buildPickupEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.pickup;
    final pickup = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      pushFromTeacherHome(context, TeacherHomePaths.pickups);
    }

    if (pickup == null || slice.failure != null) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.ptUpTeacherChecklistUnverifiedSub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (pickup.isAllHandedOver) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.done,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.teacherHomePickupPresentSummary(pickup.presentCount, pickup.totalStudents),
          completed: true,
          tag: l10n.teacherHomeTagDone,
          tagColor: semantic.success,
          onTap: onTap,
        ),
      );
    }

    if (pickup.totalStudents <= 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.teacherHomeNoStudentsYet,
          completed: false,
          tag: l10n.teacherHomeTagOpen,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (pickup.unmarkedCount > 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.todo,
        ctaLabel: '${l10n.teacherHomeOperationalOpenAction}: ${l10n.teacherHomeChecklistPickupTitle}',
        ctaIcon: Icons.directions_walk_rounded,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.teacherHomePickupPresentSummary(pickup.presentCount, pickup.totalStudents),
          completed: false,
          tag: l10n.ptUpTeacherTagUnmarked(pickup.unmarkedCount),
          tagColor: semantic.warning,
          onTap: onTap,
        ),
      );
    }

    if (pickup.presentCount == 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.teacherHomePickupPresentSummary(0, pickup.totalStudents),
          completed: false,
          tag: l10n.ptUpTeacherTagAllAbsent,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    return _ChecklistEntry(
      verifyState: _ChecklistVerifyState.todo,
      ctaLabel: '${l10n.teacherHomeOperationalOpenAction}: ${l10n.teacherHomeChecklistPickupTitle}',
      ctaIcon: Icons.directions_walk_rounded,
      item: LucianChecklistItem(
        id: 'pickup',
        title: l10n.teacherHomeChecklistPickupTitle,
        subtitle: l10n.teacherHomePickupPresentSummary(pickup.presentCount, pickup.totalStudents),
        completed: false,
        tag: pickup.waitingCount > 0 ? l10n.teacherHomeTagWaiting(pickup.waitingCount) : l10n.teacherHomeTagOpen,
        tagColor: semantic.warning,
        onTap: onTap,
      ),
    );
  }
}
