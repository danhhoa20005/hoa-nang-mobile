import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/principal_dashboard_bloc.dart';

/// Mở bottom sheet gửi Thông báo nội bộ / Chỉ đạo từ Ban Giám hiệu (`POST /hr/internal/announcements`).
Future<void> showInternalDirectiveSheet(BuildContext context, {required PrincipalDashboardBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _InternalDirectiveSheet(bloc: bloc));
}

class _InternalDirectiveSheet extends StatefulWidget {
  const _InternalDirectiveSheet({required this.bloc});

  final PrincipalDashboardBloc bloc;

  @override
  State<_InternalDirectiveSheet> createState() => _InternalDirectiveSheetState();
}

class _InternalDirectiveSheetState extends State<_InternalDirectiveSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String _category = 'directive';
  String _priority = 'high';
  final Set<String> _selectedRoles = {'teacher', 'chef', 'accountant', 'hr', 'guard'};
  String? _errorText;

  static const _categories = [('directive', 'Chỉ đạo'), ('general', 'Thông báo chung'), ('meeting', 'Lịch họp')];

  static const _priorities = [('normal', 'Bình thường'), ('high', 'Quan trọng'), ('urgent', 'Khẩn cấp')];

  static const _roles = [
    ('teacher', 'Giáo viên'),
    ('chef', 'Bếp / Dinh dưỡng'),
    ('accountant', 'Kế toán'),
    ('hr', 'Nhân sự'),
    ('guard', 'Bảo vệ'),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final message = _messageCtrl.text.trim();
    if (title.isEmpty || message.isEmpty) {
      setState(() => _errorText = 'Vui lòng nhập đầy đủ tiêu đề và nội dung chỉ đạo.');
      return;
    }
    if (_selectedRoles.isEmpty) {
      setState(() => _errorText = 'Vui lòng chọn ít nhất một bộ phận nhận thông báo.');
      return;
    }
    final eventAt = _category == 'meeting' ? DateTime.now().add(const Duration(hours: 2)) : null;
    widget.bloc.add(
      InternalDirectiveSent(
        category: _category,
        priority: _priority,
        title: title,
        message: message,
        roles: _selectedRoles.toList(growable: false),
        location: _locationCtrl.text.trim(),
        eventAt: eventAt,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Gửi thông báo nội bộ / Chỉ đạo',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Loại thông báo', style: theme.textTheme.labelMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (key, label) in _categories)
                AppFilterChip(
                  label: label,
                  selected: _category == key,
                  onSelected: (_) => setState(() => _category = key),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Mức độ ưu tiên', style: theme.textTheme.labelMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (key, label) in _priorities)
                AppFilterChip(
                  label: label,
                  selected: _priority == key,
                  onSelected: (_) => setState(() => _priority = key),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Bộ phận nhận', style: theme.textTheme.labelMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (role, label) in _roles)
                AppFilterChip(
                  label: label,
                  selected: _selectedRoles.contains(role),
                  onSelected: (checked) => setState(() {
                    if (checked) {
                      _selectedRoles.add(role);
                    } else {
                      _selectedRoles.remove(role);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Tiêu đề *', controller: _titleCtrl, maxLength: 160),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Nội dung chỉ đạo *', controller: _messageCtrl, maxLines: 4, maxLength: 2000),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Địa điểm (tùy chọn)', controller: _locationCtrl, maxLength: 160),
          if (_errorText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_errorText!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Gửi chỉ đạo ngay', icon: Icons.send_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
