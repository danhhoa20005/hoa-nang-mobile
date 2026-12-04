import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_confirm_pickup_sheet.dart';
import 'guard_direct_handover_sheet.dart';
import 'guard_picker_photo_card.dart';

/// **G03 — Chi tiết đón trẻ**: mở trước bước xác nhận bàn giao (**G04**) khi chạm vào
/// bất kỳ thẻ học sinh hoặc lịch đón đăng ký trước nào tại **G02**.
///
/// SECURITY:
/// - Luôn hiển thị biểu ngữ cảnh báo đăng ký người đón chưa phải xác minh.
/// - Nút hành động chính mở [showGuardConfirmPickupSheet] hoặc [showGuardDirectHandoverSheet]
///   (**G04**), tuyệt đối không bàn giao trực tiếp bỏ qua bước đối chiếu.
Future<void> showGuardPickupDetailSheet(
  BuildContext context, {
  required GuardGatePickupBloc bloc,
  GuardPickupRosterItem? item,
  GuardPickupRecord? scheduledRecord,
  bool busy = false,
}) {
  assert(item != null || scheduledRecord != null, 'Either item or scheduledRecord must be provided for G03');
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _GuardPickupDetailBody(
      hostContext: context,
      bloc: bloc,
      item: item,
      scheduledRecord: scheduledRecord ?? item?.scheduledPickup,
      busy: busy,
    ),
  );
}

class _GuardPickupDetailBody extends StatelessWidget {
  const _GuardPickupDetailBody({
    required this.hostContext,
    required this.bloc,
    required this.item,
    required this.scheduledRecord,
    required this.busy,
  });

  final BuildContext hostContext;
  final GuardGatePickupBloc bloc;
  final GuardPickupRosterItem? item;
  final GuardPickupRecord? scheduledRecord;
  final bool busy;

  String get _studentName => item?.fullName ?? scheduledRecord?.studentName ?? '';
  String get _studentCode => item?.studentCode ?? '';
  String get _className => (item?.className.isNotEmpty ?? false) ? item!.className : (scheduledRecord?.className ?? '');
  bool get _isDeparted => (item?.departed ?? false) || (scheduledRecord?.isConfirmed ?? false);
  bool get _isAbsent => (item?.isAbsent ?? false) || (scheduledRecord?.isStudentAbsent ?? false);
  bool get _hasScheduled => scheduledRecord != null && scheduledRecord!.isScheduled && !_isDeparted;

  (String, StatusTone, IconData) _statusMeta(BuildContext context) {
    final l10n = context.l10n;
    if (_isDeparted) return (l10n.statusConfirmed, StatusTone.success, Icons.check_circle_outline_rounded);
    if (_hasScheduled) return (l10n.statusScheduled, StatusTone.info, Icons.event_available_rounded);
    if (_isAbsent) return (l10n.guardStatusAbsent, StatusTone.neutral, Icons.person_off_outlined);
    return (l10n.guardStatusWaitingPickup, StatusTone.warning, Icons.schedule_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone, statusIcon) = _statusMeta(context);
    final pickerOptions = item?.pickerOptions ?? const <GuardPickerOption>[];
    final scheduled = scheduledRecord;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCardHeader(
            title: Text(_studentName, style: theme.textTheme.titleLarge),
            subtitle: Text(
              [if (_studentCode.isNotEmpty) _studentCode, if (_className.isNotEmpty) _className].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, icon: statusIcon),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppNoticeBanner(
            tone: StatusTone.warning,
            icon: Icons.verified_user_outlined,
            title: l10n.guardPickupSafetyAlertTitle,
            message: l10n.guardPickupSafetyAlertMsg,
          ),
          if (scheduled != null) ...[
            AppSectionHeader(title: l10n.guardScheduledPickupSection, topPadding: AppSpacing.md),
            _ScheduledPickupDetailCard(record: scheduled),
          ],
          if (pickerOptions.isNotEmpty) ...[
            AppSectionHeader(
              title: l10n.guardRegisteredPickersSection(pickerOptions.length),
              topPadding: AppSpacing.md,
            ),
            for (final opt in pickerOptions) ...[
              _RegisteredPickerOptionCard(option: opt),
              const SizedBox(height: AppSpacing.xs),
            ],
          ] else if (scheduled == null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(child: Text(l10n.guardNoRegisteredPickersMsg)),
          ],
          if (_isDeparted && item != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Text(
                l10n.guardHandedOverToLine(
                  item!.departedPickerName.isEmpty ? l10n.guardParentFallback : item!.departedPickerName,
                  item!.departedAt == null ? '' : l10n.guardAtTimeSuffix(Formatters.time(item!.departedAt)),
                  item!.departedConfirmedBy.isEmpty ? '' : l10n.guardConfirmedBySuffix(item!.departedConfirmedBy),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          if (!_isDeparted) ...[
            const SizedBox(height: AppSpacing.md),
            if (_hasScheduled) ...[
              AppButton(
                label: l10n.guardProceedVerifyHandoverBtn,
                icon: Icons.verified_user_rounded,
                loading: busy,
                onPressed: busy
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        if (!hostContext.mounted) return;
                        showGuardConfirmPickupSheet(
                          hostContext,
                          bloc: bloc,
                          record: scheduled!,
                          isStudentAbsent: _isAbsent,
                        );
                      },
              ),
              if (item != null) ...[
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.guardDirectHandoverOtherPickerBtn,
                  icon: Icons.how_to_reg_rounded,
                  variant: AppButtonVariant.outlined,
                  loading: busy,
                  onPressed: busy
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          if (!hostContext.mounted) return;
                          showGuardDirectHandoverSheet(hostContext, bloc: bloc, item: item!);
                        },
                ),
              ],
            ] else if (item != null)
              AppButton(
                label: l10n.guardProceedDirectHandoverBtn,
                icon: Icons.how_to_reg_rounded,
                loading: busy,
                onPressed: busy
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        if (!hostContext.mounted) return;
                        showGuardDirectHandoverSheet(hostContext, bloc: bloc, item: item!);
                      },
              ),
          ],
        ],
      ),
    );
  }
}

class _ScheduledPickupDetailCard extends StatelessWidget {
  const _ScheduledPickupDetailCard({required this.record});

  final GuardPickupRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picker = record.picker;
    final vehicleInfo =
        '${picker.vehicleType.isEmpty ? l10n.guardPersonalVehicleFallback : picker.vehicleType}'
        '${picker.vehiclePlate.isEmpty ? '' : ' · ${picker.vehiclePlate}'}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(picker.fullName, style: theme.textTheme.titleSmall),
              if (picker.relationship.isNotEmpty)
                AppStatusChip(label: picker.relationship, tone: StatusTone.info, dense: true),
              AppStatusChip(
                label: record.isOtp ? l10n.guardOtpProxyChip : l10n.guardAuthorizedRegisteredChip,
                tone: record.isOtp ? StatusTone.warning : StatusTone.primary,
                icon: record.isOtp ? Icons.pin_outlined : Icons.verified_outlined,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (record.expectedPickupTime.isNotEmpty)
            Text(l10n.guardExpectedPickupTimeLine(record.expectedPickupTime), style: theme.textTheme.bodySmall),
          if (picker.phone.isNotEmpty) Text(l10n.guardPhoneFullPrefix(picker.phone), style: theme.textTheme.bodySmall),
          if (picker.identityCardLast4.isNotEmpty)
            Text(l10n.guardIdLast4ParensPrefix(picker.identityCardLast4), style: theme.textTheme.bodySmall),
          if (picker.vehiclePlate.isNotEmpty || picker.vehicleType.isNotEmpty)
            Text(l10n.guardVehicleInfoLine(vehicleInfo), style: theme.textTheme.bodySmall),
          if (record.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.guardParentNotePrefix(record.note),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (picker.requiresPhotoComparison) ...[
            const SizedBox(height: AppSpacing.sm),
            GuardPickerPhotoCard(photoUrl: picker.photoUrl, pickerName: picker.fullName),
          ],
        ],
      ),
    );
  }
}

class _RegisteredPickerOptionCard extends StatelessWidget {
  const _RegisteredPickerOptionCard({required this.option});

  final GuardPickerOption option;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final vehicleInfo =
        '${option.vehicleType.isEmpty ? l10n.guardPersonalVehicleFallback : option.vehicleType}'
        '${option.vehiclePlate.isEmpty ? '' : ' · ${option.vehiclePlate}'}';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: AppRadius.card,
        border: Border.all(color: context.tactile.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(option.fullName, style: theme.textTheme.titleSmall),
              if (option.relationship.isNotEmpty)
                AppStatusChip(label: option.relationship, tone: StatusTone.neutral, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          if (option.phone.isNotEmpty) Text(l10n.guardPhonePrefix(option.phone), style: theme.textTheme.bodySmall),
          if (option.vehicleType.isNotEmpty || option.vehiclePlate.isNotEmpty)
            Text(l10n.guardVehicleInfoLine(vehicleInfo), style: theme.textTheme.bodySmall),
          if (option.requiresPhotoComparison) ...[
            const SizedBox(height: AppSpacing.xs),
            GuardPickerPhotoCard(photoUrl: option.photoUrl, pickerName: option.fullName),
          ],
        ],
      ),
    );
  }
}
