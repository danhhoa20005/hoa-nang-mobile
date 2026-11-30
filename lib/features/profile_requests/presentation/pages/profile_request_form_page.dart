import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/profile_change_request.dart';
import '../bloc/profile_request_form_bloc.dart';
import '../widgets/pickers_editor_section.dart';

/// Màn hình gửi yêu cầu cập nhật hồ sơ (`/parent/profile-requests/new`).
class ProfileRequestFormPage extends StatelessWidget {
  const ProfileRequestFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final studentId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ProfileRequestFormBloc>();
        if (studentId != null) bloc.add(ProfileRequestFormStarted(studentId));
        return bloc;
      },
      child: const ProfileRequestFormView(),
    );
  }
}

/// Nội dung biểu mẫu cập nhật hồ sơ (tách riêng cho widget test).
class ProfileRequestFormView extends StatefulWidget {
  const ProfileRequestFormView({super.key});

  @override
  State<ProfileRequestFormView> createState() => _ProfileRequestFormViewState();
}

class _ProfileRequestFormViewState extends State<ProfileRequestFormView> {
  final _address = TextEditingController();
  final _allergies = TextEditingController();
  final _disease = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  String _bloodType = '';
  List<EditablePickerInput> _pickers = const [];
  String? _hydratedForStudentId;

  @override
  void dispose() {
    _address.dispose();
    _allergies.dispose();
    _disease.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  void _applyBaseline(StudentDetail detail) {
    if (_hydratedForStudentId == detail.summary.id) return;
    _hydratedForStudentId = detail.summary.id;
    _address.text = detail.address;
    _allergies.text = detail.allergies.join(', ');
    _disease.text = detail.diseaseNote;
    _emergencyName.text = detail.emergencyContactName;
    _emergencyPhone.text = detail.emergencyContactPhone;
    final blood = detail.bloodType.trim().toUpperCase();
    setState(() {
      _bloodType = ProfileChangeWhitelist.validBloodTypes.contains(blood) ? blood : '';
      _pickers = detail.authorizedPickers
          .map((p) => EditablePickerInput(fullName: p.fullName, phone: p.phone, relationship: p.relationship))
          .toList(growable: false);
    });
  }

  String _submitError(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'NO_CHANGES') => l10n.profileReqNoChangesError,
      ValidationFailure(code: 'INVALID_PICKERS') => l10n.profileReqInvalidPickerError,
      _ => failureMessage(l10n, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId != null,
          listener: (context, state) {
            final id = state.selectedId;
            if (id != null) {
              _hydratedForStudentId = null;
              context.read<ProfileRequestFormBloc>().add(ProfileRequestFormStarted(id));
            }
          },
        ),
        BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
          listenWhen: (a, b) => b.baseline != null && a.baseline != b.baseline,
          listener: (_, state) => _applyBaseline(state.baseline!),
        ),
        BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (context, state) {
            if (state.submitStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileReqSubmitSuccess)));
              context.pop(true);
            } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(_submitError(context, state.submitFailure!))));
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.profileReqCreateTitle)),
        body: SafeArea(
          child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
            buildWhen: (a, b) => a.selectedId != b.selectedId,
            builder: (context, childState) {
              final studentId = childState.selectedId;
              if (studentId == null) {
                return AppEmptyState(title: l10n.healthNoChildSelected, icon: Icons.edit_note_outlined);
              }
              return BlocBuilder<ProfileRequestFormBloc, ProfileRequestFormState>(
                builder: (context, state) {
                  if (state.baseline != null && _hydratedForStudentId != state.baseline!.summary.id) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && state.baseline != null) _applyBaseline(state.baseline!);
                    });
                  }
                  if (state.prefillStatus == LoadStatus.loading && state.baseline == null) {
                    return const Padding(padding: AppSpacing.page, child: AppSkeleton());
                  }
                  final busy = state.submitStatus == SubmitStatus.submitting;
                  return ListView(
                    padding: AppSpacing.page,
                    children: [
                      const ChildSwitcher(),
                      const SizedBox(height: AppSpacing.sm),
                      if (state.prefillStatus == LoadStatus.failure)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AppCard(
                            color: theme.colorScheme.secondaryContainer,
                            child: Text(l10n.profileReqPrefillWarning, style: theme.textTheme.bodySmall),
                          ),
                        ),
                      Text(
                        l10n.profileReqFormIntro,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(label: l10n.profileReqAddress, controller: _address, enabled: !busy, maxLines: 2),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<String>(
                        initialValue: _bloodType,
                        decoration: InputDecoration(labelText: l10n.profileReqBloodType),
                        items: [
                          for (final bt in ProfileChangeWhitelist.validBloodTypes)
                            DropdownMenuItem(value: bt, child: Text(bt.isEmpty ? l10n.profileReqBloodTypeUnset : bt)),
                        ],
                        onChanged: busy ? null : (v) => setState(() => _bloodType = v ?? ''),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.profileReqAllergies,
                        hint: l10n.profileReqAllergiesHint,
                        controller: _allergies,
                        enabled: !busy,
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.profileReqDisease,
                        hint: l10n.profileReqDiseaseHint,
                        controller: _disease,
                        enabled: !busy,
                        maxLines: 2,
                      ),
                      AppSectionHeader(title: l10n.profileReqEmergencySection),
                      AppTextField(
                        label: l10n.profileReqEmergencyName,
                        controller: _emergencyName,
                        enabled: !busy,
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.profileReqEmergencyPhone,
                        controller: _emergencyPhone,
                        enabled: !busy,
                        keyboardType: TextInputType.phone,
                      ),
                      AppSectionHeader(title: l10n.profileReqPickersSection),
                      PickersEditorSection(
                        pickers: _pickers,
                        enabled: !busy,
                        onChanged: (updated) => setState(() => _pickers = updated),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.profileReqSubmit,
                        icon: Icons.send_outlined,
                        loading: busy,
                        onPressed: () => context.read<ProfileRequestFormBloc>().add(
                          ProfileRequestFormSubmitted(
                            studentId: studentId,
                            input: ProfileChangeFormInput(
                              address: _address.text,
                              bloodType: _bloodType,
                              allergiesRaw: _allergies.text,
                              diseaseNote: _disease.text,
                              emergencyName: _emergencyName.text,
                              emergencyPhone: _emergencyPhone.text,
                              authorizedPickers: _pickers,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
