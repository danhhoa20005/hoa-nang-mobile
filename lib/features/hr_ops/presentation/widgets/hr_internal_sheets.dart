import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';

/// Mở bottom sheet phát hành bảng công tháng (`POST /hr/internal/timesheets`) với **Lucian #462**.
Future<({String employeeId, String period})?> showHrPublishTimesheetSheet(
  BuildContext context, {
  required List<HrActiveStaffRef> employees,
  required String defaultPeriod,
}) {
  return showAppBottomSheet<({String employeeId, String period})>(
    context,
    builder: (_) => _PublishTimesheetSheet(employees: employees, defaultPeriod: defaultPeriod),
  );
}

/// Mở bottom sheet gửi thông báo nội bộ (`POST /hr/internal/announcements`) với **Lucian #438**.
///
/// SECURITY: Chỉ cung cấp loại thông báo HR được phép (`general`, `meeting`, `shift`)
/// và cố định mức độ ưu tiên `normal` (tránh 403 từ backend).
Future<InternalAnnouncementInput?> showHrSendAnnouncementSheet(BuildContext context) {
  return showAppBottomSheet<InternalAnnouncementInput>(context, builder: (_) => const _SendAnnouncementSheet());
}

class _PublishTimesheetSheet extends StatefulWidget {
  const _PublishTimesheetSheet({required this.employees, required this.defaultPeriod});

  final List<HrActiveStaffRef> employees;
  final String defaultPeriod;

  @override
  State<_PublishTimesheetSheet> createState() => _PublishTimesheetSheetState();
}

class _PublishTimesheetSheetState extends State<_PublishTimesheetSheet> {
  late String? _employeeId = widget.employees.isNotEmpty ? widget.employees.first.employeeId : null;
  late final _periodCtrl = TextEditingController(text: widget.defaultPeriod);

  @override
  void dispose() {
    _periodCtrl.dispose();
    super.dispose();
  }

  String? _validationError() {
    final period = _periodCtrl.text.trim();
    if (_employeeId == null || !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(period)) {
      return 'Chọn nhân sự và nhập kỳ hợp lệ dạng YYYY-MM.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final err = _validationError();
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
            'Phát hành bảng công tháng',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          const LucianInlineAlert(
            tone: LucianAlertTone.info,
            title: 'Điều kiện phát hành bảng công',
            message: 'Chỉ phát hành được cho các tháng đã kết thúc (định dạng YYYY-MM) và đã chốt công.',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.employees.isEmpty)
            const Text('Không có nhân sự nào có tài khoản đang hoạt động để phát hành bảng công.')
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _employeeId,
              decoration: const InputDecoration(labelText: 'Nhân sự nhận bảng công *'),
              items: [
                for (final e in widget.employees)
                  DropdownMenuItem(value: e.employeeId, child: Text('${e.fullName} (${e.employeeCode})')),
              ],
              onChanged: (v) => setState(() => _employeeId = v),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: 'Kỳ bảng công (YYYY-MM) *',
              controller: _periodCtrl,
              hint: '2026-11',
              errorText: err,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              label: 'Trượt để phát hành bảng công',
              confirmedLabel: 'Đang phát hành bảng công...',
              enabled: err == null,
              onConfirmed: () {
                if (_validationError() != null) return;
                Navigator.of(context).pop((employeeId: _employeeId!, period: _periodCtrl.text.trim()));
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SendAnnouncementSheet extends StatefulWidget {
  const _SendAnnouncementSheet();

  @override
  State<_SendAnnouncementSheet> createState() => _SendAnnouncementSheetState();
}

class _SendAnnouncementSheetState extends State<_SendAnnouncementSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _category = HrAnnouncementGuard.allowedCategories.first;
  final Set<String> _selectedRoles = {'teacher'};
  DateTime? _eventAt;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEventAt() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _eventAt ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eventAt ?? now.add(const Duration(hours: 2))),
    );
    if (time == null || !mounted) return;
    setState(() => _eventAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Vui lòng nhập tiêu đề và nội dung thông báo.');
      return;
    }
    if (_selectedRoles.isEmpty) {
      setState(() => _error = 'Vui lòng chọn ít nhất một nhóm vai trò nhận thông báo.');
      return;
    }
    if (HrAnnouncementGuard.requiresEventAt(_category) && (_eventAt == null || !_eventAt!.isAfter(DateTime.now()))) {
      setState(() => _error = 'Thông báo lịch họp/ca làm cần chọn thời điểm ở tương lai.');
      return;
    }
    Navigator.of(context).pop(
      InternalAnnouncementInput(
        category: _category,
        priority: HrAnnouncementGuard.allowedPriority,
        title: _titleCtrl.text.trim(),
        message: _messageCtrl.text.trim(),
        roles: _selectedRoles.toList(growable: false),
        location: _locationCtrl.text.trim(),
        eventAt: _eventAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final needsEvent = HrAnnouncementGuard.requiresEventAt(_category);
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
            'Gửi thông báo nội bộ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            LucianInlineAlert(tone: LucianAlertTone.danger, title: 'Thiếu thông tin', message: _error!),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Loại thông báo (Mức Bình thường) *'),
            items: [
              for (final cat in HrAnnouncementGuard.allowedCategories)
                DropdownMenuItem(value: cat, child: Text(HrAnnouncementGuard.categoryLabel(cat))),
            ],
            onChanged: (v) => setState(() => _category = v ?? 'general'),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tiêu đề *', controller: _titleCtrl, maxLength: 160),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Nội dung thông báo *', controller: _messageCtrl, maxLines: 3, maxLength: 2000),
          if (needsEvent) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: _pickEventAt,
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _eventAt == null ? 'Chọn thời điểm họp / ca làm *' : 'Thời điểm: ${Formatters.dateTime(_eventAt)}',
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: 'Địa điểm (tùy chọn)', controller: _locationCtrl),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text('Nhóm nhân sự nhận thông báo *', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final role in HrAnnouncementGuard.targetRoleOptions)
                FilterChip(
                  label: Text(HrHierarchyGuard.roleLabel(role)),
                  selected: _selectedRoles.contains(role),
                  onSelected: (sel) => setState(() => sel ? _selectedRoles.add(role) : _selectedRoles.remove(role)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(label: 'Gửi thông báo nội bộ', icon: Icons.send_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
