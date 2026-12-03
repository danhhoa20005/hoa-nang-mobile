import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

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
      setState(() => _error = 'Vui lòng nhập đầy đủ tên, mã NCC và số điện thoại.');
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
          Text('Thêm nhà cung cấp mới', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Tên nhà cung cấp *', controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Mã NCC *', controller: _codeCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: 'Số điện thoại *',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Người liên hệ', controller: _contactCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Địa chỉ', controller: _addressCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lưu nhà cung cấp', icon: Icons.storefront_rounded, onPressed: _submit),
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
  final _locCtrl = TextEditingController(text: 'Bếp ăn chính');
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
      setState(() => _error = 'Vui lòng nhập tên và mã thiết bị.');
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
          Text('Thêm thiết bị nhà bếp', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Tên thiết bị *', controller: _nameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Mã thiết bị *', controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Nhóm thiết bị'),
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
                  decoration: const InputDecoration(labelText: 'Tình trạng'),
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
          AppTextField(label: 'Vị trí đặt thiết bị', controller: _locCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Ghi chú', controller: _notesCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lưu thiết bị', icon: Icons.kitchen_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}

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
  late String _newCondition = widget.equipment.condition;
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
      setState(() => _error = 'Vui lòng mô tả nội dung bảo dưỡng/sửa chữa.');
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
          Text('Bảo dưỡng · ${widget.equipment.name}', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Nội dung bảo dưỡng / kiểm tra *', controller: _descCtrl, maxLines: 2, errorText: _error),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Chi phí (₫)', controller: _costCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Kỹ thuật viên / Đơn vị', controller: _techCtrl),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _newCondition,
            decoration: const InputDecoration(labelText: 'Tình trạng sau bảo dưỡng'),
            items: [
              for (final c in KitchenEquipment.conditions)
                DropdownMenuItem(value: c, child: Text(KitchenEquipment.conditionLabel(c))),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _newCondition = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Ghi chú thêm', controller: _notesCtrl),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lưu nhật ký bảo dưỡng', icon: Icons.build_circle_outlined, onPressed: _submit),
        ],
      ),
    );
  }
}
