import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_audit_detail_sheet.dart';
import 'hr_leave_correction_sheets.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 2 của Tab 3 — Tổng hợp nghỉ phép & thiếu hụt phân công (CHỈ XEM với HR).
///
/// SECURITY: HR tuyệt đối không có nút duyệt/từ chối đơn nghỉ phép; chỉ Hiệu trưởng phê duyệt.
class HrLeaveOverviewTab extends StatefulWidget {
  const HrLeaveOverviewTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  State<HrLeaveOverviewTab> createState() => _HrLeaveOverviewTabState();
}

class _HrLeaveOverviewTabState extends State<HrLeaveOverviewTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final state = widget.state;
    final overview = state.leaveOverview;
    final allRequests = state.leaveRequests;
    final q = _query.trim().toLowerCase();
    final hasQuery = q.isNotEmpty;

    final requests = hasQuery
        ? allRequests
              .where(
                (req) =>
                    req.employeeName.toLowerCase().contains(q) ||
                    req.employeeCode.toLowerCase().contains(q) ||
                    req.reason.toLowerCase().contains(q) ||
                    HrStatusDisplay.leaveTypeLabel(req.leaveType).toLowerCase().contains(q),
              )
              .toList(growable: false)
        : allRequests;

    final overviewEmployees = (overview?.employees ?? const [])
        .where((e) => e.approvedDays > 0 || e.pendingDays > 0)
        .where(
          (emp) => !hasQuery || emp.fullName.toLowerCase().contains(q) || emp.employeeCode.toLowerCase().contains(q),
        )
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: l10n.hrOpsLeavePrincipalTitle,
          message: l10n.hrOpsLeavePrincipalMsg,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: l10n.hrOpsLeaveApprovalHistoryBtn,
          icon: Icons.fact_check_outlined,
          variant: AppButtonVariant.outlined,
          onPressed: () => showHrApprovalHistorySheet(context, initialCategory: 'leave'),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (overview != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.hrOpsTeacherShortageLabel,
                value: '${overview.missingTeacherTotal}',
                accentColor: overview.missingTeacherTotal > 0 ? sem.danger : sem.success,
              ),
              HnStatItem(
                label: l10n.hrOpsUncoveredShiftsLabel,
                value: '${overview.uncoveredShifts.length}',
                accentColor: overview.uncoveredShifts.isNotEmpty ? sem.warning : sem.success,
              ),
              HnStatItem(label: l10n.hrOpsLeaveStatRequests, value: '${allRequests.length}', accentColor: sem.info),
            ],
          ),
          if (overview.shortageClassroomNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: l10n.hrOpsLeaveShortageClassesTitle(Formatters.dateKeyDisplay(overview.date)),
              message: overview.shortageClassroomNames.join(', '),
            ),
          ],
          if (overview.uncoveredShifts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: l10n.hrOpsLeaveUncoveredShiftsTitle,
              message: overview.uncoveredShifts.map((s) => '${s.shiftName} (${s.employeeName})').join(', '),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsLeaveSearchHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (hasQuery && requests.isEmpty && overviewEmployees.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppFilterEmptyState(
            title: l10n.hrOpsLeaveFilterEmptyTitle,
            message: l10n.hrOpsLeaveFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearSearch,
          ),
        ] else ...[
          AppSectionHeader(title: l10n.hrOpsLeaveListHeader, topPadding: AppSpacing.md),
          if (requests.isEmpty)
            AppEmptyState(
              title: l10n.hrOpsLeaveEmptyTitle,
              message: l10n.hrOpsLeaveEmptyMsg,
              icon: Icons.event_note_outlined,
            )
          else
            for (final req in requests) ...[
              _LeaveReadOnlyCard(
                employeeName: req.employeeName,
                employeeCode: req.employeeCode,
                leaveType: req.leaveType,
                startDate: req.startDate,
                endDate: req.endDate,
                totalDays: req.totalDays,
                reason: req.reason,
                status: req.status,
                approvedByName: req.approvedByName,
                rejectionReason: req.rejectionReason,
                onTap: () => showHrLeaveDetailSheet(
                  context,
                  request: req,
                  overview: overview,
                  fallbackDateKey: SchoolTime.dateKey(state.date),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          if (overview != null && overviewEmployees.isNotEmpty) ...[
            AppSectionHeader(title: l10n.hrOpsLeaveYearlyHeader(overview.year), topPadding: AppSpacing.md),
            for (final emp in overviewEmployees) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AppCardHeader(
                  title: Text(emp.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    '${emp.employeeCode} · ${HrHierarchyGuard.roleLabel(emp.payrollRole)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: l10n.hrOpsLeaveDaysSummaryChip(emp.approvedDays, emp.pendingDays),
                    tone: emp.pendingDays > 0 ? StatusTone.warning : StatusTone.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ],
      ],
    );
  }
}

class _LeaveReadOnlyCard extends StatelessWidget {
  const _LeaveReadOnlyCard({
    required this.employeeName,
    required this.employeeCode,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    required this.approvedByName,
    required this.rejectionReason,
    required this.onTap,
  });

  final String employeeName;
  final String employeeCode;
  final String leaveType;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalDays;
  final String reason;
  final String status;
  final String approvedByName;
  final String rejectionReason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.leaveStatus(status);
    final daysStr = totalDays == totalDays.roundToDouble() ? '${totalDays.round()}' : '$totalDays';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              l10n.hrOpsLeaveCardSubtitle(employeeCode, HrStatusDisplay.leaveTypeLabel(leaveType), daysStr),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${Formatters.date(startDate)} → ${Formatters.date(endDate)}',
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.hrOpsReasonPrefix(reason), style: theme.textTheme.bodySmall),
          ],
          if (approvedByName.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.hrOpsLeaveApproverLine(approvedByName),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (rejectionReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.hrOpsLeaveRejectionLine(rejectionReason),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
