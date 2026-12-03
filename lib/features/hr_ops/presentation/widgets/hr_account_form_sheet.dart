import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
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
      setState(() => _error = 'Username ≥ 3 ký tự, mật khẩu ≥ 8 ký tự và họ tên bắt buộc.');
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
            'Tạo tài khoản nội bộ',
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
          AppTextField(label: 'Tên đăng nhập *', controller: _userCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Mật khẩu (tối thiểu 8 ký tự) *', controller: _passCtrl, obscure: true),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Họ và tên *', controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Nhóm vai trò *'),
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
            decoration: const InputDecoration(labelText: 'Chức danh *'),
            items: [
              for (final pos in positions) DropdownMenuItem(value: pos, child: Text(PreschoolEnums.positionLabel(pos))),
            ],
            onChanged: (v) => setState(() => _position = v ?? positions.first),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Số điện thoại', controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Email', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Tạo tài khoản', onPressed: _submit),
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
            'Cập nhật @${widget.account.username}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Họ và tên *', controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Số điện thoại', controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Email', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Trạng thái tài khoản'),
            items: const [
              DropdownMenuItem(value: 'active', child: Text('Hoạt động')),
              DropdownMenuItem(value: 'suspended', child: Text('Tạm ngưng')),
              DropdownMenuItem(value: 'inactive', child: Text('Vô hiệu hóa')),
            ],
            onChanged: (v) => setState(() => _status = v ?? 'active'),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Đặt lại mật khẩu mới (tùy chọn, ≥ 8 ký tự)', controller: _passCtrl, obscure: true),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Lưu thay đổi',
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
            'Đổi vai trò — @${widget.account.username}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Vai trò mới *'),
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
            decoration: const InputDecoration(labelText: 'Chức danh *'),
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
              title: const Text('Gỡ phân công lớp đang đứng nếu có'),
            ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Xác nhận đổi vai trò',
            onPressed: () => Navigator.of(
              context,
            ).pop(AccountRoleChangeResult(role: _role, position: _position, releaseClassrooms: _releaseClassrooms)),
          ),
        ],
      ),
    );
  }
}
