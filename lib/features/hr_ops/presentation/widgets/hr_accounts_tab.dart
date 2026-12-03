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
import 'hr_account_form_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 2 của Tab 1 — Quản lý tài khoản nội bộ tuân thủ giới hạn phân cấp HR.
class HrAccountsTab extends StatelessWidget {
  const HrAccountsTab({super.key, required this.state, this.currentUserId});

  final HrDirectoryState state;
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrDirectoryBloc>();
    final items = state.filteredAccounts;
    final busy = state.submitStatus == SubmitStatus.submitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: 'Giới hạn phân quyền Nhân sự (HR)',
          message:
              'HR được quản lý tài khoản Giáo viên, Bếp, Kế toán, HR, Bảo vệ và Phó Hiệu trưởng. Không thể tạo/sửa tài khoản Admin, Hiệu trưởng hoặc chính mình.',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Đồng bộ TK ↔ HS',
                icon: Icons.sync_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => bloc.add(const HrAccountsSyncRequested()),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: 'Tạo tài khoản',
                icon: Icons.person_add_outlined,
                loading: busy,
                onPressed: () => _openCreateAccount(context, bloc),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          hint: 'Tìm tài khoản theo tên, username, mã NV...',
          onChanged: (q) => bloc.add(HrDirectorySearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          const AppEmptyState(
            title: 'Chưa có tài khoản nội bộ phù hợp',
            message: 'Bấm Tạo tài khoản hoặc Đồng bộ TK ↔ HS để liên kết hồ sơ.',
            icon: Icons.manage_accounts_outlined,
          )
        else
          for (final acc in items) ...[
            _AccountCard(
              account: acc,
              revealed: state.privacyRevealed,
              currentUserId: currentUserId,
              onEdit: () => _openEditAccount(context, bloc, acc),
              onChangeRole: () => _openChangeRole(context, bloc, acc),
              onDeactivate: () => _confirmDeactivate(context, bloc, acc),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openCreateAccount(BuildContext context, HrDirectoryBloc bloc) async {
    final input = await showHrCreateAccountSheet(context);
    if (input != null && context.mounted) {
      bloc.add(HrAccountCreated(input));
    }
  }

  Future<void> _openEditAccount(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final input = await showHrEditAccountSheet(context, account: acc);
    if (input != null && context.mounted) {
      bloc.add(HrAccountUpdated(account: acc, input: input, currentUserId: currentUserId));
    }
  }

  Future<void> _openChangeRole(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final result = await showHrChangeAccountRoleSheet(context, account: acc);
    if (result != null && context.mounted) {
      bloc.add(
        HrAccountRoleChanged(
          account: acc,
          role: result.role,
          position: result.position,
          releaseClassroomAssignments: result.releaseClassrooms,
          currentUserId: currentUserId,
        ),
      );
    }
  }

  Future<void> _confirmDeactivate(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Vô hiệu hóa tài khoản',
      message: 'Thu hồi quyền truy cập của "@${acc.username}" (${acc.fullName})? Phiên đăng nhập hiện tại sẽ bị khóa.',
      confirmLabel: 'Vô hiệu hóa',
      destructive: true,
    );
    if (confirmed && context.mounted) {
      bloc.add(HrAccountDeactivated(account: acc, currentUserId: currentUserId));
    }
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.revealed,
    required this.currentUserId,
    required this.onEdit,
    required this.onChangeRole,
    required this.onDeactivate,
  });

  final InternalAccount account;
  final bool revealed;
  final String? currentUserId;
  final VoidCallback onEdit;
  final VoidCallback onChangeRole;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.accountStatus(account.status);
    final restriction = HrHierarchyGuard.accountRestrictionReason(
      targetId: account.id,
      targetRole: account.role,
      targetPosition: account.position,
      currentUserId: currentUserId,
    );
    final posLabel = account.position.isNotEmpty
        ? PreschoolEnums.positionLabel(account.position)
        : HrHierarchyGuard.roleLabel(account.role);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(account.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '@${account.username} · $posLabel'
              '${account.employeeCode.isNotEmpty ? ' · ${account.employeeCode}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'SĐT: ${PrivacyMask.phone(account.phone, revealed: revealed)} · '
            'Email: ${PrivacyMask.email(account.email, revealed: revealed)}',
            style: theme.textTheme.bodySmall,
          ),
          if (restriction != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(restriction, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: restriction == null ? onEdit : null,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Cập nhật'),
              ),
              OutlinedButton.icon(
                onPressed: restriction == null ? onChangeRole : null,
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Text('Đổi vai trò'),
              ),
              TextButton.icon(
                onPressed: (restriction == null && account.status != 'inactive') ? onDeactivate : null,
                icon: const Icon(Icons.block_rounded, size: 16),
                label: const Text('Vô hiệu hóa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
