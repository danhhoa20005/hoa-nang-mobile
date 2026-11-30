import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_bloc.dart';

/// Mở bottom sheet xác minh danh tính trước khi bàn giao trẻ cho người đón.
///
/// SECURITY: nút xác nhận bị vô hiệu hóa cho tới khi giáo viên tích BẮT BUỘC
/// "Đã đối chiếu danh tính người đón" và thỏa các đối chiếu bắt buộc của lịch.
Future<TeacherHandoverRequest?> showHandoverVerificationSheet(BuildContext context, {required PickupRosterItem item}) {
  return showAppBottomSheet<TeacherHandoverRequest>(context, builder: (ctx) => _HandoverVerificationSheet(item: item));
}

class _HandoverVerificationSheet extends StatefulWidget {
  const _HandoverVerificationSheet({required this.item});

  final PickupRosterItem item;

  @override
  State<_HandoverVerificationSheet> createState() => _HandoverVerificationSheetState();
}

class _HandoverVerificationSheetState extends State<_HandoverVerificationSheet> {
  static const _scheduledSelection = '__scheduled__';

  late String? _selectedValue;
  bool _identityVerified = false;
  bool _photoCompared = false;
  bool _vehicleCompared = false;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item.hasActiveSchedule) {
      _selectedValue = _scheduledSelection;
    } else if (widget.item.pickerOptions.isNotEmpty) {
      _selectedValue = widget.item.pickerOptions.first.key;
    } else {
      _selectedValue = null;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _usingScheduled => _selectedValue == _scheduledSelection && widget.item.hasActiveSchedule;

  PickupOption? get _selectedOption {
    if (_usingScheduled || _selectedValue == null) return null;
    for (final opt in widget.item.pickerOptions) {
      if (opt.key == _selectedValue) return opt;
    }
    return null;
  }

  bool get _photoRequired => _usingScheduled && (widget.item.scheduledPickup?.picker.hasPhoto ?? false);
  bool get _vehicleRequired =>
      _usingScheduled && (widget.item.scheduledPickup?.picker.vehiclePlate.trim().isNotEmpty ?? false);

  bool get _canConfirm {
    if (!_identityVerified) return false;
    if (_selectedValue == null) return false;
    if (_photoRequired && !_photoCompared) return false;
    if (_vehicleRequired && !_vehicleCompared) return false;
    if (_noteController.text.trim().length > kPickupNoteMaxLength) return false;
    return true;
  }

  void _submit() {
    if (!_canConfirm) return;
    final scheduled = widget.item.scheduledPickup;
    final option = _selectedOption;
    final request = _usingScheduled && scheduled != null
        ? TeacherHandoverRequest(
            studentId: widget.item.studentId,
            studentName: widget.item.fullName,
            identityVerified: _identityVerified,
            scheduledPickupId: scheduled.id,
            pickerId: scheduled.picker.pickerId,
            confirmationNote: _noteController.text.trim(),
            photoCompared: _photoCompared,
            vehicleCompared: _vehicleCompared,
          )
        : TeacherHandoverRequest(
            studentId: widget.item.studentId,
            studentName: widget.item.fullName,
            identityVerified: _identityVerified,
            pickerId: option?.pickerId ?? '',
            pickerKey: option?.key ?? '',
            confirmationNote: _noteController.text.trim(),
            photoCompared: _photoCompared,
            vehicleCompared: _vehicleCompared,
          );
    Navigator.of(context).pop(request);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final scheduled = widget.item.scheduledPickup;
    final attendance = StatusPresentation.attendance(context, widget.item.attendanceStatus);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.pickupsHandoverSheetTitle, style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(widget.item.fullName, style: theme.textTheme.titleSmall),
                            attendance.chip(dense: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: AppSpacing.page,
                children: [
                  if (widget.item.isAbsent) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.input),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: semantic.warning),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.pickupsAbsentWarningBanner,
                              style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  RadioGroup<String>(
                    groupValue: _selectedValue,
                    onChanged: (value) => setState(() => _selectedValue = value),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.item.hasActiveSchedule && scheduled != null) ...[
                          Text(l10n.pickupsScheduledOptionLabel, style: theme.textTheme.labelLarge),
                          const SizedBox(height: AppSpacing.xs),
                          _PickerOptionCard(
                            value: _scheduledSelection,
                            selected: _usingScheduled,
                            title: scheduled.picker.fullName,
                            subtitle: [
                              if (scheduled.picker.relationship.isNotEmpty) scheduled.picker.relationship,
                              if (scheduled.picker.phone.isNotEmpty) scheduled.picker.phone,
                              if (scheduled.expectedPickupTime.isNotEmpty) scheduled.expectedPickupTime,
                            ].join(' · '),
                            extra: scheduled.picker.hasVehicle
                                ? l10n.pickupsVehicleInfo(
                                    [
                                      scheduled.picker.vehicleType,
                                      scheduled.picker.vehiclePlate,
                                    ].where((e) => e.trim().isNotEmpty).join(' - '),
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Text(l10n.pickupsOtherPickersLabel, style: theme.textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.xs),
                        if (widget.item.pickerOptions.isEmpty)
                          Text(
                            l10n.pickupsNoPickerOptions,
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          )
                        else
                          for (final opt in widget.item.pickerOptions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: _PickerOptionCard(
                                value: opt.key,
                                selected: _selectedValue == opt.key,
                                title: opt.fullName,
                                subtitle: [
                                  if (opt.relationship.isNotEmpty) opt.relationship,
                                  if (opt.phone.isNotEmpty) opt.phone,
                                ].join(' · '),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _identityVerified,
                    onChanged: (v) => setState(() => _identityVerified = v ?? false),
                    title: Text(l10n.pickupsVerifyIdentityLabel, style: theme.textTheme.titleSmall),
                    subtitle: Text(l10n.pickupsVerifyIdentityHelp),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _photoCompared,
                    onChanged: (v) => setState(() => _photoCompared = v ?? false),
                    title: Text(l10n.pickupsPhotoComparedLabel),
                    subtitle: _photoRequired ? Text(l10n.pickupsRequiredByProfile) : null,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _vehicleCompared,
                    onChanged: (v) => setState(() => _vehicleCompared = v ?? false),
                    title: Text(l10n.pickupsVehicleComparedLabel),
                    subtitle: _vehicleRequired ? Text(l10n.pickupsRequiredByProfile) : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: l10n.commonNote,
                    hint: l10n.pickupsNoteHint,
                    controller: _noteController,
                    maxLines: 2,
                    maxLength: kPickupNoteMaxLength,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: AppButton(
                label: l10n.pickupsConfirmHandoverButton,
                icon: Icons.verified_outlined,
                onPressed: _canConfirm ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerOptionCard extends StatelessWidget {
  const _PickerOptionCard({
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    this.extra,
  });

  final String value;
  final bool selected;
  final String title;
  final String subtitle;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.4) : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.input,
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: RadioListTile<String>(
        value: value,
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [if (subtitle.isNotEmpty) Text(subtitle), if (extra != null) Text(extra!)],
        ),
      ),
    );
  }
}
