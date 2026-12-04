import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet thêm mới nguyên liệu vào danh mục (`POST /nutrition/ingredients`).
Future<void> showCreateIngredientSheet(BuildContext context, {required ChefSafetyInventoryBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateIngredientBody(bloc: bloc));
}

class _CreateIngredientBody extends StatefulWidget {
  const _CreateIngredientBody({required this.bloc});

  final ChefSafetyInventoryBloc bloc;

  @override
  State<_CreateIngredientBody> createState() => _CreateIngredientBodyState();
}

class _CreateIngredientBodyState extends State<_CreateIngredientBody> {
  final _nameCtrl = TextEditingController();
  final _alertCtrl = TextEditingController(text: '5');
  final _descCtrl = TextEditingController();
  String _category = 'vegetable';
  String _unit = 'kg';
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _alertCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = context.l10n.kitchErrIngredientNameReq);
      return;
    }
    widget.bloc.add(
      ChefIngredientCreated(
        name: _nameCtrl.text.trim(),
        category: _category,
        unit: _unit,
        minStockAlert: double.tryParse(_alertCtrl.text.trim()) ?? 5,
        description: _descCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          Text(l10n.kitchCreateIngredientTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldIngredientName, controller: _nameCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.kitchFieldIngredientCat),
            items: [
              for (final c in KitchenIngredient.categories)
                DropdownMenuItem(value: c, child: Text(KitchenIngredient.categoryLabel(c))),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: InputDecoration(labelText: l10n.kitchFieldUnitLong),
                  items: [
                    for (final u in KitchenIngredient.units)
                      DropdownMenuItem(value: u, child: Text(KitchenIngredient.unitLabel(u))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _unit = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldMinStockAlert,
                  controller: _alertCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldDescSpec, controller: _descCtrl),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSaveIngredient, icon: Icons.add_circle_outline, onPressed: _submit),
        ],
      ),
    );
  }
}
