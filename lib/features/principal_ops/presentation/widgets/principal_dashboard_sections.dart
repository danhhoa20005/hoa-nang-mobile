import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_kpi_widgets.dart';

export 'principal_approvals_alerts_section.dart';
export 'principal_dashboard_header_widgets.dart';

/// Khối chỉ số KPI tổng quan — tự động ẩn hoàn toàn Tài chính/Lương với Phó Hiệu trưởng
/// và hỗ trợ mở thẳng sheet chi tiết (`PR08`–`PR11`).
class ExecutiveKpiOverviewSection extends StatelessWidget {
  const ExecutiveKpiOverviewSection({
    super.key,
    required this.summary,
    required this.isVicePrincipal,
    this.onOpenAttendance,
    this.onOpenHr,
    this.onOpenFinance,
    this.onOpenKitchen,
  });

  final ExecutiveSummary summary;
  final bool isVicePrincipal;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenHr;
  final VoidCallback? onOpenFinance;
  final VoidCallback? onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final st = summary.students;
    final hr = summary.hr;
    final boarding = summary.boarding;
    final fin = summary.finance;

    final academicItems = [
      PrincipalKpiData(
        label: l10n.prinKpiTodayAttendance,
        value: '${st.attendedToday}/${st.totalEnrolled}',
        subtitle: l10n.prinRateAndClasses(st.todayAttendanceRate, st.totalClassrooms),
        icon: Icons.groups_rounded,
        tone: StatusTone.primary,
        onTap: onOpenAttendance,
      ),
      PrincipalKpiData(
        label: l10n.prinKpiCareAndPickup,
        value: l10n.prinRatioClasses(st.classesWithDailyCare, st.totalClassrooms),
        subtitle: l10n.prinWaitingPickupChildren(st.atSchoolWaitingPickup),
        icon: Icons.favorite_rounded,
        tone: StatusTone.info,
        onTap: onOpenAttendance,
      ),
      PrincipalKpiData(
        label: l10n.prinKpiBoardingSample,
        value: l10n.prinRatioServings(boarding.cookedMealsToday, boarding.plannedMealsToday),
        subtitle: boarding.isSample24hComplete ? l10n.prinSample24hDone : l10n.prinSample24hCheck,
        icon: Icons.restaurant_rounded,
        tone: boarding.mealDiscrepanciesCount > 0 || !boarding.isSample24hComplete
            ? StatusTone.warning
            : StatusTone.success,
        onTap: onOpenKitchen,
      ),
      PrincipalKpiData(
        label: l10n.prinKpiStaffPresent,
        value: '${hr.checkedInStaffToday}/${hr.activeStaffCount}',
        subtitle: hr.missingTeacherTotal > 0
            ? l10n.prinMissingTeachersShort(hr.missingTeacherTotal)
            : l10n.prinFullTeacherCoverage,
        icon: Icons.badge_rounded,
        tone: hr.missingTeacherTotal > 0 ? StatusTone.danger : StatusTone.success,
        onTap: onOpenHr,
      ),
    ];

    final executiveFinanceItems = (!isVicePrincipal && fin != null)
        ? [
            PrincipalKpiData(
              label: l10n.prinKpiMonthlyTuition,
              value: Formatters.money(fin.totalCollected),
              subtitle: l10n.prinCollectedRateOfBilled(fin.collectionRate, Formatters.money(fin.totalBilled)),
              icon: Icons.account_balance_wallet_rounded,
              tone: StatusTone.success,
              onTap: onOpenFinance,
            ),
            PrincipalKpiData(
              label: l10n.prinKpiOverdueDebt,
              value: Formatters.money(fin.overdueDebt),
              subtitle: l10n.prinNetCashflowSubtitle(Formatters.money(fin.netCashflow)),
              icon: Icons.trending_up_rounded,
              tone: fin.overdueDebt > 0 ? StatusTone.warning : StatusTone.info,
              onTap: onOpenFinance,
            ),
            if (hr.payrollTotalNet != null)
              PrincipalKpiData(
                label: l10n.prinKpiNetPayrollPool,
                value: Formatters.money(hr.payrollTotalNet),
                subtitle: l10n.prinPendingSlipsSubtitle(hr.payrollPendingCount ?? 0),
                icon: Icons.payments_rounded,
                tone: (hr.payrollPendingCount ?? 0) > 0 ? StatusTone.warning : StatusTone.primary,
                onTap: onOpenFinance,
              ),
          ]
        : const <PrincipalKpiData>[];

    final attendanceSegments = <LucianMeterSegment>[
      LucianMeterSegment(
        label: l10n.statusPresent,
        value: st.presentToday.toDouble(),
        valueText: '${st.presentToday}',
        color: sem.success,
      ),
      LucianMeterSegment(
        label: l10n.statusLate,
        value: st.lateToday.toDouble(),
        valueText: '${st.lateToday}',
        color: sem.info,
      ),
      LucianMeterSegment(
        label: l10n.prinExcusedShort,
        value: st.excusedAbsentToday.toDouble(),
        valueText: '${st.excusedAbsentToday}',
        color: sem.warning,
      ),
      LucianMeterSegment(
        label: l10n.prinAbsentUnmarkedShort,
        value: (st.unexcusedAbsentToday + st.notCheckedInToday).toDouble(),
        valueText: '${st.unexcusedAbsentToday + st.notCheckedInToday}',
        color: sem.danger,
        isRemainder: true,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        LucianSegmentedMeter(
          title: l10n.prinTodayAttendanceBreakdown,
          summaryText: l10n.prinRatioChildren(st.attendedToday, st.totalEnrolled),
          subtitle: l10n.prinAttendanceMeterSubtitle(
            st.classesCompletedAttendance,
            st.totalClassrooms,
            st.pickedUpToday,
          ),
          segments: attendanceSegments,
        ),
        if (executiveFinanceItems.isNotEmpty) ...[
          AppSectionHeader(title: l10n.prinSectionFinancePayroll, topPadding: AppSpacing.md),
          PrincipalKpiGrid(items: executiveFinanceItems),
          const SizedBox(height: AppSpacing.xs),
          LucianSegmentedMeter(
            title: l10n.prinTuitionCollectionBreakdown(Formatters.period(fin!.month)),
            summaryText: l10n.prinAchievedPercent(fin.collectionRate),
            segments: [
              LucianMeterSegment(
                label: l10n.prinCollectedLabel,
                value: fin.totalCollected.toDouble(),
                valueText: Formatters.money(fin.totalCollected),
                color: sem.success,
              ),
              LucianMeterSegment(
                label: l10n.prinRemainingReceivable,
                value: (fin.totalRemaining - fin.overdueDebt).clamp(0, fin.totalRemaining).toDouble(),
                valueText: Formatters.money((fin.totalRemaining - fin.overdueDebt).clamp(0, fin.totalRemaining)),
                color: sem.warning,
              ),
              LucianMeterSegment(
                label: l10n.prinFilterOverdue,
                value: fin.overdueDebt.toDouble(),
                valueText: Formatters.money(fin.overdueDebt),
                color: sem.danger,
                isRemainder: true,
              ),
            ],
          ),
        ],
        AppSectionHeader(
          title: isVicePrincipal ? l10n.prinSectionAcademicBoarding : l10n.prinSectionAttendanceBoardingHr,
          topPadding: AppSpacing.md,
        ),
        PrincipalKpiGrid(items: academicItems),
      ],
    );
  }
}
