import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/parent_pickup_bloc.dart';
import 'pickup_record_card.dart';

/// Nội dung danh sách người được phép đón + lịch đón (Hôm nay/Sắp tới & Lịch sử).
class ParentPickupSections extends StatelessWidget {
  const ParentPickupSections({
    super.key,
    required this.state,
    required this.onRequestChangePickers,
    required this.onDateChanged,
    required this.onPickDate,
    required this.onCancelPickup,
    required this.onRetry,
  });

  final ParentPickupState state;
  final VoidCallback onRequestChangePickers;
  final ValueChanged<String?> onDateChanged;
  final VoidCallback onPickDate;
  final ValueChanged<String> onCancelPickup;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final todayKey = state.todayKey.isNotEmpty ? state.todayKey : SchoolTime.todayKey();
    final todayDate = SchoolTime.parseDateKey(todayKey) ?? SchoolTime.now();
    final tomorrowKey = SchoolTime.dateKey(DateTime(todayDate.year, todayDate.month, todayDate.day + 1));
    final upcoming = state.upcomingRecords;
    final history = state.historyRecords;
    final customDate = state.selectedDate != null && state.selectedDate != todayKey && state.selectedDate != tomorrowKey
        ? SchoolTime.parseDateKey(state.selectedDate)
        : null;

    final hasUnknownCancel =
        state.cancelStatus == SubmitStatus.failure &&
        (state.cancelFailure is TimeoutFailure || state.cancelFailure is NetworkFailure);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        if (hasUnknownCancel) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: onRetry,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        AppSectionHeader(title: l10n.pickupsAuthorizedTitle),
        _AuthorizedPickersCard(
          pickers: state.authorizedPickers,
          failure: state.pickersFailure,
          onRetry: onRetry,
          onRequestChange: onRequestChangePickers,
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.pickupsSectionUpcoming,
                selected: state.selectedDate == null,
                onSelected: (_) => onDateChanged(null),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.commonToday,
                selected: state.selectedDate == todayKey,
                onSelected: (_) => onDateChanged(todayKey),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.pickupsTomorrow,
                selected: state.selectedDate == tomorrowKey,
                onSelected: (_) => onDateChanged(tomorrowKey),
              ),
              const SizedBox(width: AppSpacing.xs),
              ActionChip(
                avatar: const Icon(Icons.calendar_today_outlined, size: AppSizes.iconSm),
                label: Text(customDate == null ? l10n.pickupsPickDate : Formatters.date(customDate)),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onPressed: onPickDate,
              ),
            ],
          ),
        ),
        if (state.recordsFailure != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            color: context.semantic.dangerContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pickupsRecordsLoadError, style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xxs),
                AppErrorState(failure: state.recordsFailure!, compact: true, onRetry: onRetry),
              ],
            ),
          ),
        ],
        AppSectionHeader(title: state.selectedDate == null ? l10n.pickupsUpcomingSection : l10n.pickupsSectionUpcoming),
        if (upcoming.isEmpty)
          AppCard(
            child: Text(
              l10n.pickupsUpcomingEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final rec in upcoming) ...[
            PickupRecordCard(
              record: rec,
              cancelling: state.cancelStatus == SubmitStatus.submitting && state.cancellingId == rec.id,
              onCancel: () => onCancelPickup(rec.id),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        AppSectionHeader(title: l10n.pickupsSectionHistory),
        if (history.isEmpty)
          AppCard(
            child: Text(
              l10n.pickupsHistoryEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final rec in history) ...[PickupRecordCard(record: rec), const SizedBox(height: AppSpacing.xs)],
      ],
    );
  }
}

class _AuthorizedPickersCard extends StatelessWidget {
  const _AuthorizedPickersCard({
    required this.pickers,
    required this.failure,
    required this.onRetry,
    required this.onRequestChange,
  });

  final List<AuthorizedPicker> pickers;
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback onRequestChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: AppPatternOverlay(
        patternAsset: HoaNangKitAssets.patternCloud,
        opacity: 0.14,
        scale: 3.6,
        child: Padding(
          padding: AppSpacing.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (failure != null)
                AppErrorState(failure: failure!, compact: true, onRetry: onRetry)
              else if (pickers.isEmpty)
                Text(
                  l10n.pickupsAuthorizedEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              else
                for (var i = 0; i < pickers.length; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.md),
                  _AuthorizedPickerRow(picker: pickers[i], locale: locale),
                ],
              const Divider(height: AppSpacing.lg),
              Text(
                l10n.pickupsAuthorizedGuide,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.pickupsRequestChangePickers,
                icon: Icons.edit_note_rounded,
                variant: AppButtonVariant.tonal,
                onPressed: onRequestChange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthorizedPickerRow extends StatelessWidget {
  const _AuthorizedPickerRow({required this.picker, required this.locale});

  final AuthorizedPicker picker;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final relation = PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(picker.relationship, 'vi'), locale);
    final vehicleParts = [
      if (picker.vehicleType.trim().isNotEmpty) formatPickerVehicleLabel(picker.vehicleType, locale),
      if (picker.vehiclePlate.trim().isNotEmpty) picker.vehiclePlate.trim(),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppAvatar(name: picker.fullName, photoUrl: picker.photoUrl, size: AppSizes.avatarSm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(picker.fullName, style: theme.textTheme.titleSmall),
                  AppStatusChip(
                    label: l10n.rdPickupSchoolVerified,
                    tone: StatusTone.success,
                    icon: Icons.verified_outlined,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                [if (relation.isNotEmpty) relation, if (picker.phone.isNotEmpty) picker.phone].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (vehicleParts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.pickupsVehicleInfo(vehicleParts.join(' - ')),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
