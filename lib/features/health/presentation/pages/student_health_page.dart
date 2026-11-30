import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../profile_requests/profile_requests_routes.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/student_health_bloc.dart';
import '../widgets/growth_chart_card.dart';

/// Màn hình sức khỏe của bé (`/parent/health`).
///
/// SECURITY: Dữ liệu chỉ tồn tại trong bộ nhớ; không hiển thị chẩn đoán tự động.
class StudentHealthPage extends StatelessWidget {
  const StudentHealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<StudentHealthBloc>();
        if (selectedId != null) bloc.add(StudentHealthRequested(selectedId));
        return bloc;
      },
      child: const StudentHealthView(),
    );
  }
}

/// Nội dung màn hình sức khỏe (tách riêng để thuận tiện widget test).
class StudentHealthView extends StatelessWidget {
  const StudentHealthView({super.key});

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
        appBar: AppBar(title: Text(l10n.healthTitle)),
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
                      return AppEmptyState(title: l10n.healthNoChildSelected, icon: Icons.child_care_outlined);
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
                            await bloc.stream.firstWhere((s) => !s.status.isBusy);
                          },
                          builder: (context) => _HealthBody(detail: state.detail!, lastUpdated: state.lastUpdated),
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

class _HealthBody extends StatelessWidget {
  const _HealthBody({required this.detail, required this.lastUpdated});

  final StudentDetail detail;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final latest = detail.growthRecords.isEmpty ? null : detail.growthRecords.last;
    final heightText = latest?.heightCm != null ? l10n.healthCmValue(latest!.heightCm!.toStringAsFixed(1)) : '—';
    final weightText = latest?.weightKg != null ? l10n.healthKgValue(latest!.weightKg!.toStringAsFixed(1)) : '—';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.healthHeightLabel,
                value: heightText,
                icon: Icons.height_rounded,
                tone: StatusTone.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: StatTile(
                label: l10n.healthWeightLabel,
                value: weightText,
                icon: Icons.monitor_weight_outlined,
                tone: StatusTone.info,
              ),
            ),
          ],
        ),
        AppSectionHeader(title: l10n.healthGrowthSection),
        GrowthChartCard(records: detail.growthRecords),
        AppSectionHeader(title: l10n.healthAllergiesSection),
        AppCard(
          child: detail.allergies.isEmpty
              ? Text(
                  l10n.healthAllergiesEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final item in detail.allergies)
                      AppStatusChip(label: item, tone: StatusTone.warning, icon: Icons.warning_amber_rounded),
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.healthConditionsSection),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                icon: Icons.bloodtype_outlined,
                label: l10n.healthBloodTypeLabel,
                value: detail.bloodType.isEmpty ? l10n.healthBloodTypeUnknown : detail.bloodType,
              ),
              const Divider(height: AppSpacing.md),
              Text(
                detail.diseaseNote.isEmpty ? l10n.healthConditionsEmpty : detail.diseaseNote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: detail.diseaseNote.isEmpty ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthVaccinationsSection),
        AppCard(
          child: detail.vaccinations.isEmpty
              ? Text(
                  l10n.healthVaccinationsEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.vaccinations.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      _VaccinationRow(record: detail.vaccinations[i], locale: locale),
                    ],
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.healthEmergencySection),
        AppCard(
          child: detail.emergencyContactName.isEmpty && detail.emergencyContactPhone.isEmpty
              ? Text(
                  l10n.healthEmergencyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    if (detail.emergencyContactName.isNotEmpty)
                      InfoRow(
                        icon: Icons.contact_emergency_outlined,
                        label: l10n.healthEmergencyName,
                        value: detail.emergencyContactName,
                      ),
                    if (detail.emergencyContactPhone.isNotEmpty)
                      InfoRow(
                        icon: Icons.phone_outlined,
                        label: l10n.healthEmergencyPhone,
                        value: detail.emergencyContactPhone,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.healthRecordDisclaimer,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.healthRequestUpdateButton,
          icon: Icons.edit_note_rounded,
          onPressed: () => context.push(ProfileRequestsPaths.create),
        ),
      ],
    );
  }
}

class _VaccinationRow extends StatelessWidget {
  const _VaccinationRow({required this.record, required this.locale});

  final VaccinationRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.vaccines_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(record.name, style: theme.textTheme.titleSmall),
              if (record.date != null)
                Text(
                  Formatters.date(record.date, locale),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              if (record.note.isNotEmpty) Text(record.note, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
