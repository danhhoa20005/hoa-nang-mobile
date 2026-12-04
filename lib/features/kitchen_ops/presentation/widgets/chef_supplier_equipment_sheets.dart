import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

export 'chef_equipment_maintenance_sheet.dart';

/// Bottom sheet thêm mới nhà cung cấp thực phẩm (`POST /nutrition/suppliers`).
Future<void> showCreateSupplierSheet(BuildContext context, {required ChefSafetyInventoryBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateSupplierBody(bloc: bloc));
}

class _CreateSupplierBody extends StatefulWidget {
  const _CreateSupplierBody({required this.bloc});

  final ChefSafetyInventoryBloc bloc;

  @override
  State<_CreateSupplierBody> createState() => _CreateSupplierBodyState();
}

class _CreateSupplierBodyState extends State<_CreateSupplierBody> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _phoneCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty || _codeCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = context.l10n.kitchErrSupplierFields);
      return;
    }
    widget.bloc.add(
      ChefSupplierCreated(
        name: _nameCtrl.text.trim(),
        code: _codeCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        contactPerson: _contactCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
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
          Text(l10n.kitchCreateSupplierTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldSupplierNameReq, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: l10n.kitchFieldSupplierCodeReq, controller: _codeCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldPhoneReq,
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldContactPerson, controller: _contactCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldAddress, controller: _addressCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSaveSupplier, icon: Icons.storefront_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}

/// Bottom sheet thêm thiết bị nhà bếp mới (`POST /nutrition/equipment`).
Future<void> showCreateEquipmentSheet(BuildContext context, {required ChefSafetyInventoryBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateEquipmentBody(bloc: bloc));
}

class _CreateEquipmentBody extends StatefulWidget {
  const _CreateEquipmentBody({required this.bloc});

  final ChefSafetyInventoryBloc bloc;

  @override
  State<_CreateEquipmentBody> createState() => _CreateEquipmentBodyState();
}

class _CreateEquipmentBodyState extends State<_CreateEquipmentBody> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _locCtrl = TextEditingController(text: PureL10n.pKitchDefaultMainKitchen());
  final _notesCtrl = TextEditingController();
  String _category = 'cooking';
  String _condition = 'good';
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _locCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty || _codeCtrl.text.trim().isEmpty) {
      setState(() => _error = context.l10n.kitchErrEquipmentFields);
      return;
    }
    widget.bloc.add(
      ChefEquipmentCreated(
        name: _nameCtrl.text.trim(),
        code: _codeCtrl.text.trim(),
        category: _category,
        condition: _condition,
        location: _locCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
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
          Text(l10n.kitchCreateEquipmentTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldEquipNameReq, controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldEquipCodeReq, controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kitchFieldEquipCat),
                  items: [
                    for (final c in KitchenEquipment.categories)
                      DropdownMenuItem(value: c, child: Text(KitchenEquipment.categoryLabel(c))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _condition,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kitchFieldCondition),
                  items: [
                    for (final c in KitchenEquipment.conditions)
                      DropdownMenuItem(value: c, child: Text(KitchenEquipment.conditionLabel(c))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _condition = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldEquipLocation, controller: _locCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldNote, controller: _notesCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSaveEquipment, icon: Icons.kitchen_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
