import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet ghi nhận kiểm thực 3 bước (`PUT /nutrition/safety/:mealType/steps/:step`).
Future<void> showChefSafetyStepSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenMealSlot mealType,
  required int step,
  KitchenFoodInspection? existing,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _SafetyStepBody(bloc: bloc, mealType: mealType, step: step, existing: existing),
  );
}

class _SafetyStepBody extends StatefulWidget {
  const _SafetyStepBody({required this.bloc, required this.mealType, required this.step, this.existing});

  final ChefSafetyInventoryBloc bloc;
  final KitchenMealSlot mealType;
  final int step;
  final KitchenFoodInspection? existing;

  @override
  State<_SafetyStepBody> createState() => _SafetyStepBodyState();
}

class _SafetyStepBodyState extends State<_SafetyStepBody> {
  late final Map<String, bool> _checks = _initialChecks();
  late final TextEditingController _noteCtrl = TextEditingController(text: _initialNote());
  String? _noteError;

  Map<String, bool> _initialChecks() {
    final ex = widget.existing;
    return switch (widget.step) {
      1 => {
        'sourceVerified': ex?.step1?.sourceVerified ?? true,
        'packagingPassed': ex?.step1?.packagingPassed ?? true,
        'sensoryPassed': ex?.step1?.sensoryPassed ?? true,
      },
      2 => {
        'kitchenHygiene': ex?.step2?.kitchenHygiene ?? true,
        'equipmentHygiene': ex?.step2?.equipmentHygiene ?? true,
        'staffHygiene': ex?.step2?.staffHygiene ?? true,
        'rawCookedSeparated': ex?.step2?.rawCookedSeparated ?? true,
        'cookingVerified': ex?.step2?.cookingVerified ?? true,
      },
      _ => {'sensoryPassed': ex?.step3?.sensoryPassed ?? true, 'utensilsHygiene': ex?.step3?.utensilsHygiene ?? true},
    };
  }

  String _initialNote() => switch (widget.step) {
    1 => widget.existing?.step1?.note ?? '',
    2 => widget.existing?.step2?.note ?? '',
    _ => widget.existing?.step3?.note ?? '',
  };

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  static List<(String, String)> _fieldsForStep(AppLocalizations l10n, int step) => switch (step) {
    1 => [
      ('sourceVerified', l10n.kitchCheckS1Source),
      ('packagingPassed', l10n.kitchCheckS1Packaging),
      ('sensoryPassed', l10n.kitchCheckS1Sensory),
    ],
    2 => [
      ('kitchenHygiene', l10n.kitchCheckS2Kitchen),
      ('equipmentHygiene', l10n.kitchCheckS2Equipment),
      ('staffHygiene', l10n.kitchCheckS2Staff),
      ('rawCookedSeparated', l10n.kitchCheckS2Separated),
      ('cookingVerified', l10n.kitchCheckS2Cooking),
    ],
    _ => [('sensoryPassed', l10n.kitchCheckS3Sensory), ('utensilsHygiene', l10n.kitchCheckS3Utensils)],
  };

  static String _stepTitle(AppLocalizations l10n, int step) => switch (step) {
    1 => l10n.kitchStep1FullTitle,
    2 => l10n.kitchStep2FullTitle,
    _ => l10n.kitchStep3FullTitle,
  };

  void _submit() {
    final passed = _checks.values.every((v) => v);
    final note = _noteCtrl.text.trim();
    if (!passed && note.isEmpty) {
      setState(() => _noteError = context.l10n.kitchErrSafetyFailedNoteReq);
      return;
    }
    widget.bloc.add(
      ChefSafetyStepSubmitted(
        mealType: widget.mealType,
        step: widget.step,
        checks: Map<String, Object?>.from(_checks),
        note: note,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fields = _fieldsForStep(l10n, widget.step);
    final passed = _checks.values.every((v) => v);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${_stepTitle(l10n, widget.step)} · ${widget.mealType.label}', style: theme.textTheme.titleLarge),
          if (widget.step == 3) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              title: l10n.kitchStep3SampleReqTitle,
              message: l10n.kitchStep3SampleReqMsg,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          for (final (key, label) in fields)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(label, style: theme.textTheme.bodyMedium),
              value: _checks[key] ?? false,
              onChanged: (v) => setState(() {
                _checks[key] = v;
                _noteError = null;
              }),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: passed ? l10n.kitchFieldSafetyNoteOptional : l10n.kitchFieldSafetyNoteRequired,
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            errorText: _noteError,
            onChanged: (_) => setState(() => _noteError = null),
          ),
          const SizedBox(height: AppSpacing.md),
          if (passed)
            LucianMorphActionButton(
              label: l10n.kitchBtnConfirmStepPass(widget.step),
              icon: Icons.verified_outlined,
              onPressed: _submit,
            )
          else
            AppButton(
              label: l10n.kitchBtnRecordHeld,
              icon: Icons.pause_circle_outline_rounded,
              variant: AppButtonVariant.danger,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}
