import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import 'hr_payroll_detail_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 4 — Tạo bảng lương nháp (**Lucian #462** trượt xác nhận) & theo dõi tiến độ duyệt/chi trả.
///
/// SECURITY: HR chỉ được lập bảng lương nháp (`POST /hr/payroll/generate`) và theo dõi;
/// KHÔNG hiển thị nút đối soát (Kế toán), phê duyệt (Hiệu trưởng) hay chi trả (Kế toán).
class HrPayrollTab extends StatelessWidget {
  const HrPayrollTab({super.key, required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final sem = context.semantic;
    final report = state.payrollReport;
    final payrolls = report?.payrolls ?? const <HrPayrollEntry>[];
    final revealed = state.salaryRevealed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrMonthSelector(month: state.month, onChanged: (m) => bloc.add(HrPayrollMonthChanged(m))),
        const SizedBox(height: AppSpacing.xs),
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: 'Phân tách vai trò bảng lương',
          message: 'HR lập bảng lương nháp và theo dõi trạng thái. Kế toán đối soát/chi trả và Hiệu trưởng phê duyệt.',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Tạo bảng lương nháp',
                icon: Icons.calculate_outlined,
                loading: state.submitStatus == SubmitStatus.submitting,
                onPressed: () => _openGenerateSheet(context, bloc),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            PrivacyRevealButton(
              revealed: revealed,
              onToggle: () => bloc.add(const HrPayrollSalaryRevealToggled()),
              onAutoHide: () => bloc.add(const HrPayrollSalaryRevealHidden()),
              showLabel: 'Hiện lương',
              hideLabel: 'Ẩn lương',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (report != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: 'Phiếu lương',
                value: '${report.totalEmployees}',
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              HnStatItem(
                label: 'Tổng thực lĩnh',
                value: PrivacyMask.money(report.totalNet, revealed: revealed),
                accentColor: sem.success,
              ),
            ],
          ),
          if (report.salaryReviewCount > 0 || report.exceptionEntries.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              button: true,
              label: 'Xem chi tiết ngoại lệ bảng lương',
              child: InkWell(
                borderRadius: AppRadius.card,
                onTap: report.exceptionEntries.isNotEmpty
                    ? () => showHrPayrollExceptionDetailSheet(
                        context,
                        entry: report.exceptionEntries.first,
                        revealed: revealed,
                        flaggedEntries: report.exceptionEntries,
                      )
                    : null,
                child: LucianInlineAlert(
                  tone: report.shortfallCount > 0 ? LucianAlertTone.danger : LucianAlertTone.warning,
                  title: 'Cần rà soát ngoại lệ bảng lương',
                  message: _exceptionBannerMessage(report),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        if (payrolls.isEmpty)
          AppEmptyState(
            title: 'Chưa có bảng lương ${state.month.displayLabel}',
            message: 'Bấm Tạo bảng lương nháp để tổng hợp công và nghỉ phép của kỳ lương này.',
            icon: Icons.payments_outlined,
          )
        else
          for (final entry in payrolls) ...[
            _PayrollMonitorCard(
              entry: entry,
              revealed: revealed,
              onTap: () => showHrPayrollExceptionDetailSheet(context, entry: entry, revealed: revealed),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  static String _exceptionBannerMessage(HrPayrollReport report) {
    final parts = <String>[
      if (report.salaryReviewCount > 0) '${report.salaryReviewCount} hồ sơ lương cơ bản thấp bất thường',
      if (report.shortfallCount > 0) '${report.shortfallCount} phiếu khấu trừ vượt lương gộp',
      if (report.unconfirmedInsuranceCount > 0) '${report.unconfirmedInsuranceCount} phiếu chưa xác nhận BHXH',
    ];
    if (parts.isEmpty) return 'Bấm để xem chi tiết phiếu lương cần rà soát.';
    return '${parts.join(' · ')}. Bấm để xem chi tiết.';
  }

  Future<void> _openGenerateSheet(BuildContext context, HrPayrollCommsBloc bloc) {
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tạo bảng lương nháp · ${state.month.displayLabel}',
              style: Theme.of(sheetCtx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              title: 'Bảo toàn phiếu đã duyệt',
              message:
                  'Hệ thống tính lại toàn bộ phiếu lương ở trạng thái Nháp cho ${state.month.displayLabel}. '
                  'Các phiếu đã đối soát, phê duyệt hoặc chi trả sẽ được giữ nguyên.',
            ),
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              label: 'Trượt để tạo bảng lương nháp',
              confirmedLabel: 'Đang tổng hợp bảng lương...',
              onConfirmed: () {
                bloc.add(const HrDraftPayrollGenerated());
                Navigator.of(sheetCtx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PayrollMonitorCard extends StatelessWidget {
  const _PayrollMonitorCard({required this.entry, required this.revealed, required this.onTap});

  final HrPayrollEntry entry;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.payrollStatus(entry.status);
    final workDaysStr = entry.actualWorkDays == entry.actualWorkDays.roundToDouble()
        ? '${entry.actualWorkDays.round()}'
        : '${entry.actualWorkDays}';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(entry.employeeName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${entry.employeeCode} · ${PreschoolEnums.positionLabel(entry.position)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          if (entry.hasAnyException) ...[
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (entry.hasLowBaseSalary)
                  const AppStatusChip(label: 'Lương CB thấp', tone: StatusTone.warning, dense: true),
                if (entry.hasDeductionShortfall)
                  const AppStatusChip(label: 'Vượt khấu trừ', tone: StatusTone.danger, dense: true),
                if (entry.needsInsuranceConfirmation)
                  const AppStatusChip(label: 'Chưa xác nhận BHXH', tone: StatusTone.warning, dense: true),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Công thực tế: $workDaysStr/${entry.standardWorkDays} ngày · '
            'Nghỉ hưởng lương: ${entry.paidLeaveDays} · Không lương: ${entry.unpaidLeaveDays}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tổng thu nhập: ${PrivacyMask.money(entry.grossSalary, revealed: revealed)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Text(
                'Thực lĩnh: ${PrivacyMask.money(entry.netSalary, revealed: revealed)}',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
