import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem chi tiết phiếu lương & ngoại lệ lương (`HR12` — CHỈ XEM cho HR).
///
/// SECURITY:
/// - Tôn trọng `PrivacyMask` cho toàn bộ số tiền.
/// - Tuyệt đối không tính toán lại lương ở phía client; chỉ hiển thị số liệu server trả về.
/// - Không có bất kỳ nút đối soát, điều chỉnh, phê duyệt hay chi trả nào cho vai trò HR.
Future<void> showHrPayrollExceptionDetailSheet(
  BuildContext context, {
  required HrPayrollEntry entry,
  required bool revealed,
  List<HrPayrollEntry> flaggedEntries = const [],
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) =>
        _HrPayrollDetailSheet(initialEntry: entry, initialRevealed: revealed, flaggedEntries: flaggedEntries),
  );
}

class _HrPayrollDetailSheet extends StatefulWidget {
  const _HrPayrollDetailSheet({
    required this.initialEntry,
    required this.initialRevealed,
    required this.flaggedEntries,
  });

  final HrPayrollEntry initialEntry;
  final bool initialRevealed;
  final List<HrPayrollEntry> flaggedEntries;

  @override
  State<_HrPayrollDetailSheet> createState() => _HrPayrollDetailSheetState();
}

class _HrPayrollDetailSheetState extends State<_HrPayrollDetailSheet> {
  late HrPayrollEntry _entry = widget.initialEntry;
  late bool _revealed = widget.initialRevealed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.payrollStatus(_entry.status);
    final workDaysStr = _entry.actualWorkDays == _entry.actualWorkDays.roundToDouble()
        ? '${_entry.actualWorkDays.round()}'
        : '${_entry.actualWorkDays}';
    final flags = _anomalyMessages(_entry, revealed: _revealed);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(_entry.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${_entry.employeeCode} · ${PreschoolEnums.positionLabel(_entry.position)}'
              ' · Tháng ${_entry.month.toString().padLeft(2, '0')}/${_entry.year}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: PrivacyRevealButton(
              revealed: _revealed,
              onToggle: () => setState(() => _revealed = !_revealed),
              onAutoHide: () => setState(() => _revealed = false),
              showLabel: 'Hiện số tiền',
              hideLabel: 'Ẩn số tiền',
            ),
          ),
          if (widget.flaggedEntries.length > 1) ...[
            const SizedBox(height: AppSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in widget.flaggedEntries) ...[
                    AppFilterChip(
                      label: item.employeeName,
                      selected: item.id == _entry.id,
                      onSelected: (_) => setState(() => _entry = item),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (flags.isNotEmpty) ...[
            LucianInlineAlert(
              tone: _entry.hasDeductionShortfall ? LucianAlertTone.danger : LucianAlertTone.warning,
              icon: Icons.warning_amber_rounded,
              title: 'Ngoại lệ cần lưu ý (${flags.length})',
              message: flags.map((m) => '• $m').join('\n'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chi tiết bảng lương (dữ liệu từ máy chủ)',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(
                  label: 'Lương cơ bản',
                  value: PrivacyMask.money(_entry.baseSalary, revealed: _revealed),
                ),
                HrInfoLine(label: 'Công thực tế', value: '$workDaysStr/${_entry.standardWorkDays} ngày'),
                HrInfoLine(
                  label: 'Nghỉ phép',
                  value: 'Hưởng lương ${_entry.paidLeaveDays} · Không lương ${_entry.unpaidLeaveDays}',
                ),
                HrInfoLine(
                  label: 'Phụ cấp CV',
                  value: PrivacyMask.money(_entry.positionAllowance, revealed: _revealed),
                ),
                HrInfoLine(
                  label: 'Phụ cấp ăn trưa',
                  value: PrivacyMask.money(_entry.lunchAllowance, revealed: _revealed),
                ),
                if (_entry.otherAllowance > 0)
                  HrInfoLine(
                    label: 'Phụ cấp khác',
                    value: PrivacyMask.money(_entry.otherAllowance, revealed: _revealed),
                  ),
                HrInfoLine(
                  label: 'Làm thêm giờ',
                  value:
                      '${HrStatusDisplay.minutesLabel(_entry.overtimeMinutes)} · '
                      '${PrivacyMask.money(_entry.overtimePay, revealed: _revealed)}',
                ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  label: 'Khấu trừ BHXH',
                  value: PrivacyMask.money(_entry.insuranceDeduction, revealed: _revealed),
                ),
                HrInfoLine(
                  label: 'Tạm ứng',
                  value: PrivacyMask.money(_entry.advancePayment, revealed: _revealed),
                ),
                if (_entry.otherDeduction > 0)
                  HrInfoLine(
                    label: 'Khấu trừ khác',
                    value: PrivacyMask.money(_entry.otherDeduction, revealed: _revealed),
                  ),
                if (_entry.deductionShortfall > 0)
                  HrInfoLine(
                    label: 'Thiếu hụt KT',
                    value: PrivacyMask.money(_entry.deductionShortfall, revealed: _revealed),
                  ),
                const Divider(height: AppSpacing.md),
                HrInfoLine(
                  label: 'Tổng thu nhập',
                  value: PrivacyMask.money(_entry.grossSalary, revealed: _revealed),
                ),
                HrInfoLine(
                  label: 'Thực lĩnh',
                  value: PrivacyMask.money(_entry.netSalary, revealed: _revealed),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bảo hiểm & mốc xử lý', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(label: 'Xác nhận BHXH', value: _entry.insuranceConfirmed ? 'Đã xác nhận' : 'Chưa xác nhận'),
                if (_entry.insuranceBasisNote.isNotEmpty)
                  HrInfoLine(label: 'Căn cứ BHXH', value: _entry.insuranceBasisNote),
                if (_entry.reviewedAt != null)
                  HrInfoLine(label: 'Kế toán đối soát', value: Formatters.dateTime(_entry.reviewedAt)),
                if (_entry.confirmedAt != null)
                  HrInfoLine(label: 'Hiệu trưởng duyệt', value: Formatters.dateTime(_entry.confirmedAt)),
                if (_entry.paidAt != null) HrInfoLine(label: 'Ngày chi trả', value: Formatters.dateTime(_entry.paidAt)),
                if (_entry.note.isNotEmpty) HrInfoLine(label: 'Ghi chú', value: _entry.note),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.lock_outline_rounded,
            title: 'Chỉ xem đối với Nhân sự (HR)',
            message:
                'Điều chỉnh phụ cấp/khấu trừ, đối soát, xác nhận và chi trả lương thuộc quyền Kế toán / Hiệu trưởng trên Web.',
          ),
        ],
      ),
    );
  }

  static List<String> _anomalyMessages(HrPayrollEntry entry, {required bool revealed}) {
    return [
      if (entry.hasLowBaseSalary)
        'Lương cơ bản thấp bất thường (${PrivacyMask.money(entry.baseSalary, revealed: revealed)}, dưới 1.000.000 ₫/tháng).',
      if (entry.hasDeductionShortfall)
        'Tổng khấu trừ vượt lương gộp (${PrivacyMask.money(entry.deductionShortfall, revealed: revealed)}).',
      if (entry.needsInsuranceConfirmation) 'Chưa xác nhận căn cứ bảo hiểm (BHXH) hoặc thiếu ghi chú căn cứ.',
    ];
  }
}
