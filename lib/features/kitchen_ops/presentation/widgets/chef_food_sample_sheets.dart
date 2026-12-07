import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

export 'chef_food_sample_dispose_sheet.dart';

/// Bottom sheet lưu mẫu thức ăn 24h mới (`POST /nutrition/food-samples`).
Future<void> showCreateFoodSampleSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  KitchenSafetyDayReport? safetyDay,
  DateTime? now,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateFoodSampleBody(bloc: bloc, safetyDay: safetyDay, now: now ?? DateTime.now()),
  );
}

class _CreateFoodSampleBody extends StatefulWidget {
  const _CreateFoodSampleBody({required this.bloc, this.safetyDay, required this.now});

  final ChefSafetyInventoryBloc bloc;
  final KitchenSafetyDayReport? safetyDay;
  final DateTime now;

  @override
  State<_CreateFoodSampleBody> createState() => _CreateFoodSampleBodyState();
}

class _CreateFoodSampleBodyState extends State<_CreateFoodSampleBody> {
  KitchenMealSlot _mealType = KitchenMealSlot.lunch;
  late final TextEditingController _codeCtrl = TextEditingController(
    text: 'MAU-${SchoolTime.dateKey(widget.now).replaceAll('-', '')}-${widget.now.millisecondsSinceEpoch % 10000}',
  );
  final TextEditingController _dishCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController(text: '100');
  final TextEditingController _tempCtrl = TextEditingController(text: '4');
  final TextEditingController _fridgeCtrl = TextEditingController(text: PureL10n.pKitchDefaultSampleFridge());
  final TextEditingController _notesCtrl = TextEditingController();
  String _unit = 'g';
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefillFirstExpectedDish();
  }

  void _prefillFirstExpectedDish() {
    final expected = widget.safetyDay?.expectedDishesFor(_mealType) ?? const [];
    if (expected.isNotEmpty) _dishCtrl.text = expected.first;
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _dishCtrl.dispose();
    _weightCtrl.dispose();
    _tempCtrl.dispose();
    _fridgeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final code = _codeCtrl.text.trim();
    final dish = _dishCtrl.text.trim();
    final fridge = _fridgeCtrl.text.trim();
    final weight = double.tryParse(_weightCtrl.text.trim());
    final temp = double.tryParse(_tempCtrl.text.trim());
    final minWeight = _unit == 'ml' ? 150.0 : 100.0;

    if (code.isEmpty || dish.isEmpty || fridge.isEmpty) {
      setState(() => _error = l10n.kitchErrSampleFieldsReq);
      return;
    }
    if (weight == null || weight < minWeight) {
      setState(() => _error = l10n.kitchErrSampleMinWeight);
      return;
    }
    if (temp == null || temp < 2 || temp > 8) {
      setState(() => _error = l10n.kitchErrSampleTempRange);
      return;
    }

    widget.bloc.add(
      ChefFoodSampleCreated(
        sampleCode: code,
        mealType: _mealType,
        dishName: dish,
        sampleWeightGram: weight,
        sampleUnit: _unit,
        storageTemperature: temp,
        storageFridge: fridge,
        notes: _notesCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final suggestedDishes = widget.safetyDay?.expectedDishesFor(_mealType) ?? const [];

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
          Text(l10n.kitchCreateSampleTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<KitchenMealSlot>(
            initialValue: _mealType,
            decoration: InputDecoration(labelText: l10n.kitchFieldMealRequired),
            items: [for (final s in KitchenMealSlot.values) DropdownMenuItem(value: s, child: Text(s.label))],
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _mealType = v;
                _prefillFirstExpectedDish();
              });
            },
          ),
          if (suggestedDishes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final name in suggestedDishes)
                  AppFilterChip(
                    label: name,
                    selected: _dishCtrl.text.trim() == name,
                    onSelected: (_) => setState(() => _dishCtrl.text = name),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldSampleCode, controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldSampleDishName, controller: _dishCtrl),
          const SizedBox(height: AppSpacing.xs),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stackTempRow = constraints.maxWidth < 380 || textScale >= 1.3;
              final weightField = AppTextField(
                label: _unit == 'ml' ? l10n.kitchFieldSampleVolume : l10n.kitchFieldSampleWeight,
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
              );
              final unitDropdown = ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: 96,
                  maxWidth: stackTempRow ? (constraints.maxWidth * 0.42).clamp(108.0, 140.0) : 108,
                ),
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kitchFieldUnit),
                  items: const [
                    DropdownMenuItem(value: 'g', child: Text('g')),
                    DropdownMenuItem(value: 'ml', child: Text('ml')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _unit = v;
                      if (v == 'ml' && (double.tryParse(_weightCtrl.text) ?? 0) < 150) _weightCtrl.text = '150';
                    });
                  },
                ),
              );
              final tempField = AppTextField(
                label: l10n.kitchFieldSampleTemp,
                controller: _tempCtrl,
                keyboardType: TextInputType.number,
              );

              if (stackTempRow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(child: weightField),
                        const SizedBox(width: AppSpacing.xs),
                        unitDropdown,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    tempField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: weightField),
                  const SizedBox(width: AppSpacing.xs),
                  unitDropdown,
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: tempField),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldSampleFridge, controller: _fridgeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldSensoryNote, controller: _notesCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSaveSample24h, icon: Icons.science_outlined, onPressed: _submit),
        ],
      ),
    );
  }
}
