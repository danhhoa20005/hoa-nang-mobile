import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import 'principal_kpi_widgets.dart';

export 'principal_dashboard_header_widgets.dart';

/// Khối chỉ số KPI tổng quan — tự động ẩn hoàn toàn Tài chính/Lương với Phó Hiệu trưởng.
class ExecutiveKpiOverviewSection extends StatelessWidget {
  const ExecutiveKpiOverviewSection({super.key, required this.summary, required this.isVicePrincipal});

  final ExecutiveSummary summary;
  final bool isVicePrincipal;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final st = summary.students;
    final hr = summary.hr;
    final boarding = summary.boarding;
    final fin = summary.finance;

    final academicItems = [
      PrincipalKpiData(
        label: 'Sĩ số đi học hôm nay',
        value: '${st.attendedToday}/${st.totalEnrolled}',
        subtitle: '${st.todayAttendanceRate}% · ${st.totalClassrooms} lớp',
        icon: Icons.groups_rounded,
        tone: StatusTone.primary,
      ),
      PrincipalKpiData(
        label: 'Chăm sóc & Đón trả',
        value: '${st.classesWithDailyCare}/${st.totalClassrooms} lớp',
        subtitle: 'Đang chờ đón: ${st.atSchoolWaitingPickup} bé',
        icon: Icons.favorite_rounded,
        tone: StatusTone.info,
      ),
      PrincipalKpiData(
        label: 'Bán trú & Mẫu 24h',
        value: '${boarding.cookedMealsToday}/${boarding.plannedMealsToday} suất',
        subtitle: boarding.isSample24hComplete ? 'Đã lưu đủ mẫu 24h' : 'Cần kiểm tra lưu mẫu 24h',
        icon: Icons.restaurant_rounded,
        tone: boarding.mealDiscrepanciesCount > 0 || !boarding.isSample24hComplete
            ? StatusTone.warning
            : StatusTone.success,
      ),
      PrincipalKpiData(
        label: 'Nhân sự hiện diện',
        value: '${hr.checkedInStaffToday}/${hr.activeStaffCount}',
        subtitle: hr.missingTeacherTotal > 0 ? 'Thiếu ${hr.missingTeacherTotal} GV đứng lớp' : 'Đủ giáo viên đứng lớp',
        icon: Icons.badge_rounded,
        tone: hr.missingTeacherTotal > 0 ? StatusTone.danger : StatusTone.success,
      ),
    ];

    final executiveFinanceItems = (!isVicePrincipal && fin != null)
        ? [
            PrincipalKpiData(
              label: 'Thu học phí tháng',
              value: Formatters.money(fin.totalCollected),
              subtitle: 'Đạt ${fin.collectionRate}% / ${Formatters.money(fin.totalBilled)}',
              icon: Icons.account_balance_wallet_rounded,
              tone: StatusTone.success,
            ),
            PrincipalKpiData(
              label: 'Công nợ quá hạn',
              value: Formatters.money(fin.overdueDebt),
              subtitle: 'Dòng tiền ròng: ${Formatters.money(fin.netCashflow)}',
              icon: Icons.trending_up_rounded,
              tone: fin.overdueDebt > 0 ? StatusTone.warning : StatusTone.info,
            ),
            if (hr.payrollTotalNet != null)
              PrincipalKpiData(
                label: 'Quỹ lương thực lĩnh',
                value: Formatters.money(hr.payrollTotalNet),
                subtitle: 'Chờ duyệt: ${hr.payrollPendingCount ?? 0} phiếu',
                icon: Icons.payments_rounded,
                tone: (hr.payrollPendingCount ?? 0) > 0 ? StatusTone.warning : StatusTone.primary,
              ),
          ]
        : const <PrincipalKpiData>[];

    final attendanceSegments = <LucianMeterSegment>[
      LucianMeterSegment(
        label: 'Có mặt',
        value: st.presentToday.toDouble(),
        valueText: '${st.presentToday}',
        color: sem.success,
      ),
      LucianMeterSegment(
        label: 'Đi muộn',
        value: st.lateToday.toDouble(),
        valueText: '${st.lateToday}',
        color: sem.info,
      ),
      LucianMeterSegment(
        label: 'Có phép',
        value: st.excusedAbsentToday.toDouble(),
        valueText: '${st.excusedAbsentToday}',
        color: sem.warning,
      ),
      LucianMeterSegment(
        label: 'Vắng/Chưa ĐD',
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
          title: 'Phân bổ chuyên cần hôm nay',
          summaryText: '${st.attendedToday}/${st.totalEnrolled} bé',
          subtitle:
              'Điểm danh xong ${st.classesCompletedAttendance}/${st.totalClassrooms} lớp · Đã đón ${st.pickedUpToday} bé',
          segments: attendanceSegments,
        ),
        if (executiveFinanceItems.isNotEmpty) ...[
          const AppSectionHeader(title: 'Tài chính & Quỹ lương', topPadding: AppSpacing.md),
          PrincipalKpiGrid(items: executiveFinanceItems),
          const SizedBox(height: AppSpacing.xs),
          LucianSegmentedMeter(
            title: 'Cơ cấu thu học phí tháng ${Formatters.period(fin!.month)}',
            summaryText: 'Đạt ${fin.collectionRate}%',
            segments: [
              LucianMeterSegment(
                label: 'Đã thu',
                value: fin.totalCollected.toDouble(),
                valueText: Formatters.money(fin.totalCollected),
                color: sem.success,
              ),
              LucianMeterSegment(
                label: 'Còn phải thu',
                value: (fin.totalRemaining - fin.overdueDebt).clamp(0, fin.totalRemaining).toDouble(),
                valueText: Formatters.money((fin.totalRemaining - fin.overdueDebt).clamp(0, fin.totalRemaining)),
                color: sem.warning,
              ),
              LucianMeterSegment(
                label: 'Quá hạn',
                value: fin.overdueDebt.toDouble(),
                valueText: Formatters.money(fin.overdueDebt),
                color: sem.danger,
                isRemainder: true,
              ),
            ],
          ),
        ],
        AppSectionHeader(
          title: isVicePrincipal ? 'Chuyên môn, Chăm sóc & Bán trú' : 'Sĩ số, Bán trú & Nhân sự',
          topPadding: AppSpacing.md,
        ),
        PrincipalKpiGrid(items: academicItems),
      ],
    );
  }
}

/// Khối hàng đợi chờ duyệt và cảnh báo điều hành ưu tiên dùng thẻ nhóm [HnGroupedCard].
class PrincipalApprovalsAndAlertsSection extends StatelessWidget {
  const PrincipalApprovalsAndAlertsSection({
    super.key,
    required this.isVicePrincipal,
    this.summary,
    this.workCounts,
    this.alerts,
    this.onOpenApprovals,
    this.onOpenOperations,
  });

  final bool isVicePrincipal;
  final ExecutiveSummary? summary;
  final PrincipalWorkCounts? workCounts;
  final PrincipalAlerts? alerts;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenOperations;

  @override
  Widget build(BuildContext context) {
    final counters = isVicePrincipal
        ? (summary?.academicCareApprovals ?? const <ApprovalCounterItem>[])
        : (summary?.executiveApprovals ?? const <ApprovalCounterItem>[]);

    final queueRows = _buildQueueRows(context, counters);
    final alertRows = _buildAlertRows(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: 'Hàng đợi chờ phê duyệt', topPadding: AppSpacing.md),
        if (queueRows.isEmpty)
          const PrincipalEmptyQueueCard(message: 'Hiện không có hồ sơ tồn đọng cần phê duyệt.')
        else
          HnGroupedCard(children: queueRows),
        const AppSectionHeader(title: 'Cảnh báo ưu tiên hôm nay', topPadding: AppSpacing.md),
        if (alerts == null)
          const PrincipalEmptyQueueCard(message: 'Chưa ghi nhận cảnh báo điều hành.')
        else ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppStatusChip(
                  label: 'Thiếu GV: ${alerts!.missingTeacherTotal}',
                  tone: alerts!.missingTeacherTotal > 0 ? StatusTone.danger : StatusTone.success,
                  dense: true,
                ),
                AppStatusChip(
                  label: 'Sự cố an ninh: ${alerts!.openSecurityIncidents}',
                  tone: alerts!.openSecurityIncidents > 0 ? StatusTone.danger : StatusTone.success,
                  dense: true,
                ),
                AppStatusChip(
                  label: 'Lệch suất ăn: ${alerts!.mealDiscrepanciesCount}',
                  tone: alerts!.mealDiscrepanciesCount > 0 ? StatusTone.warning : StatusTone.success,
                  dense: true,
                ),
                AppStatusChip(label: 'Chưa đón: ${alerts!.totalAtSchool} bé', tone: StatusTone.info, dense: true),
              ],
            ),
          ),
          if (alertRows.isNotEmpty) ...[const SizedBox(height: AppSpacing.xs), HnGroupedCard(children: alertRows)],
        ],
      ],
    );
  }

  List<Widget> _buildQueueRows(BuildContext context, List<ApprovalCounterItem> counters) {
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    if (counters.isNotEmpty) {
      return [
        for (final item in counters)
          HnGroupedRow(
            title: item.label,
            subtitle: item.amount != null && !isVicePrincipal ? Formatters.money(item.amount) : null,
            icon: Icons.approval_rounded,
            tintContainer: item.count > 0 ? wBg : iBg,
            tintForeground: item.count > 0 ? wFg : iFg,
            trailing: AppStatusChip(
              label: '${item.count} hồ sơ',
              tone: item.count > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
            showChevron: onOpenApprovals != null,
            onTap: onOpenApprovals,
          ),
      ];
    }
    if (workCounts == null) return const [];
    final items = <(String, int, IconData)>[
      if (!isVicePrincipal) ...[
        ('Bảng lương chờ duyệt', workCounts!.payroll, Icons.payments_outlined),
        ('Chi vận hành chờ duyệt', workCounts!.operatingExpenses, Icons.receipt_long_outlined),
        ('Hoàn học phí chờ duyệt', workCounts!.refunds, Icons.currency_exchange_rounded),
      ],
      ('Đơn nghỉ phép nhân sự', workCounts!.leave, Icons.event_busy_outlined),
      ('Đổi hồ sơ học sinh', workCounts!.profileChanges, Icons.manage_accounts_outlined),
      ('Góp ý phụ huynh', workCounts!.parentFeedback, Icons.forum_outlined),
    ];
    return [
      for (final (label, count, icon) in items)
        HnGroupedRow(
          title: label,
          icon: icon,
          tintContainer: count > 0 ? wBg : iBg,
          tintForeground: count > 0 ? wFg : iFg,
          trailing: AppStatusChip(
            label: '$count',
            tone: count > 0 ? StatusTone.warning : StatusTone.neutral,
            dense: true,
          ),
          showChevron: onOpenApprovals != null,
          onTap: onOpenApprovals,
        ),
    ];
  }

  List<Widget> _buildAlertRows(BuildContext context) {
    if (alerts == null || alerts!.overdueItems.isEmpty) return const [];
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    return [
      for (final item in alerts!.overdueItems.take(6))
        if (!isVicePrincipal || (item.type != 'payroll' && item.type != 'refund' && item.type != 'expense'))
          HnGroupedRow(
            title: '${item.typeLabel}: ${item.title}',
            icon: Icons.schedule_rounded,
            tintContainer: dBg,
            tintForeground: dFg,
            trailing: AppStatusChip(label: 'Trễ ${item.daysOverdue}n', tone: StatusTone.danger, dense: true),
            showChevron: onOpenOperations != null,
            onTap: onOpenOperations,
          ),
    ];
  }
}
