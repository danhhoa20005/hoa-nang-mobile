import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/hr_directory_state.dart';

/// Khối thẻ hero tông mint (`HnStatusHeroCard`) + dải 3 chỉ số (`HnStatStrip` · **Lucian #098**) cho Tab 1 HR.
class HrHomeHeroStrip extends StatelessWidget {
  const HrHomeHeroStrip({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final total = state.employees.length;
    final active = state.activeCount;
    final activePct = total == 0 ? 0 : ((active / total) * 100).round();
    final heroTitleColor = isDark ? AppPalette.darkOnBrandContainer : AppPalette.onBrandContainer;
    final headlineText = l10n.hrOpsHeroActiveHeadline(active, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatusHeroCard(
          tone: HnHeroTone.mint,
          eyebrow: l10n.hrOpsHeroEyebrow,
          headline: headlineText,
          headlineWidget: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: LucianRollingMetric(
              value: headlineText,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 22,
                height: 1.18,
                fontWeight: FontWeight.w800,
                color: heroTitleColor,
                letterSpacing: -0.45,
              ),
            ),
          ),
          subtitle: l10n.hrOpsHeroSubtitle(activePct, state.departments.length, state.accounts.length),
          badge: AppStatusChip(label: '$activePct%', tone: StatusTone.success, dense: true),
          mascotAsset: HoaNangKitAssets.mascotWave,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.hrOpsActiveShort, value: '$active', accentColor: sem.success),
            HnStatItem(label: l10n.hrOpsOnLeave, value: '${state.onLeaveCount}', accentColor: sem.warning),
            HnStatItem(
              label: l10n.hrOpsResignedShort,
              value: '${state.resignedCount}',
              accentColor: theme.colorScheme.onSurface,
            ),
          ],
        ),
      ],
    );
  }
}

/// Khối biểu đồ cơ cấu nhân sự (**Lucian #472** + **Lucian #095**), lưới tác vụ 3 cột & lối tắt HR.
class HrHomeAnalyticsSection extends StatelessWidget {
  const HrHomeAnalyticsSection({super.key, required this.state});

  final HrDirectoryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sem = context.semantic;
    final total = state.employees.length;

    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    final roleBars = _buildRoleBars(state, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: l10n.hrOpsMeterTitle,
          summaryText: l10n.hrOpsMeterSummary(state.activeCount, total),
          segments: [
            LucianMeterSegment(
              label: l10n.hrOpsActiveShort,
              value: state.activeCount.toDouble(),
              valueText: '${state.activeCount}',
              color: sem.success,
            ),
            LucianMeterSegment(
              label: l10n.hrOpsOnLeave,
              value: state.onLeaveCount.toDouble(),
              valueText: '${state.onLeaveCount}',
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: l10n.hrOpsResignedShort,
              value: state.resignedCount.toDouble(),
              valueText: '${state.resignedCount}',
              color: scheme.surfaceContainerHighest,
              isRemainder: true,
            ),
          ],
        ),
        if (roleBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: l10n.hrOpsRoleChartTitle,
            summaryValueText: l10n.hrOpsRoleChartTotal(total),
            summaryDeltaText: l10n.hrOpsRoleChartActive(state.activeCount),
            bars: roleBars,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          title: l10n.hrOpsPrivacyGuardTitle,
          message: l10n.hrOpsPrivacyGuardMsg,
        ),
        AppSectionHeader(title: l10n.hrOpsQuickActionsHeader, topPadding: AppSpacing.md),
        Builder(
          builder: (context) {
            final tiles = <HnQuickTileItem>[
              if (isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.classrooms]))
                HnQuickTileItem(
                  label: l10n.hrOpsTileStaffing,
                  icon: Icons.school_rounded,
                  imageAsset: HoaNangKitAssets.moduleSchool,
                  tintContainer: sBg,
                  tintForeground: sFg,
                  onTap: () => context.go(AppPaths.hrStaffing),
                ),
              if (isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]))
                HnQuickTileItem(
                  label: l10n.hrOpsTileSchoolAttendance,
                  icon: Icons.access_time_filled_rounded,
                  imageAsset: HoaNangKitAssets.moduleAttendance,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  onTap: () => context.go(AppPaths.hrAttendance),
                ),
              if (isTenantModuleEnabled(context, TenantModules.hr))
                HnQuickTileItem(
                  label: l10n.hrOpsTilePayrollComms,
                  icon: Icons.payments_rounded,
                  imageAsset: HoaNangKitAssets.moduleFees,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  onTap: () => context.go(AppPaths.hrPayroll),
                ),
              if (isTenantModuleEnabled(context, TenantModules.timekeeping))
                HnQuickTileItem(
                  label: l10n.hrOpsTileMyAttendance,
                  icon: Icons.fingerprint_rounded,
                  imageAsset: HoaNangKitAssets.moduleGrowth,
                  tintContainer: pBg,
                  tintForeground: pFg,
                  onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.hr))
                HnQuickTileItem(
                  label: l10n.hrOpsTileWorkSchedule,
                  icon: Icons.calendar_month_rounded,
                  imageAsset: HoaNangKitAssets.moduleCalendar,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  onTap: () => context.push(StaffTimekeepingPaths.scheduleFor(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                HnQuickTileItem(
                  label: l10n.hrOpsNotifications,
                  icon: Icons.notifications_rounded,
                  imageAsset: HoaNangKitAssets.moduleNotifications,
                  tintContainer: wBg,
                  tintForeground: wFg,
                  onTap: () => context.push(NotificationsPaths.forRole(UserRole.hr)),
                ),
            ];
            if (tiles.isEmpty) return const SizedBox.shrink();
            return HnQuickTileGrid(items: tiles);
          },
        ),
        if (isAnyTenantModuleEnabled(context, const [TenantModules.reports, TenantModules.notifications])) ...[
          AppSectionHeader(title: l10n.hrOpsShortcutsHeader),
          HnGroupedCard(
            children: [
              if (isTenantModuleEnabled(context, TenantModules.reports))
                HnGroupedRow(
                  title: l10n.hrOpsBoardTasks,
                  subtitle: l10n.hrOpsBoardTasksSubtitle,
                  icon: Icons.assignment_turned_in_outlined,
                  tintContainer: pBg,
                  tintForeground: pFg,
                  showChevron: true,
                  onTap: () => context.push(StaffTasksPaths.forRole(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                HnGroupedRow(
                  title: l10n.hrOpsSystemNotifsTitle,
                  subtitle: l10n.hrOpsSystemNotifsSubtitle,
                  icon: Icons.notifications_active_outlined,
                  tintContainer: iBg,
                  tintForeground: iFg,
                  showChevron: true,
                  onTap: () => context.push(NotificationsPaths.forRole(UserRole.hr)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static List<LucianBarDatum> _buildRoleBars(HrDirectoryState state, AppLocalizations l10n) {
    if (state.employees.isEmpty) return const [];
    int teachers = 0;
    int kitchen = 0;
    int support = 0;
    int office = 0;
    for (final emp in state.employees) {
      final role = emp.payrollRole.isNotEmpty ? emp.payrollRole : emp.position;
      if (role == 'teacher' || role == 'assistant_teacher') {
        teachers++;
      } else if (role == 'chef' || role == 'head_chef' || role == 'kitchen_helper') {
        kitchen++;
      } else if (role == 'guard' || role == 'security' || role == 'nurse' || role == 'cleaner') {
        support++;
      } else {
        office++;
      }
    }
    final total = state.employees.length;
    String pct(int count) => total == 0 ? '0%' : '${((count / total) * 100).round()}%';

    return [
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarTeachersShort,
        fullLabel: l10n.hrOpsBarTeachersFull,
        value: teachers.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(teachers),
        deltaText: pct(teachers),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarKitchenShort,
        fullLabel: l10n.hrOpsBarKitchenFull,
        value: kitchen.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(kitchen),
        deltaText: pct(kitchen),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarSupportShort,
        fullLabel: l10n.hrOpsBarSupportFull,
        value: support.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(support),
        deltaText: pct(support),
      ),
      LucianBarDatum(
        shortLabel: l10n.hrOpsBarOfficeShort,
        fullLabel: l10n.hrOpsBarOfficeFull,
        value: office.toDouble(),
        formattedValue: l10n.hrOpsPeopleCount(office),
        deltaText: pct(office),
      ),
    ];
  }
}
