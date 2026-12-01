import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/profile_change_request.dart';
import 'allergies_editor_section.dart';
import 'pickers_editor_section.dart';

/// Nội dung các trường nhập liệu của biểu mẫu yêu cầu cập nhật hồ sơ.
class ProfileRequestFormFields extends StatelessWidget {
  const ProfileRequestFormFields({
    super.key,
    required this.studentId,
    required this.prefillStatus,
    required this.baseline,
    required this.busy,
    required this.addressController,
    required this.healthInsuranceController,
    required this.allergiesController,
    required this.diseaseController,
    required this.emergencyNameController,
    required this.emergencyPhoneController,
    required this.emergencyRelationController,
    required this.bloodType,
    required this.allergyItems,
    required this.pickers,
    required this.onBloodTypeChanged,
    required this.onAllergiesChanged,
    required this.onPickersChanged,
    required this.onSubmit,
  });

  final String studentId;
  final LoadStatus prefillStatus;
  final StudentDetail? baseline;
  final bool busy;
  final TextEditingController addressController;
  final TextEditingController healthInsuranceController;
  final TextEditingController allergiesController;
  final TextEditingController diseaseController;
  final TextEditingController emergencyNameController;
  final TextEditingController emergencyPhoneController;
  final TextEditingController emergencyRelationController;
  final String bloodType;
  final List<StudentAllergyItem> allergyItems;
  final List<EditablePickerInput> pickers;
  final ValueChanged<String> onBloodTypeChanged;
  final ValueChanged<List<StudentAllergyItem>> onAllergiesChanged;
  final ValueChanged<List<EditablePickerInput>> onPickersChanged;
  final VoidCallback onSubmit;

  String? _preservedDiseaseHelper() {
    final info = baseline?.diseaseInfo;
    if (info == null) return null;
    final preserved = [info.description.trim(), info.medication.trim()].where((s) => s.isNotEmpty).join(' · ');
    return preserved.isEmpty ? null : preserved;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: AppSpacing.page,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ChildSwitcher(),
              const SizedBox(height: AppSpacing.sm),
              if (prefillStatus == LoadStatus.failure)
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
              AppTextField(label: l10n.profileReqAddress, controller: addressController, enabled: !busy, maxLines: 2),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                key: ValueKey('blood-$studentId-$bloodType'),
                initialValue: bloodType,
                decoration: InputDecoration(labelText: l10n.profileReqBloodType),
                items: [
                  for (final bt in ProfileChangeWhitelist.validBloodTypes)
                    DropdownMenuItem(value: bt, child: Text(bt.isEmpty ? l10n.profileReqBloodTypeUnset : bt)),
                ],
                onChanged: busy ? null : (v) => onBloodTypeChanged(v ?? ''),
              ),
              const SizedBox(height: AppSpacing.sm),
              AllergiesEditorSection(
                items: allergyItems,
                pendingController: allergiesController,
                enabled: !busy,
                baselineItems: baseline?.resolvedAllergyItems ?? const [],
                onChanged: onAllergiesChanged,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.profileReqDisease,
                hint: l10n.profileReqDiseaseHint,
                helperText: _preservedDiseaseHelper(),
                controller: diseaseController,
                enabled: !busy,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.profileReqFieldHealthInsuranceCode,
                controller: healthInsuranceController,
                enabled: !busy,
                textCapitalization: TextCapitalization.characters,
              ),
              AppSectionHeader(title: l10n.profileReqEmergencySection),
              AppTextField(
                label: l10n.profileReqEmergencyName,
                controller: emergencyNameController,
                enabled: !busy,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.profileReqEmergencyPhone,
                controller: emergencyPhoneController,
                enabled: !busy,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.profileReqPickerRelation,
                controller: emergencyRelationController,
                enabled: !busy,
              ),
              AppSectionHeader(title: l10n.profileReqPickersSection),
              PickersEditorSection(pickers: pickers, enabled: !busy, onChanged: onPickersChanged),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: l10n.profileReqSubmit, icon: Icons.send_outlined, loading: busy, onPressed: onSubmit),
            ],
          ),
        ),
      ),
    );
  }
}
