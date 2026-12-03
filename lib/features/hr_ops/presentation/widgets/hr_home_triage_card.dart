import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../bloc/hr_directory_state.dart';
import '../bloc/hr_today_ops_state.dart';
import 'hr_payroll_detail_sheet.dart';
import 'hr_shift_replacement_sheets.dart';
import 'hr_shortage_sheet.dart';
import 'hr_timetable_sheet.dart';

/// Thẻ trung tâm điều hành "Cần xử lý hôm nay" (`HR01`) đặt ngay trên bộ chuyển danh bạ của màn Trang chủ HR.
///
/// NOTE: Tách bạch rõ **Đã chấm công / Nghỉ phép / Chưa có dữ liệu công** — tuyệt đối
/// không đánh đồng thiếu dữ liệu chấm công thành "Vắng mặt".
class HrTodayTriageCard extends StatelessWidget {
  const HrTodayTriageCard({super.key, required this.state, this.todayOpsState, this.onCreateReplacement});

  final HrDirectoryState state;
  final HrTodayOpsState? todayOpsState;
  final ValueChanged<ReplacementCreateDraft>? onCreateReplacement;

  @override
  Widget build(BuildContext context) {
    final canAttendance = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.timekeeping]);
    final canStaffing = isAnyTenantModuleEnabled(context, const [TenantModules.hr, TenantModules.classrooms]);
    final canHr = isTenantModuleEnabled(context, TenantModules.hr);
    if (!canAttendance && !canStaffing && !canHr) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final snap = todayOpsState?.snapshot;
    final activeStaff = state.employees.where((e) => !e.isResigned).toList(growable: false);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text('Cần xử lý hôm nay', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            trailing: _buildHeaderChip(snap),
          ),
          if (todayOpsState?.status == LoadStatus.loading && snap == null) ...[
            const SizedBox(height: AppSpacing.xs),
            const LinearProgressIndicator(minHeight: 3),
          ],
          if (snap != null) ...[
            const SizedBox(height: AppSpacing.xs),
            _PresenceSummaryRow(
              snapshot: snap,
              activeEmployeeCount: state.activeCount,
              dirOnLeaveCount: state.onLeaveCount,
            ),
            if (snap.hasPartialFailures) ...[
              const SizedBox(height: AppSpacing.xs),
              AppNoticeBanner(
                tone: StatusTone.warning,
                icon: Icons.cloud_off_rounded,
                title: 'Một phần dữ liệu hôm nay chưa tải được',
                message:
                    'Chưa tải: ${snap.partialFailureLabels.join(', ')}. '
                    'Nhân sự chưa có bản ghi chấm công không được tính là vắng mặt.',
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.xs),
          if (canStaffing)
            HnGroupedRow(
              title: 'Phân công lớp',
              subtitle: _shortageSubtitle(snap),
              icon: Icons.school_rounded,
              tintContainer: (snap?.totalShortageAlerts ?? 0) > 0 ? dBg : sBg,
              tintForeground: (snap?.totalShortageAlerts ?? 0) > 0 ? dFg : sFg,
              trailing: snap != null && snap.staffingLoaded
                  ? AppStatusChip(
                      dense: true,
                      label: snap.totalShortageAlerts > 0 ? 'Thiếu ${snap.totalShortageAlerts}' : 'Đủ người',
                      tone: snap.totalShortageAlerts > 0 ? StatusTone.danger : StatusTone.success,
                    )
                  : null,
              showChevron: true,
              onTap: () {
                if (snap != null && snap.staffingLoaded) {
                  showHrShortageSheet(
                    context,
                    dateKey: snap.dateKey,
                    overview: snap.staffingOverview,
                    leaveOverview: snap.leaveOverview,
                    employees: activeStaff,
                    onCreateReplacement: onCreateReplacement,
                  );
                } else {
                  context.go(AppPaths.hrStaffing);
                }
              },
            ),
          if (canAttendance && canStaffing) const Divider(height: AppSpacing.sm),
          if (canAttendance)
            HnGroupedRow(
              title: 'Chấm công & đơn nghỉ',
              subtitle: _pendingSubtitle(snap),
              icon: Icons.access_time_filled_rounded,
              tintContainer: iBg,
              tintForeground: iFg,
              trailing: snap != null && (snap.leaveLoaded || snap.correctionsLoaded)
                  ? AppStatusChip(
                      dense: true,
                      label: snap.totalPendingPrincipalCount > 0
                          ? '${snap.totalPendingPrincipalCount} chờ HT'
                          : 'Chờ HT duyệt',
                      tone: snap.totalPendingPrincipalCount > 0 ? StatusTone.warning : StatusTone.info,
                    )
                  : null,
              showChevron: true,
              onTap: () => context.go(AppPaths.hrAttendance),
            ),
          if (canHr && snap != null) ...[
            const Divider(height: AppSpacing.sm),
            HnGroupedRow(
              title: 'Ngoại lệ bảng lương ${snap.payrollMonth.displayLabel}',
              subtitle: _payrollSubtitle(snap),
              icon: Icons.payments_outlined,
              tintContainer: snap.payrollExceptionCount > 0 ? wBg : sBg,
              tintForeground: snap.payrollExceptionCount > 0 ? wFg : sFg,
              trailing: snap.payrollLoaded
                  ? AppStatusChip(
                      dense: true,
                      label: snap.payrollExceptionCount > 0 ? '${snap.payrollExceptionCount} ngoại lệ' : 'Ổn định',
                      tone: snap.payrollExceptionCount > 0 ? StatusTone.warning : StatusTone.success,
                    )
                  : null,
              showChevron: true,
              onTap: () {
                final flagged = snap.payrollExceptionEntries;
                if (flagged.isNotEmpty) {
                  showHrPayrollExceptionDetailSheet(
                    context,
                    entry: flagged.first,
                    revealed: false,
                    flaggedEntries: flagged,
                  );
                } else {
                  context.go(AppPaths.hrPayroll);
                }
              },
            ),
            const Divider(height: AppSpacing.sm),
            HnGroupedRow(
              title: 'Lịch làm việc 7 ngày',
              subtitle: _scheduleSubtitle(snap),
              icon: Icons.calendar_month_rounded,
              tintContainer: iBg,
              tintForeground: iFg,
              showChevron: true,
              onTap: () => showHrTimetableSheet(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderChip(HrTodayOpsSnapshot? snap) {
    if (snap != null && snap.totalShortageAlerts > 0) {
      return AppStatusChip(dense: true, label: '${snap.totalShortageAlerts} thiếu nhân sự', tone: StatusTone.danger);
    }
    if (state.onLeaveCount > 0) {
      return AppStatusChip(dense: true, label: '${state.onLeaveCount} tạm nghỉ', tone: StatusTone.warning);
    }
    return const AppStatusChip(dense: true, label: 'Tác vụ nhanh', tone: StatusTone.info);
  }

  String _shortageSubtitle(HrTodayOpsSnapshot? snap) {
    if (snap == null || !snap.staffingLoaded) {
      return 'Rà soát thiếu giáo viên đứng lớp và điều phối lịch trực tuần';
    }
    if (snap.totalShortageAlerts > 0) {
      return 'Thiếu ${snap.missingTeacherTotal} GV đứng lớp · ${snap.uncoveredShiftsCount} ca trống · Bấm điều động thay thế';
    }
    return 'Đủ định biên ${snap.staffingOverview?.totalClassrooms ?? 0} lớp và ca trực hôm nay';
  }

  String _pendingSubtitle(HrTodayOpsSnapshot? snap) {
    if (snap == null || (!snap.leaveLoaded && !snap.correctionsLoaded)) {
      return 'Theo dõi chấm công ngày, đơn bù công và tổng hợp nghỉ phép';
    }
    return 'Chờ Hiệu trưởng duyệt: ${snap.pendingLeaveCount} đơn nghỉ · ${snap.pendingCorrectionsCount} bù công (chỉ xem)';
  }

  String _payrollSubtitle(HrTodayOpsSnapshot snap) {
    if (!snap.payrollLoaded) return 'Chưa tải được dữ liệu bảng lương tháng này';
    if (snap.payrollExceptionCount > 0) {
      return '${snap.payrollExceptionCount} phiếu cần rà soát (lương cơ bản thấp / khấu trừ / BHXH)';
    }
    final count = snap.payrollReport?.totalEmployees ?? 0;
    return count > 0 ? 'Đã tổng hợp $count phiếu lương · Không có ngoại lệ' : 'Chưa tạo bảng lương nháp kỳ này';
  }

  String _scheduleSubtitle(HrTodayOpsSnapshot snap) {
    if (!snap.staffingLoaded || snap.staffingOverview == null) {
      return 'Xem lịch phân công giáo viên và ca trực 7 ngày tới';
    }
    final ov = snap.staffingOverview!;
    return 'Hôm nay: ${ov.totalClassrooms} lớp học · ${ov.duties.length} ca trực hỗ trợ · Bấm xem 7 ngày';
  }
}

class _PresenceSummaryRow extends StatelessWidget {
  const _PresenceSummaryRow({required this.snapshot, required this.activeEmployeeCount, required this.dirOnLeaveCount});

  final HrTodayOpsSnapshot snapshot;
  final int activeEmployeeCount;
  final int dirOnLeaveCount;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final onLeave = snapshot.leaveLoaded ? snapshot.approvedLeaveTodayCount : dirOnLeaveCount;
    final baseTotal = activeEmployeeCount > 0 ? activeEmployeeCount : snapshot.totalAttendanceRows;
    final noDataCount = snapshot.attendanceLoaded
        ? (baseTotal - snapshot.checkedInCount - onLeave).clamp(0, baseTotal)
        : 0;

    return Row(
      children: [
        Expanded(
          child: _PresencePill(
            label: 'Đã chấm công',
            value: snapshot.attendanceLoaded ? '${snapshot.checkedInCount}' : '—',
            accent: sem.success,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _PresencePill(label: 'Nghỉ phép', value: '$onLeave', accent: sem.warning),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _PresencePill(
            label: 'Chưa có dữ liệu công',
            value: snapshot.attendanceLoaded ? '$noDataCount' : 'Chưa tải',
            accent: sem.info,
          ),
        ),
      ],
    );
  }
}

class _PresencePill extends StatelessWidget {
  const _PresencePill({required this.label, required this.value, required this.accent});

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: AppRadius.input,
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: accent),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
