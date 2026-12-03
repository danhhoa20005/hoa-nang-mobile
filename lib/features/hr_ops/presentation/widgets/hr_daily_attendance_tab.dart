import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_attendance_detail_sheet.dart';
import 'hr_audit_detail_sheet.dart';
import 'hr_leave_correction_sheets.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 3 (`HR04`/`HR05`/`HR08`) — Chấm công toàn trường kèm bộ lọc trạng thái,
/// bản công chi tiết chỉ xem, hàng đợi đơn điều chỉnh (CHỈ XEM) & quét trực tiếp.
class HrDailyAttendanceTab extends StatefulWidget {
  const HrDailyAttendanceTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  State<HrDailyAttendanceTab> createState() => _HrDailyAttendanceTabState();
}

class _HrDailyAttendanceTabState extends State<HrDailyAttendanceTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _statusFilter = 'all';
    });
  }

  bool _matchesStatus(DailyTimekeepingRow r) => switch (_statusFilter) {
    'complete' => r.isComplete,
    'missing' => r.missing,
    'late' => r.isLate,
    'no_punch' => r.hasNoPunch,
    _ => true,
  };

  DailyTimekeepingRow? _matchRowForCorrection(PendingCorrectionItem c, List<DailyTimekeepingRow> allRows) {
    final lowerName = c.employeeName.trim().toLowerCase();
    for (final row in allRows) {
      if (row.employeeName.trim().toLowerCase() == lowerName) return row;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final report = state.dailyReport;
    final dateKey = (report?.date ?? '').isNotEmpty ? report!.date : SchoolTime.dateKey(state.date);
    final allRows = report?.rows ?? const <DailyTimekeepingRow>[];
    final q = _query.trim().toLowerCase();
    final hasQuery = q.isNotEmpty;
    final hasActiveFilter = hasQuery || _statusFilter != 'all';

    final rows = allRows
        .where(_matchesStatus)
        .where(
          (r) =>
              !hasQuery ||
              r.employeeName.toLowerCase().contains(q) ||
              r.employeeCode.toLowerCase().contains(q) ||
              (r.shiftName?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);

    final corrections = hasQuery
        ? state.pendingCorrections
              .where(
                (c) =>
                    c.employeeName.toLowerCase().contains(q) ||
                    c.reason.toLowerCase().contains(q) ||
                    HrStatusDisplay.adjustmentTypeLabel(c.adjustmentType).toLowerCase().contains(q),
              )
              .toList(growable: false)
        : state.pendingCorrections;

    final liveEvents = hasQuery
        ? state.liveEvents
              .where(
                (ev) =>
                    ev.title.toLowerCase().contains(q) ||
                    ev.fullName.toLowerCase().contains(q) ||
                    ev.message.toLowerCase().contains(q) ||
                    ev.deviceName.toLowerCase().contains(q),
              )
              .toList(growable: false)
        : state.liveEvents;

    final theme = Theme.of(context);
    final sem = context.semantic;
    final missingCount = report?.missingCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Bản ghi', value: '${allRows.length}', accentColor: theme.colorScheme.primary),
            HnStatItem(label: 'Chấm vào', value: '${report?.checkedInCount ?? 0}', accentColor: sem.success),
            HnStatItem(
              label: 'Thiếu lượt',
              value: '$missingCount',
              accentColor: missingCount > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          controller: _searchCtrl,
          hint: 'Tìm theo tên, mã NV, ca trực hoặc lý do...',
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final opt in const [
                ('all', 'Tất cả'),
                ('complete', 'Đủ lượt'),
                ('missing', 'Thiếu lượt'),
                ('late', 'Đi muộn'),
                ('no_punch', 'Chưa chấm'),
              ]) ...[
                AppFilterChip(
                  label: opt.$2,
                  selected: _statusFilter == opt.$1,
                  onSelected: (_) => setState(() => _statusFilter = opt.$1),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        if (hasQuery && rows.isEmpty && corrections.isEmpty && liveEvents.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppFilterEmptyState(
            title: 'Không tìm thấy nhân sự phù hợp',
            message: 'Thử nhập tên, mã nhân viên khác hoặc xóa bộ lọc đang chọn.',
            clearLabel: 'Xóa bộ lọc',
            onClearFilter: _clearFilters,
          ),
        ] else ...[
          const AppSectionHeader(title: 'Bảng chấm công ngày', topPadding: AppSpacing.md),
          if (rows.isEmpty && hasActiveFilter)
            AppFilterEmptyState(
              title: 'Không có bản công khớp trạng thái lọc',
              message: 'Thử chọn trạng thái khác hoặc xóa bộ lọc đang áp dụng.',
              clearLabel: 'Xóa bộ lọc',
              onClearFilter: _clearFilters,
            )
          else if (rows.isEmpty)
            const AppEmptyState(
              title: 'Chưa có dữ liệu chấm công ngày này',
              message: 'Chọn ngày khác hoặc kiểm tra đồng bộ máy chấm công.',
              icon: Icons.access_time_rounded,
            )
          else
            for (final row in rows) ...[
              _DailyRowCard(
                row: row,
                onTap: () => showHrTimekeepingDetailSheet(context, row: row, dateKey: dateKey),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          AppSectionHeader(title: 'Đơn bổ sung công chờ duyệt (${corrections.length})', topPadding: AppSpacing.md),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            title: 'Chế độ theo dõi chấm công HR',
            message: 'Hiệu trưởng / Quản trị trường trực tiếp phê duyệt đơn bổ sung công của nhân sự.',
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: 'Lịch sử duyệt chấm công & nghỉ phép',
            icon: Icons.fact_check_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: () => showHrApprovalHistorySheet(context, initialCategory: 'timekeeping'),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (corrections.isEmpty)
            const AppCard(child: Text('Không có đơn bổ sung chấm công nào đang chờ duyệt.'))
          else
            for (final c in corrections) ...[
              AppCard(
                onTap: () =>
                    showHrCorrectionDetailSheet(context, item: c, matchedDailyRow: _matchRowForCorrection(c, allRows)),
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCardHeader(
                      title: Text(
                        c.employeeName,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        'Ngày ${Formatters.date(c.workDate)} · ${HrStatusDisplay.adjustmentTypeLabel(c.adjustmentType)} (${c.requestedTime})',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      trailing: const AppStatusChip(label: 'Chờ HT duyệt', tone: StatusTone.warning, dense: true),
                    ),
                    if (c.reason.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text('Lý do: ${c.reason}', style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          const AppSectionHeader(title: 'Luồng quét trực tiếp gần đây', topPadding: AppSpacing.md),
          if (liveEvents.isEmpty)
            const AppCard(child: Text('Chưa ghi nhận lượt quét trực tiếp mới từ máy chấm công.'))
          else
            for (final ev in liveEvents) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AppCardHeader(
                  title: Text(ev.title.isNotEmpty ? ev.title : ev.fullName, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${ev.message}\n${ev.deviceName.isNotEmpty ? '${ev.deviceName} · ' : ''}${Formatters.dateTime(ev.occurredAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  trailing: AppStatusChip(
                    label: ev.subjectType == 'STUDENT' ? 'Học sinh' : 'Nhân sự',
                    tone: ev.tone == 'warning' ? StatusTone.warning : StatusTone.info,
                    dense: true,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _DailyRowCard extends StatelessWidget {
  const _DailyRowCard({required this.row, required this.onTap});

  final DailyTimekeepingRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (chipLabel, chipTone) = row.hasNoPunch
        ? ('Chưa chấm', StatusTone.neutral)
        : row.missing
        ? ('Thiếu lượt', StatusTone.warning)
        : (row.finalized ? 'Đã chốt' : 'Đủ lượt', StatusTone.success);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(row.employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${row.employeeCode}${row.shiftName != null ? ' · ${row.shiftName} (${row.shiftStart}–${row.shiftEnd})' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: chipLabel, tone: chipTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Vào: ${Formatters.time(row.checkInTime)} · Ra: ${Formatters.time(row.checkOutTime)}'
            '${(row.lateMinutes ?? 0) > 0 ? ' · Đi muộn ${row.lateMinutes}p' : ''}'
            '${(row.earlyLeaveMinutes ?? 0) > 0 ? ' · Về sớm ${row.earlyLeaveMinutes}p' : ''}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
