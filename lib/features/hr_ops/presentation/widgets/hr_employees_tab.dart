import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_directory_bloc.dart';
import 'hr_employee_form_sheet.dart';
import 'hr_employee_history_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 1 — Danh bạ hồ sơ nhân sự kèm PrivacyMask và bảo vệ phân cấp HR (**Lucian #072**).
class HrEmployeesTab extends StatelessWidget {
  const HrEmployeesTab({super.key, required this.state, this.currentUserId});

  final HrDirectoryState state;
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrDirectoryBloc>();
    final items = state.filteredEmployees;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          hint: 'Tìm theo tên, mã NV, SĐT, bộ phận...',
          onChanged: (q) => bloc.add(HrDirectorySearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final opt in const [
                ('all', 'Tất cả'),
                ('active', 'Đang làm'),
                ('on_leave', 'Tạm nghỉ'),
                ('resigned', 'Đã nghỉ'),
              ]) ...[
                AppFilterChip(
                  label: opt.$2,
                  selected: state.statusFilter == opt.$1,
                  onSelected: (_) => bloc.add(HrDirectoryStatusFilterChanged(opt.$1)),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        if (state.departments.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppFilterChip(
                  label: 'Mọi tổ/bộ phận',
                  selected: state.departmentFilter == null,
                  onSelected: (_) => bloc.add(const HrDirectoryDepartmentFilterChanged(null)),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final d in state.departments) ...[
                  AppFilterChip(
                    label: d.name,
                    selected: state.departmentFilter == d.id,
                    onSelected: (_) => bloc.add(HrDirectoryDepartmentFilterChanged(d.id)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'Thêm hồ sơ nhân sự',
          icon: Icons.person_add_alt_1_outlined,
          loading: state.submitStatus == SubmitStatus.submitting,
          onPressed: () => _openEmployeeForm(context, bloc, state.departments),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          const AppEmptyState(
            title: 'Chưa có hồ sơ nhân sự phù hợp',
            message: 'Thử đổi bộ lọc hoặc bấm Thêm hồ sơ nhân sự để tạo mới.',
            icon: Icons.badge_outlined,
          )
        else
          for (final emp in items) ...[
            _EmployeeCard(
              employee: emp,
              revealed: state.privacyRevealed,
              currentUserId: currentUserId,
              onEdit: () => _openEmployeeForm(context, bloc, state.departments, initial: emp),
              onResign: () => _confirmResign(context, bloc, emp),
              onHistory: () => _openHistory(context, bloc, emp),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openEmployeeForm(
    BuildContext context,
    HrDirectoryBloc bloc,
    List<HrDepartment> departments, {
    HrEmployee? initial,
  }) async {
    final input = await showHrEmployeeFormSheet(context, departments: departments, initial: initial);
    if (input != null && context.mounted) {
      bloc.add(HrEmployeeSaved(employeeId: initial?.id, input: input));
    }
  }

  Future<void> _confirmResign(BuildContext context, HrDirectoryBloc bloc, HrEmployee emp) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Xác nhận cho nghỉ việc',
      message:
          'Chuyển hồ sơ "${emp.fullName}" (${emp.employeeCode}) sang trạng thái Đã nghỉ việc? Tài khoản liên kết sẽ tự động vô hiệu hóa.',
      confirmLabel: 'Cho nghỉ việc',
      destructive: true,
    );
    if (confirmed && context.mounted) {
      bloc.add(HrEmployeeResigned(employee: emp, currentUserId: currentUserId));
    }
  }

  void _openHistory(BuildContext context, HrDirectoryBloc bloc, HrEmployee emp) {
    bloc.add(HrEmployeeHistoryRequested(emp.id));
    showHrEmployeeHistorySheet(context, bloc: bloc, employee: emp);
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.revealed,
    required this.currentUserId,
    required this.onEdit,
    required this.onResign,
    required this.onHistory,
  });

  final HrEmployee employee;
  final bool revealed;
  final String? currentUserId;
  final VoidCallback onEdit;
  final VoidCallback onResign;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.employeeStatus(employee.status);
    final editRestriction = HrHierarchyGuard.employeeRestrictionReason(
      position: employee.position,
      payrollRole: employee.payrollRole,
      linkedRole: employee.linkedRole,
      linkedUserId: employee.linkedUserId,
      currentUserId: currentUserId,
    );
    final resignRestriction = HrHierarchyGuard.employeeRestrictionReason(
      position: employee.position,
      payrollRole: employee.payrollRole,
      linkedRole: employee.linkedRole,
      linkedUserId: employee.linkedUserId,
      currentUserId: currentUserId,
      forResign: true,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(employee.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${employee.employeeCode} · ${PreschoolEnums.positionLabel(employee.position)}'
              '${employee.departmentName.isNotEmpty ? ' · ${employee.departmentName}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          _InfoLine(
            label: 'SĐT',
            value: PrivacyMask.phone(employee.phone, revealed: revealed),
          ),
          _InfoLine(
            label: 'Email',
            value: PrivacyMask.email(employee.email, revealed: revealed),
          ),
          _InfoLine(
            label: 'CCCD',
            value: PrivacyMask.code(employee.idCard, revealed: revealed),
          ),
          if (employee.bankAccountNumber.isNotEmpty)
            _InfoLine(
              label: 'Ngân hàng',
              value:
                  '${PreschoolEnums.bankLabel(employee.bankName)} · ${PrivacyMask.code(employee.bankAccountNumber, revealed: revealed)}',
            ),
          _InfoLine(
            label: 'Lương cơ bản',
            value: PrivacyMask.money(employee.baseSalary, revealed: revealed),
          ),
          if (employee.contractType.isNotEmpty)
            _InfoLine(label: 'Hợp đồng', value: PreschoolEnums.contractTypeLabel(employee.contractType)),
          if (editRestriction != null) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              icon: Icons.lock_outline_rounded,
              title: editRestriction,
              message: 'Hồ sơ nằm ngoài phạm vi sửa đổi theo phân cấp quản trị HR.',
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: editRestriction == null ? onEdit : null,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Sửa hồ sơ'),
              ),
              OutlinedButton.icon(
                onPressed: (!employee.isResigned && resignRestriction == null) ? onResign : null,
                icon: const Icon(Icons.person_off_outlined, size: 16),
                label: const Text('Cho nghỉ việc'),
              ),
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Icons.history_rounded, size: 16),
                label: const Text('Lịch sử'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
