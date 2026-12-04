import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import 'teacher_home_sections.dart';

/// Khối trạng thái sĩ số pastel xanh dịu ([HnStatusHeroCard] + **Lucian #098** + **Lucian #472**)
/// và danh sách đầu việc tương tác ([LucianChecklistCard] **#014**) cho màn Hôm nay giáo viên (T01).
class TeacherTodayBentoGrid extends StatelessWidget {
  const TeacherTodayBentoGrid({super.key, required this.state, required this.onRetryOverview});

  final TeacherHomeState state;
  final VoidCallback onRetryOverview;

  @override
  Widget build(BuildContext context) {
    final showOverview = isTenantModuleEnabled(context, TenantModules.reports);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showOverview) ...[
          _AttendanceHeroAndMeter(slice: state.classOverview, onRetry: onRetryOverview),
          const SizedBox(height: AppSpacing.sm),
        ],
        _TeacherDailyChecklist(state: state),
      ],
    );
  }
}

class _AttendanceHeroAndMeter extends StatelessWidget {
  const _AttendanceHeroAndMeter({required this.slice, required this.onRetry});

  final SectionSlice<ClassOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final heroTitleColor = isDark ? const Color(0xFFECFDF3) : const Color(0xFF1D4F2B);

    return TeacherSectionFrame<ClassOverview>(
      slice: slice,
      onRetry: onRetry,
      skeletonLines: 3,
      builder: (context, data) {
        final attended = data.present + data.late;
        final absentTotal = data.absent + data.absentPermission;
        final allDone = data.totalStudents > 0 && data.notRecordedCount == 0;
        // HN-024: Không bao giờ hiển thị "Đã hoàn tất điểm danh" khi lớp chưa có học sinh nào (totalStudents == 0).
        final heroSubtitle = data.totalStudents <= 0
            ? l10n.teacherHomeNoStudentsYet
            : (data.notRecordedCount > 0
                  ? l10n.teacherHomeNotRecordedCount(data.notRecordedCount)
                  : l10n.teacherHomeAttendanceCompleted);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HnStatusHeroCard(
              tone: data.totalStudents <= 0 ? HnHeroTone.info : HnHeroTone.mint,
              eyebrow: l10n.teacherHomeTodayAttendanceEyebrow,
              headline: l10n.teacherHomePresentCountLabel(attended, data.totalStudents),
              headlineWidget: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  LucianRollingMetric(
                    value: '$attended/${data.totalStudents}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: heroTitleColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    l10n.teacherHomePresentSuffix,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: heroTitleColor.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              subtitle: heroSubtitle,
              badge: allDone
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: semantic.success.withValues(alpha: isDark ? 0.28 : 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.teacherHomeCompleteBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: heroTitleColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    )
                  : null,
              mascotAsset: HoaNangKitAssets.glassFullBody,
              onTap: () => context.push(TeacherHomePaths.attendance),
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            LucianSegmentedMeter(
              title: l10n.teacherHomeClassOverviewTitle,
              summaryText: l10n.teacherHomeStudentsFraction(data.recordedCount, data.totalStudents),
              segments: [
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
                LucianMeterSegment(
                  label: l10n.statusNotRecorded,
                  value: data.notRecordedCount.toDouble(),
                  valueText: '${data.notRecordedCount}',
                  color: scheme.outlineVariant,
                  isRemainder: true,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _TeacherDailyChecklist extends StatelessWidget {
  const _TeacherDailyChecklist({required this.state});

  final TeacherHomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final overview = state.classOverview.data;
    final pickup = state.pickup.data;

    final attendanceDone = overview != null && overview.totalStudents > 0 && overview.notRecordedCount == 0;
    final pickupDone = pickup != null && pickup.presentCount > 0 && pickup.waitingCount == 0;

    final items = <LucianChecklistItem>[
      if (isTenantModuleEnabled(context, TenantModules.attendance))
        LucianChecklistItem(
          id: 'attendance',
          title: l10n.teacherHomeChecklistAttendanceTitle,
          subtitle: overview != null
              ? l10n.teacherHomeChecklistAttendanceSubtitle(overview.recordedCount, overview.totalStudents)
              : l10n.teacherHomeChecklistAttendanceFallback,
          completed: attendanceDone,
          tag: attendanceDone
              ? l10n.teacherHomeTagDone
              : (overview != null && overview.notRecordedCount > 0
                    ? l10n.teacherHomeTagRemaining(overview.notRecordedCount)
                    : l10n.teacherHomeTagTodo),
          tagColor: attendanceDone ? semantic.success : semantic.warning,
          onTap: () => context.push(TeacherHomePaths.attendance),
        ),
      if (isTenantModuleEnabled(context, TenantModules.dailyCare))
        LucianChecklistItem(
          id: 'care',
          title: l10n.teacherHomeChecklistCareTitle,
          subtitle: l10n.teacherHomeChecklistCareSubtitle,
          completed: false,
          tag: l10n.commonToday,
          tagColor: semantic.info,
          onTap: () => context.go(TeacherHomePaths.careTab),
        ),
      if (isTenantModuleEnabled(context, TenantModules.pickups))
        LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: pickup != null
              ? l10n.teacherHomePickupPresentSummary(pickup.presentCount, pickup.totalStudents)
              : l10n.teacherHomeChecklistPickupFallback,
          completed: pickupDone,
          tag: pickup == null
              ? l10n.teacherHomeTagOpen
              : (pickupDone ? l10n.teacherHomeTagDone : l10n.teacherHomeTagWaiting(pickup.waitingCount)),
          tagColor: pickupDone ? semantic.success : semantic.warning,
          onTap: () => context.push(TeacherHomePaths.pickups),
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();
    final remaining = items.where((i) => !i.completed).length;

    return LucianChecklistCard(
      title: l10n.teacherHomeChecklistTitle,
      subtitle: remaining == 0 ? l10n.commonChecklistAllDone : l10n.teacherHomeChecklistRemaining(remaining),
      items: items,
    );
  }
}
