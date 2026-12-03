import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../bloc/principal_dashboard_bloc.dart';
import '../bloc/principal_directives_history_bloc.dart';
import 'internal_directive_history_view.dart';

/// Mở bottom sheet gửi Thông báo nội bộ / Chỉ đạo & xem lịch sử đã gửi kèm biên nhận đọc (`PR15`).
Future<void> showInternalDirectiveSheet(
  BuildContext context, {
  required PrincipalDashboardBloc bloc,
  PrincipalDirectivesHistoryBloc? historyBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _InternalDirectiveSheet(bloc: bloc, historyBloc: historyBloc),
  );
}

enum _DirectiveTab { compose, history }

class _InternalDirectiveSheet extends StatefulWidget {
  const _InternalDirectiveSheet({required this.bloc, this.historyBloc});

  final PrincipalDashboardBloc bloc;
  final PrincipalDirectivesHistoryBloc? historyBloc;

  @override
  State<_InternalDirectiveSheet> createState() => _InternalDirectiveSheetState();
}

class _InternalDirectiveSheetState extends State<_InternalDirectiveSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  _DirectiveTab _tab = _DirectiveTab.compose;
  PrincipalDirectivesHistoryBloc? _ownedHistoryBloc;
  String _category = 'directive';
  String _priority = 'high';
  final Set<String> _selectedRoles = {'teacher', 'chef', 'accountant', 'hr', 'guard'};
  DateTime? _meetingDate;
  TimeOfDay? _meetingTime;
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

  PrincipalDirectivesHistoryBloc _ensureHistoryBloc() {
    if (widget.historyBloc != null) return widget.historyBloc!;
    return _ownedHistoryBloc ??= sl<PrincipalDirectivesHistoryBloc>();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _locationCtrl.dispose();
    _ownedHistoryBloc?.close();
    super.dispose();
  }

  DateTime? get _resolvedMeetingAt {
    final d = _meetingDate;
    final t = _meetingTime;
    if (d == null || t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _pickMeetingDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _meetingDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _meetingDate = picked;
        _errorText = null;
      });
    }
  }

  Future<void> _pickMeetingTime() async {
    final picked = await showTimePicker(context: context, initialTime: _meetingTime ?? TimeOfDay.now());
    if (picked != null && mounted) {
      setState(() {
        _meetingTime = picked;
        _errorText = null;
      });
    }
  }

  Future<void> _submit() async {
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
    DateTime? eventAt;
    if (_category == 'meeting') {
      eventAt = _resolvedMeetingAt;
      if (eventAt == null) {
        setState(() => _errorText = 'Vui lòng chọn đầy đủ ngày và giờ họp.');
        return;
      }
      if (!eventAt.isAfter(DateTime.now())) {
        setState(() => _errorText = 'Thời điểm họp phải ở trong tương lai.');
        return;
      }
    }

    final roleLabels = [
      for (final (role, label) in _roles)
        if (_selectedRoles.contains(role)) label,
    ];
    final catLabel = _categories.firstWhere((e) => e.$1 == _category).$2;
    final prioLabel = _priorities.firstWhere((e) => e.$1 == _priority).$2;
    final meetingLine = eventAt != null ? '\nThời gian họp: ${Formatters.dateTime(eventAt)}' : '';

    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Xác nhận phát hành thông báo?',
      message:
          'Loại: $catLabel · Mức độ: $prioLabel\n'
          'Phạm vi gửi (${roleLabels.length} bộ phận): ${roleLabels.join(', ')}.'
          '$meetingLine\n\nThông báo sẽ được gửi ngay tới toàn bộ nhân sự thuộc các bộ phận đã chọn.',
      confirmLabel: 'Xác nhận gửi',
      destructive: _priority == 'urgent',
    );
    if (!confirmed || !mounted) return;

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
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Thông báo nội bộ / Chỉ đạo',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            HnSegmentedTabs<_DirectiveTab>(
              selected: _tab,
              onChanged: (next) {
                setState(() => _tab = next);
                if (next == _DirectiveTab.history) {
                  _ensureHistoryBloc().add(const SentDirectivesLoaded());
                }
              },
              options: const [
                HnSegmentOption(value: _DirectiveTab.compose, label: 'Soạn chỉ đạo'),
                HnSegmentOption(value: _DirectiveTab.history, label: 'Đã gửi'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_tab == _DirectiveTab.history)
              BlocProvider<PrincipalDirectivesHistoryBloc>.value(
                value: _ensureHistoryBloc(),
                child: const InternalDirectiveHistoryView(),
              )
            else
              _buildComposeForm(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildComposeForm(ThemeData theme) {
    final dateText = _meetingDate == null ? 'Chọn ngày họp *' : Formatters.date(_meetingDate);
    final timeText = _meetingTime == null
        ? 'Chọn giờ họp *'
        : '${_meetingTime!.hour.toString().padLeft(2, '0')}:${_meetingTime!.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                onSelected: (_) => setState(() {
                  _category = key;
                  _errorText = null;
                }),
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
        Text('Bộ phận nhận (${_selectedRoles.length})', style: theme.textTheme.labelMedium),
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
        if (_category == 'meeting') ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thời gian họp bắt buộc',
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: dateText,
                        icon: Icons.calendar_today_outlined,
                        variant: AppButtonVariant.outlined,
                        onPressed: _pickMeetingDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: AppButton(
                        label: timeText,
                        icon: Icons.access_time_rounded,
                        variant: AppButtonVariant.outlined,
                        onPressed: _pickMeetingTime,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
        AppButton(label: 'Tiếp tục & Xác nhận gửi', icon: Icons.send_rounded, onPressed: _submit),
      ],
    );
  }
}
