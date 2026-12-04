import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet ghi nhận bảo dưỡng thiết bị (`POST /nutrition/equipment/:id/maintenance`).
Future<void> showEquipmentMaintenanceSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenEquipment equipment,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _MaintenanceLogBody(bloc: bloc, equipment: equipment),
  );
}

class _MaintenanceLogBody extends StatefulWidget {
  const _MaintenanceLogBody({required this.bloc, required this.equipment});

  final ChefSafetyInventoryBloc bloc;
  final KitchenEquipment equipment;

  @override
  State<_MaintenanceLogBody> createState() => _MaintenanceLogBodyState();
}

class _MaintenanceLogBodyState extends State<_MaintenanceLogBody> {
  final _descCtrl = TextEditingController();
  final _costCtrl = TextEditingController(text: '0');
  final _techCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  late String _newCondition = KitchenEquipment.conditions.contains(widget.equipment.condition)
      ? widget.equipment.condition
      : KitchenEquipment.conditions.first;
  String? _error;

  @override
  void dispose() {
    _descCtrl.dispose();
    _costCtrl.dispose();
    _techCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = context.l10n.kitchErrMaintDescReq);
      return;
    }
    widget.bloc.add(
      ChefEquipmentMaintenanceLogged(
        equipmentId: widget.equipment.id,
        description: _descCtrl.text.trim(),
        cost: int.tryParse(_costCtrl.text.trim()) ?? 0,
        technician: _techCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        newCondition: _newCondition,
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
          Text(l10n.kitchMaintenanceTitle(widget.equipment.name), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.kitchFieldMaintDescReq, controller: _descCtrl, maxLines: 2, errorText: _error),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.kitchFieldCostVnd,
                  controller: _costCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: l10n.kitchFieldTechnician, controller: _techCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _newCondition,
            decoration: InputDecoration(labelText: l10n.kitchFieldConditionAfter),
            items: [
              for (final c in KitchenEquipment.conditions)
                DropdownMenuItem(value: c, child: Text(KitchenEquipment.conditionLabel(c))),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _newCondition = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.kitchFieldExtraNote, controller: _notesCtrl),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.kitchBtnSaveMaintenance, icon: Icons.build_circle_outlined, onPressed: _submit),
        ],
      ),
    );
  }
}
