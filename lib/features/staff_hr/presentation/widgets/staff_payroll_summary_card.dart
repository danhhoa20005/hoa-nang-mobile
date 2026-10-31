import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/staff_payroll.dart';

/// Thẻ hiển thị Phiếu lương cá nhân chỉ đọc (`StaffPayrollSummaryCard`).
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class StaffPayrollSummaryCard extends StatelessWidget {
  const StaffPayrollSummaryCard({
    super.key,
    required this.month,
    required this.year,
    this.payroll,
  });

  final int month;
  final int year;
  final StaffPayrollSlip? payroll;

  @override
  Widget build(BuildContext context) {
    final slip = payroll;
    if (slip == null) {
      return AppSectionCard(
        title: 'Phiếu lương kỳ ${month.toString().padLeft(2, '0')}/$year',
        icon: Icons.payments_outlined,
        iconColor: AppColors.secondary,
        children: const [
          Text(
            'Chưa có phiếu lương được xác nhận cho kỳ này. Kế toán và Ban giám hiệu sẽ công bố sau khi hoàn tất đối soát công.',
          ),
        ],
      );
    }

    return AppSectionCard(
      title: 'Phiếu lương kỳ ${slip.periodLabel}',
      icon: Icons.payments_outlined,
      iconColor: AppColors.secondary,
      trailing: AppStatusBadge.fromStatus(
        status: slip.status,
        label: slip.statusLabel,
      ),
      children: [
        AppKeyValueRow(
          label: 'Lương cơ bản',
          value: SchoolDateUtils.formatCurrencyVnd(slip.baseSalary),
          alignEnd: true,
        ),
        AppKeyValueRow(
          label: 'Ngày công thực tế / chuẩn',
          value: '${slip.actualWorkDays} / ${slip.standardWorkDays} công',
          alignEnd: true,
        ),
        AppKeyValueRow(
          label: 'Tổng phụ cấp & làm thêm',
          value: SchoolDateUtils.formatCurrencyVnd(
            slip.totalAllowances + slip.overtimePay,
          ),
          alignEnd: true,
        ),
        AppKeyValueRow(
          label: 'Khấu trừ bảo hiểm & tạm ứng',
          value: SchoolDateUtils.formatCurrencyVnd(slip.totalDeductions),
          alignEnd: true,
        ),
        AppKeyValueRow(
          label: 'Thực lĩnh (Net)',
          value: SchoolDateUtils.formatCurrencyVnd(slip.netSalary),
          alignEnd: true,
          isValueBold: true,
          valueColor: AppColors.primary,
        ),
      ],
    );
  }
}
