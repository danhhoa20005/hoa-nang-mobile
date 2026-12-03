import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';

/// Định dạng khoảng giờ ngủ hợp lệ thành `"HH:mm – HH:mm (X giờ Y phút)"`.
///
/// Trả `null` khi giờ thức dậy không lớn hơn giờ bắt đầu ngủ (`end <= start`).
String? formatSleepDuration(TimeOfDay start, TimeOfDay end) {
  final startMinutes = start.hour * 60 + start.minute;
  final endMinutes = end.hour * 60 + end.minute;
  final diff = endMinutes - startMinutes;
  if (diff <= 0) return null;
  final hours = diff ~/ 60;
  final mins = diff % 60;
  return '${_hhmm(start)} – ${_hhmm(end)} ($hours giờ $mins phút)';
}

String _hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Mở bottom sheet chọn giờ bắt đầu ngủ & giờ thức dậy (T17).
///
/// Không bao giờ tự điền sẵn giờ giả; chỉ trả chuỗi đã định dạng khi người dùng
/// chọn cả 2 mốc thời gian và `end > start`.
Future<String?> showSleepTimeRangeSheet(BuildContext context) {
  return showLucianBottomSheet<String>(context, expandable: false, builder: (_) => const _SleepTimeRangeSheet());
}

class _SleepTimeRangeSheet extends StatefulWidget {
  const _SleepTimeRangeSheet();

  @override
  State<_SleepTimeRangeSheet> createState() => _SleepTimeRangeSheetState();
}

class _SleepTimeRangeSheetState extends State<_SleepTimeRangeSheet> {
  TimeOfDay? _start;
  TimeOfDay? _end;
  String? _error;

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _start ?? const TimeOfDay(hour: 12, minute: 0),
      helpText: 'Chọn giờ bắt đầu ngủ',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      _validate();
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _end ?? const TimeOfDay(hour: 14, minute: 0),
      helpText: 'Chọn giờ thức dậy',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _end = picked;
      _validate();
    });
  }

  void _validate() {
    if (_start == null || _end == null) {
      _error = null;
      return;
    }
    _error = formatSleepDuration(_start!, _end!) == null ? 'Giờ thức dậy phải sau giờ bắt đầu ngủ' : null;
  }

  void _apply() {
    if (_start == null || _end == null) {
      setState(() => _error = 'Vui lòng chọn cả giờ bắt đầu và giờ thức dậy');
      return;
    }
    final formatted = formatSleepDuration(_start!, _end!);
    if (formatted == null) {
      setState(() => _error = 'Giờ thức dậy phải sau giờ bắt đầu ngủ');
      return;
    }
    Navigator.of(context).pop(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = (_start != null && _end != null) ? formatSleepDuration(_start!, _end!) : null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Chọn giờ ngủ trưa', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Chọn giờ bắt đầu và giờ thức dậy thực tế để chèn vào mục Giấc ngủ.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _TimeSlotTile(
                    label: 'Bắt đầu ngủ',
                    value: _start == null ? 'Chưa chọn' : _hhmm(_start!),
                    icon: Icons.bedtime_outlined,
                    onTap: _pickStart,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _TimeSlotTile(
                    label: 'Thức dậy',
                    value: _end == null ? 'Chưa chọn' : _hhmm(_end!),
                    icon: Icons.wb_sunny_outlined,
                    onTap: _pickEnd,
                  ),
                ),
              ],
            ),
            if (formatted != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: AppRadius.input,
                ),
                child: Text(
                  formatted,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Hủy',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(label: 'Chèn giờ ngủ', icon: Icons.check_rounded, onPressed: _apply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSlotTile extends StatelessWidget {
  const _TimeSlotTile({required this.label, required this.value, required this.icon, required this.onTap});

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
