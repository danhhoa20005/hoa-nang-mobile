import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/student_health_bloc.dart';

/// Màn hình hồ sơ học sinh (`/parent/profile`).
class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<StudentHealthBloc>();
        if (selectedId != null) bloc.add(StudentHealthRequested(selectedId));
        return bloc;
      },
      child: const StudentProfileView(),
    );
  }
}

/// Nội dung hồ sơ học sinh (tách riêng để widget test inject MockBloc).
class StudentProfileView extends StatelessWidget {
  const StudentProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId != null,
          listener: (context, state) {
            final id = state.selectedId;
            if (id != null) context.read<StudentHealthBloc>().add(StudentHealthRequested(id));
          },
        ),
        BlocListener<StudentHealthBloc, StudentHealthState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.healthProfileTitle)),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                child: ChildSwitcher(),
              ),
              Expanded(
                child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                  buildWhen: (a, b) => a.selectedId != b.selectedId || a.status != b.status,
                  builder: (context, childState) {
                    final studentId = childState.selectedId;
                    if (studentId == null) {
                      return AppEmptyState(title: l10n.healthNoChildSelected, icon: Icons.badge_outlined);
                    }
                    return BlocBuilder<StudentHealthBloc, StudentHealthState>(
                      builder: (context, state) {
                        return AsyncContent(
                          status: state.status,
                          failure: state.failure,
                          lastUpdated: state.lastUpdated,
                          onRetry: () => context.read<StudentHealthBloc>().add(StudentHealthRequested(studentId)),
                          onRefresh: () async {
                            final bloc = context.read<StudentHealthBloc>();
                            bloc.add(StudentHealthRefreshed(studentId));
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (context) => _ProfileBody(detail: state.detail!, lastUpdated: state.lastUpdated),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.detail, required this.lastUpdated});

  final StudentDetail detail;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final summary = detail.summary;
    final genderText = _genderLabel(context, summary.gender);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        AppCard(
          child: Row(
            children: [
              AppAvatar(name: summary.fullName, size: AppSizes.avatarLg),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(summary.fullName, style: theme.textTheme.titleMedium),
                    if (summary.className.isNotEmpty)
                      Text(
                        summary.className,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    if (summary.studentCode.isNotEmpty)
                      Text(
                        '${l10n.healthStudentCode}: ${summary.studentCode}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthInfoSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.badge_outlined,
                label: l10n.healthStudentCode,
                value: summary.studentCode.isEmpty ? l10n.commonNotAvailable : summary.studentCode,
              ),
              InfoRow(icon: Icons.person_outline, label: l10n.healthFullName, value: summary.fullName),
              InfoRow(
                icon: Icons.cake_outlined,
                label: l10n.healthBirthDate,
                value: Formatters.date(summary.birthDate, locale),
              ),
              InfoRow(icon: Icons.wc_outlined, label: l10n.healthGender, value: genderText),
              InfoRow(
                icon: Icons.class_outlined,
                label: l10n.healthClassName,
                value: summary.className.isEmpty ? l10n.commonNotAvailable : summary.className,
              ),
              InfoRow(
                icon: Icons.home_outlined,
                label: l10n.healthAddress,
                value: detail.address.isEmpty ? l10n.commonNotAvailable : detail.address,
              ),
              if (detail.healthInsuranceCode.isNotEmpty)
                InfoRow(
                  icon: Icons.health_and_safety_outlined,
                  label: l10n.profileReqFieldHealthInsuranceCode,
                  value: PrivacyMask.code(detail.healthInsuranceCode, revealed: false),
                ),
              if (detail.ethnicity.isNotEmpty)
                InfoRow(
                  icon: Icons.diversity_3_outlined,
                  label: l10n.profileReqFieldEthnicity,
                  value: PreschoolEnums.ethnicityLabel(detail.ethnicity, locale),
                ),
              if (detail.birthPlace.isNotEmpty)
                InfoRow(
                  icon: Icons.location_city_outlined,
                  label: l10n.profileReqFieldBirthPlace,
                  value: detail.birthPlace,
                ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthPickersSection),
        AppCard(
          child: detail.authorizedPickers.isEmpty
              ? Text(
                  l10n.healthPickersEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.authorizedPickers.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      _PickerRow(picker: detail.authorizedPickers[i]),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.healthProfileRequestUpdateButton,
          icon: Icons.edit_note_rounded,
          onPressed: () => context.push(ProfileRequestsPaths.create),
        ),
      ],
    );
  }

  String _genderLabel(BuildContext context, String raw) {
    final l10n = context.l10n;
    return switch (raw.trim().toLowerCase()) {
      '' => l10n.commonNotAvailable,
      'male' || 'm' || 'nam' => l10n.healthGenderMale,
      'female' || 'f' || 'nữ' || 'nu' => l10n.healthGenderFemale,
      'other' || 'khác' || 'khac' => l10n.healthGenderOther,
      _ => l10n.healthGenderOther,
    };
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.picker});

  final AuthorizedPicker picker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final details = [
      if (picker.relationship.isNotEmpty) PreschoolEnums.pickerRelationLabel(picker.relationship, locale),
      if (picker.phone.isNotEmpty) picker.phone,
    ].join(' · ');
    final vehicle = [
      if (picker.vehicleType.isNotEmpty) PreschoolEnums.vehicleTypeLabel(picker.vehicleType, locale),
      if (picker.vehiclePlate.isNotEmpty) picker.vehiclePlate,
    ].join(' · ');
    return Row(
      children: [
        AppAvatar(name: picker.fullName, size: AppSizes.avatarSm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(picker.fullName, style: theme.textTheme.titleSmall),
              if (details.isNotEmpty)
                Text(details, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (vehicle.isNotEmpty)
                Text(vehicle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}
