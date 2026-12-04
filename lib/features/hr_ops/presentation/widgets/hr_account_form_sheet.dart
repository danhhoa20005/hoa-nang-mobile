import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';

/// Kết quả đổi vai trò tài khoản nội bộ.
class AccountRoleChangeResult {
  const AccountRoleChangeResult({required this.role, required this.position, required this.releaseClassrooms});

  final String role;
  final String position;
  final bool releaseClassrooms;
}

/// Mở bottom sheet tạo tài khoản nội bộ (tuân thủ `HrHierarchyGuard`, không cho phép Admin / Hiệu trưởng).
Future<InternalAccountCreateInput?> showHrCreateAccountSheet(BuildContext context) {
  return showAppBottomSheet<InternalAccountCreateInput>(context, builder: (_) => const _CreateAccountSheet());
}

/// Mở bottom sheet cập nhật thông tin tài khoản nội bộ.
Future<InternalAccountUpdateInput?> showHrEditAccountSheet(BuildContext context, {required InternalAccount account}) {
  return showAppBottomSheet<InternalAccountUpdateInput>(context, builder: (_) => _EditAccountSheet(account: account));
}

/// Mở bottom sheet đổi vai trò/chức danh tài khoản nội bộ (tuân thủ `HrHierarchyGuard`).
Future<AccountRoleChangeResult?> showHrChangeAccountRoleSheet(
  BuildContext context, {
  required InternalAccount account,
}) {
  return showAppBottomSheet<AccountRoleChangeResult>(
    context,
    builder: (_) => _ChangeAccountRoleSheet(account: account),
  );
}

class _CreateAccountSheet extends StatefulWidget {
  const _CreateAccountSheet();

  @override
  State<_CreateAccountSheet> createState() => _CreateAccountSheetState();
}

class _CreateAccountSheetState extends State<_CreateAccountSheet> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'teacher';
  String _position = 'teacher';
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text;
    final n = _nameCtrl.text.trim();
    if (u.length < 3 || p.length < 8 || n.isEmpty) {
      setState(() => _error = context.l10n.hrOpsAccFormValidation);
      return;
    }
    Navigator.of(context).pop(
      InternalAccountCreateInput(
        username: u,
        password: p,
        fullName: n,
        role: _role,
        position: _position,
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final positions = HrHierarchyGuard.validPositionsForHrRole(_role);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsAccFormCreateTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          AppTextField(label: l10n.hrOpsAccFormUsername, controller: _userCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsAccFormPassword, controller: _passCtrl, obscure: true),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsFullNameRequired, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: InputDecoration(labelText: l10n.hrOpsAccFormRoleGroup),
            items: [
              for (final r in HrHierarchyGuard.hrAssignableRoles)
                DropdownMenuItem(value: r, child: Text(HrHierarchyGuard.roleLabel(r))),
            ],
            onChanged: (v) {
              final nextRole = v ?? 'teacher';
              setState(() {
                _role = nextRole;
                _position = HrHierarchyGuard.defaultPositionForHrRole(nextRole);
              });
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: positions.contains(_position) ? _position : positions.first,
            decoration: InputDecoration(labelText: l10n.hrOpsPositionRequired),
            items: [
              for (final pos in positions) DropdownMenuItem(value: pos, child: Text(PreschoolEnums.positionLabel(pos))),
            ],
            onChanged: (v) => setState(() => _position = v ?? positions.first),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsPhone, controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmail, controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.hrOpsCreateAccount, onPressed: _submit),
        ],
      ),
    );
  }
}

class _EditAccountSheet extends StatefulWidget {
  const _EditAccountSheet({required this.account});

  final InternalAccount account;

  @override
  State<_EditAccountSheet> createState() => _EditAccountSheetState();
}

class _EditAccountSheetState extends State<_EditAccountSheet> {
  late final _nameCtrl = TextEditingController(text: widget.account.fullName);
  late final _phoneCtrl = TextEditingController(text: widget.account.phone);
  late final _emailCtrl = TextEditingController(text: widget.account.email);
  final _passCtrl = TextEditingController();
  late String _status = widget.account.status;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsAccFormEditTitle(widget.account.username),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.hrOpsFullNameRequired, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsPhone, controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsEmail, controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: InputDecoration(labelText: l10n.hrOpsAccFormStatusLabel),
            items: [
              DropdownMenuItem(value: 'active', child: Text(l10n.hrOpsAccStatusActive)),
              DropdownMenuItem(value: 'suspended', child: Text(l10n.hrOpsAccStatusSuspended)),
              DropdownMenuItem(value: 'inactive', child: Text(l10n.hrOpsDeactivate)),
            ],
            onChanged: (v) => setState(() => _status = v ?? 'active'),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsAccFormResetPass, controller: _passCtrl, obscure: true),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsSaveChanges,
            onPressed: () {
              if (_nameCtrl.text.trim().isEmpty) return;
              Navigator.of(context).pop(
                InternalAccountUpdateInput(
                  fullName: _nameCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                  status: _status,
                  password: _passCtrl.text.isEmpty ? null : _passCtrl.text,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChangeAccountRoleSheet extends StatefulWidget {
  const _ChangeAccountRoleSheet({required this.account});

  final InternalAccount account;

  @override
  State<_ChangeAccountRoleSheet> createState() => _ChangeAccountRoleSheetState();
}

class _ChangeAccountRoleSheetState extends State<_ChangeAccountRoleSheet> {
  late String _role = HrHierarchyGuard.hrAssignableRoles.contains(widget.account.role)
      ? widget.account.role
      : 'teacher';
  late String _position = HrHierarchyGuard.validPositionsForHrRole(_role).contains(widget.account.position)
      ? widget.account.position
      : HrHierarchyGuard.defaultPositionForHrRole(_role);
  bool _releaseClassrooms = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final positions = HrHierarchyGuard.validPositionsForHrRole(_role);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsAccFormChangeRoleTitle(widget.account.username),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: InputDecoration(labelText: l10n.hrOpsAccFormNewRole),
            items: [
              for (final r in HrHierarchyGuard.hrAssignableRoles)
                DropdownMenuItem(value: r, child: Text(HrHierarchyGuard.roleLabel(r))),
            ],
            onChanged: (v) {
              final next = v ?? 'teacher';
              setState(() {
                _role = next;
                _position = HrHierarchyGuard.defaultPositionForHrRole(next);
              });
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: positions.contains(_position) ? _position : positions.first,
            decoration: InputDecoration(labelText: l10n.hrOpsPositionRequired),
            items: [
              for (final pos in positions) DropdownMenuItem(value: pos, child: Text(PreschoolEnums.positionLabel(pos))),
            ],
            onChanged: (v) => setState(() => _position = v ?? positions.first),
          ),
          if (widget.account.role == 'teacher' && _role != 'teacher')
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _releaseClassrooms,
              onChanged: (v) => setState(() => _releaseClassrooms = v ?? false),
              title: Text(l10n.hrOpsAccFormReleaseClasses),
            ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsAccFormConfirmRole,
            onPressed: () => Navigator.of(
              context,
            ).pop(AccountRoleChangeResult(role: _role, position: _position, releaseClassrooms: _releaseClassrooms)),
          ),
        ],
      ),
    );
  }
}
