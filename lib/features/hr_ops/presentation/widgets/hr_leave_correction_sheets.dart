import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_quick_action_bloc.dart';
import 'hr_shared_widgets.dart';
import 'hr_shift_replacement_sheets.dart';

/// Mở bottom sheet xem chi tiết đơn nghỉ phép nhân sự (`HR07` — CHỈ XEM cho HR).
///
/// SECURITY: Quyền duyệt thuộc Hiệu trưởng — tuyệt đối KHÔNG hiển thị nút Phê duyệt / Từ chối.
/// Nếu đơn đã được duyệt (`approved`), HR có lối tắt điều động người thay thế.
Future<void> showHrLeaveDetailSheet(
  BuildContext context, {
  required HrLeaveRequestItem request,
  LeaveOverviewReport? overview,
  String? fallbackDateKey,
  HrQuickActionBloc? quickBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrLeaveDetailSheet(
      request: request,
      overview: overview,
      fallbackDateKey: fallbackDateKey,
      quickBloc: quickBloc,
    ),
  );
}

/// Mở bottom sheet xem chi tiết đơn bổ sung / điều chỉnh chấm công (`HR08` — CHỈ XEM cho HR).
///
/// SECURITY: Quyền duyệt thuộc Hiệu trưởng — tuyệt đối KHÔNG hiển thị nút Phê duyệt / Từ chối.
Future<void> showHrCorrectionDetailSheet(
  BuildContext context, {
  required PendingCorrectionItem item,
  DailyTimekeepingRow? matchedDailyRow,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrCorrectionDetailSheet(item: item, matchedDailyRow: matchedDailyRow),
  );
}

class _HrLeaveDetailSheet extends StatefulWidget {
  const _HrLeaveDetailSheet({required this.request, this.overview, this.fallbackDateKey, this.quickBloc});

  final HrLeaveRequestItem request;
  final LeaveOverviewReport? overview;
  final String? fallbackDateKey;
  final HrQuickActionBloc? quickBloc;

  @override
  State<_HrLeaveDetailSheet> createState() => _HrLeaveDetailSheetState();
}

class _HrLeaveDetailSheetState extends State<_HrLeaveDetailSheet> {
  HrQuickActionBloc? _ownedBloc;
  bool _pendingOpenForm = false;

  HrQuickActionBloc get _bloc => widget.quickBloc ?? (_ownedBloc ??= sl<HrQuickActionBloc>());

  @override
  void dispose() {
    _ownedBloc?.close();
    super.dispose();
  }

  String _effectiveDateKey() {
    if (widget.request.workDates.isNotEmpty) return widget.request.workDates.first;
    if (widget.request.startDate != null) return SchoolTime.dateKey(widget.request.startDate!);
    return widget.overview?.date ?? widget.fallbackDateKey ?? SchoolTime.dateKey(SchoolTime.now());
  }

  Future<void> _openReplacementForm(HrQuickActionState state) async {
    final dateKey = _effectiveDateKey();
    final draft = await showHrCreateReplacementSheet(
      context,
      date: dateKey,
      employees: state.activeEmployees,
      classrooms: state.staffingOverview?.classrooms ?? const [],
      shifts: state.staffingOverview?.shifts ?? const [],
      initialAbsentEmployeeId: widget.request.employeeId,
    );
    if (draft != null && mounted) {
      _bloc.add(
        HrQuickReplacementSubmitted(
          date: dateKey,
          kind: draft.kind,
          absentEmployeeId: draft.absentEmployeeId,
          replacementEmployeeId: draft.replacementEmployeeId,
          classroomId: draft.classroomId,
          shiftId: draft.shiftId,
          note: draft.note,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.leaveStatus(req.status);
    final daysStr = req.totalDays == req.totalDays.roundToDouble() ? '${req.totalDays.round()}' : '${req.totalDays}';
    final empSummary = widget.overview?.employees.where((e) => e.employeeId == req.employeeId).firstOrNull;
    final empUncoveredShifts =
        widget.overview?.uncoveredShifts
            .where((s) => s.employeeName.toLowerCase() == req.employeeName.toLowerCase())
            .toList(growable: false) ??
        const <UncoveredShiftImpact>[];
    final shortageClasses = widget.overview?.shortageClassroomNames ?? const <String>[];

    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(req.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${req.employeeCode}'
              '${req.departmentName.isNotEmpty ? ' · ${req.departmentName}' : ''}'
              ' · ${HrStatusDisplay.leaveTypeLabel(req.leaveType)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.verified_user_outlined,
            title: 'Quyền duyệt thuộc Hiệu trưởng',
            message: 'HR xem chi tiết đơn nghỉ để theo dõi ảnh hưởng đứng lớp và chủ động điều động người thay.',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HrInfoLine(
                  icon: Icons.date_range_outlined,
                  label: 'Khoảng ngày',
                  value: '${Formatters.date(req.startDate)} → ${Formatters.date(req.endDate)} ($daysStr ngày)',
                ),
                HrInfoLine(
                  icon: Icons.notes_rounded,
                  label: 'Lý do nghỉ',
                  value: req.reason.isNotEmpty ? req.reason : 'Không ghi lý do',
                ),
                if (req.approvedByName.isNotEmpty)
                  HrInfoLine(icon: Icons.person_outline, label: 'Người xử lý', value: req.approvedByName),
                if (empSummary != null)
                  HrInfoLine(
                    icon: Icons.calendar_today_outlined,
                    label: 'Tổng nghỉ năm',
                    value: 'Đã duyệt ${empSummary.approvedDays} ngày · Đang chờ ${empSummary.pendingDays} ngày',
                  ),
                if (req.workDates.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Các ngày công nghỉ (${req.workDates.length})',
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      for (final day in req.workDates)
                        AppStatusChip(label: Formatters.dateKeyDisplay(day), tone: StatusTone.neutral, dense: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (req.rejectionReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.danger,
              icon: Icons.cancel_outlined,
              title: 'Lý do từ chối',
              message: req.rejectionReason,
            ),
          ],
          if (empUncoveredShifts.isNotEmpty || shortageClasses.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.warning_amber_rounded,
              title: 'Ảnh hưởng phân công hiện tại',
              message: [
                if (empUncoveredShifts.isNotEmpty)
                  'Ca trực trống liên quan: ${empUncoveredShifts.map((s) => s.shiftName).join(', ')}',
                if (shortageClasses.isNotEmpty) 'Lớp đang thiếu GV: ${shortageClasses.join(', ')}',
              ].join('\n'),
            ),
          ],
          if (req.status == 'approved') ...[
            const SizedBox(height: AppSpacing.md),
            BlocConsumer<HrQuickActionBloc, HrQuickActionState>(
              bloc: _bloc,
              listener: (context, qState) {
                if (qState.actionMessage != null || qState.actionFailure != null) {
                  showHrFeedbackToast(context, message: qState.actionMessage, failure: qState.actionFailure);
                  _bloc.add(const HrQuickActionFeedbackCleared());
                }
                if (_pendingOpenForm && qState.replacementDataStatus == LoadStatus.success) {
                  _pendingOpenForm = false;
                  _openReplacementForm(qState);
                } else if (_pendingOpenForm && qState.replacementDataStatus == LoadStatus.failure) {
                  _pendingOpenForm = false;
                  showHrFeedbackToast(context, failure: qState.failure);
                }
              },
              builder: (context, qState) {
                final busy =
                    qState.replacementDataStatus == LoadStatus.loading ||
                    qState.submitStatus == SubmitStatus.submitting;
                return AppButton(
                  label: 'Điều động thay thế',
                  icon: Icons.swap_horiz_rounded,
                  loading: busy,
                  onPressed: () {
                    _pendingOpenForm = true;
                    _bloc.add(HrQuickReplacementDataRequested(_effectiveDateKey()));
                  },
                );
              },
            ),
          ],
        ],
      ),
    );

    return content;
  }
}

class _HrCorrectionDetailSheet extends StatelessWidget {
  const _HrCorrectionDetailSheet({required this.item, this.matchedDailyRow});

  final PendingCorrectionItem item;
  final DailyTimekeepingRow? matchedDailyRow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final adjLabel = HrStatusDisplay.adjustmentTypeLabel(item.adjustmentType);
    final reqTypeLabel = HrStatusDisplay.adjustmentTypeLabel(item.requestType);
    final currentRecorded = matchedDailyRow != null
        ? 'Vào: ${Formatters.time(matchedDailyRow!.checkInTime)} · Ra: ${Formatters.time(matchedDailyRow!.checkOutTime)}'
        : 'Chưa có bản ghi chấm công khớp trong ngày đang xem';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(item.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${item.username.isNotEmpty ? '@${item.username} · ' : ''}Ngày công ${Formatters.date(item.workDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: const AppStatusChip(label: 'Chờ Hiệu trưởng duyệt', tone: StatusTone.warning, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: adjLabel, tone: StatusTone.info, dense: true),
              if (item.requestType.isNotEmpty && reqTypeLabel != adjLabel)
                AppStatusChip(label: reqTypeLabel, tone: StatusTone.neutral, dense: true),
              AppStatusChip(label: 'Phiên bản v${item.version}', tone: StatusTone.neutral, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HrInfoLine(icon: Icons.history_toggle_off_rounded, label: 'Công hiện tại', value: currentRecorded),
                HrInfoLine(
                  icon: Icons.edit_calendar_outlined,
                  label: 'Giờ đề nghị',
                  value: item.requestedTime.isNotEmpty ? item.requestedTime : Formatters.time(item.requestedAt),
                ),
                if (item.requestedAt != null)
                  HrInfoLine(
                    icon: Icons.schedule_rounded,
                    label: 'Mốc đề nghị',
                    value: Formatters.dateTime(item.requestedAt),
                  ),
                if (item.submittedAt != null)
                  HrInfoLine(icon: Icons.send_outlined, label: 'Gửi lúc', value: Formatters.dateTime(item.submittedAt)),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  icon: Icons.notes_rounded,
                  label: 'Lý do đầy đủ',
                  value: item.reason.isNotEmpty ? item.reason : 'Không ghi lý do',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: 'Chờ Hiệu trưởng duyệt',
            message:
                'HR theo dõi đơn bổ sung chấm công ở chế độ chỉ xem; quyền phê duyệt hoặc từ chối thuộc Hiệu trưởng.',
          ),
        ],
      ),
    );
  }
}
