import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet nhập kho nguyên liệu mới (`POST /nutrition/inventory/import`).
Future<void> showImportInventorySheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<KitchenIngredient> ingredients,
  required List<KitchenSupplier> suppliers,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ImportInventoryBody(bloc: bloc, ingredients: ingredients, suppliers: suppliers),
  );
}

class _ImportInventoryBody extends StatefulWidget {
  const _ImportInventoryBody({required this.bloc, required this.ingredients, required this.suppliers});

  final ChefSafetyInventoryBloc bloc;
  final List<KitchenIngredient> ingredients;
  final List<KitchenSupplier> suppliers;

  @override
  State<_ImportInventoryBody> createState() => _ImportInventoryBodyState();
}

class _ImportInventoryBodyState extends State<_ImportInventoryBody> {
  late String? _ingredientId = widget.ingredients.isNotEmpty ? widget.ingredients.first.id : null;
  String? _supplierId;
  final _qtyCtrl = TextEditingController(text: '10');
  final _costCtrl = TextEditingController(text: '0');
  final _supplierNameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Kho mát 01');
  final _batchCtrl = TextEditingController();
  DateTime _expiryDate = SchoolTime.now().add(const Duration(days: 7));
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.suppliers.isNotEmpty) {
      _supplierId = widget.suppliers.first.id;
      _supplierNameCtrl.text = widget.suppliers.first.name;
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    _supplierNameCtrl.dispose();
    _locationCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final ingId = _ingredientId;
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final cost = int.tryParse(_costCtrl.text.trim()) ?? 0;
    final supName = _supplierNameCtrl.text.trim();
    final loc = _locationCtrl.text.trim();

    if (ingId == null || qty == null || qty <= 0 || supName.isEmpty || loc.isEmpty) {
      setState(() => _error = 'Vui lòng chọn nguyên liệu, số lượng > 0, nhà cung cấp và vị trí bảo quản.');
      return;
    }
    final ingredient = widget.ingredients.firstWhere((e) => e.id == ingId);
    widget.bloc.add(
      ChefInventoryImported(
        ingredientId: ingId,
        quantity: qty,
        unit: ingredient.unit,
        costPerUnit: cost < 0 ? 0 : cost,
        expiryDateKey: SchoolTime.dateKey(_expiryDate),
        supplierId: _supplierId,
        supplierName: supName,
        storageLocation: loc,
        batchNumber: _batchCtrl.text.trim().isEmpty ? null : _batchCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          Text('Nhập kho nguyên liệu', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _ingredientId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Nguyên liệu *'),
            items: [
              for (final i in widget.ingredients)
                DropdownMenuItem(value: i.id, child: Text('${i.name} (${KitchenIngredient.unitLabel(i.unit)})')),
            ],
            onChanged: (v) => setState(() => _ingredientId = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Số lượng nhập *', controller: _qtyCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Đơn giá (₫)', controller: _costCtrl, keyboardType: TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_available_rounded),
            title: Text('Hạn sử dụng: ${Formatters.date(_expiryDate)}'),
            trailing: TextButton(
              onPressed: () async {
                final picked = await pickAppDate(context, initial: _expiryDate);
                if (picked != null && mounted) setState(() => _expiryDate = picked);
              },
              child: const Text('Chọn ngày'),
            ),
          ),
          if (widget.suppliers.isNotEmpty)
            DropdownButtonFormField<String?>(
              initialValue: _supplierId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Chọn NCC có sẵn'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('— Nhập tên NCC bên dưới —')),
                for (final s in widget.suppliers) DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) {
                setState(() {
                  _supplierId = v;
                  if (v != null) _supplierNameCtrl.text = widget.suppliers.firstWhere((s) => s.id == v).name;
                });
              },
            ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tên nhà cung cấp *', controller: _supplierNameCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Vị trí bảo quản *', controller: _locationCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Số lô (để trống hệ thống tự sinh)', controller: _batchCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Xác nhận nhập kho', icon: Icons.move_to_inbox_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}

/// Bottom sheet xuất bếp theo quy tắc FEFO (`POST /nutrition/inventory/export`).
Future<void> showExportInventorySheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<KitchenIngredient> ingredients,
  List<KitchenInventoryLot> inventoryLots = const [],
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _ExportInventoryBody(bloc: bloc, ingredients: ingredients, inventoryLots: inventoryLots),
  );
}

class _ExportInventoryBody extends StatefulWidget {
  const _ExportInventoryBody({required this.bloc, required this.ingredients, required this.inventoryLots});

  final ChefSafetyInventoryBloc bloc;
  final List<KitchenIngredient> ingredients;
  final List<KitchenInventoryLot> inventoryLots;

  @override
  State<_ExportInventoryBody> createState() => _ExportInventoryBodyState();
}

class _ExportInventoryBodyState extends State<_ExportInventoryBody> {
  late String? _ingredientId = widget.ingredients.isNotEmpty ? widget.ingredients.first.id : null;
  String _mealType = 'lunch';
  final _qtyCtrl = TextEditingController(text: '1');
  final _reasonCtrl = TextEditingController(text: 'Xuất chế biến bữa ăn học sinh');
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  KitchenIngredient? get _selectedIngredient {
    for (final i in widget.ingredients) {
      if (i.id == _ingredientId) return i;
    }
    return null;
  }

  double _availableStockFor(KitchenIngredient ing) {
    return widget.inventoryLots
        .where(
          (l) =>
              l.ingredientId == ing.id &&
              l.quantity > 0 &&
              l.status != 'expired' &&
              l.status != 'disposed' &&
              l.status != 'depleted' &&
              l.unit.trim().toLowerCase() == ing.unit.trim().toLowerCase(),
        )
        .fold<double>(0, (sum, l) => sum + l.quantity);
  }

  void _submit() {
    final ingId = _ingredientId;
    final qty = double.tryParse(_qtyCtrl.text.trim());
    if (ingId == null || qty == null || qty <= 0) {
      setState(() => _error = 'Vui lòng chọn nguyên liệu và số lượng xuất lớn hơn 0.');
      return;
    }
    widget.bloc.add(
      ChefInventoryExported(ingredientId: ingId, quantity: qty, mealType: _mealType, reason: _reasonCtrl.text.trim()),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selectedIngredient;
    final unitLabel = selected == null ? '' : KitchenIngredient.unitLabel(selected.unit);
    final available = selected == null ? 0.0 : _availableStockFor(selected);
    final availText = available == available.roundToDouble() ? '${available.round()}' : available.toStringAsFixed(2);

    return Padding(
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
          Text('Xuất bếp theo FEFO', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Hệ thống tự động ưu tiên trừ các lô còn hạn có ngày hết hạn sớm nhất.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _ingredientId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Nguyên liệu xuất *'),
            items: [
              for (final i in widget.ingredients)
                DropdownMenuItem(value: i.id, child: Text('${i.name} (${KitchenIngredient.unitLabel(i.unit)})')),
            ],
            onChanged: (v) => setState(() => _ingredientId = v),
          ),
          if (selected != null) ...[
            const SizedBox(height: 6),
            Text(
              'Đơn vị tính: $unitLabel · Tồn khả dụng: $availText $unitLabel',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: available > 0 ? theme.colorScheme.primary : theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: unitLabel.isEmpty ? 'Số lượng xuất *' : 'Số lượng xuất ($unitLabel) *',
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _mealType,
                  decoration: const InputDecoration(labelText: 'Bữa ăn'),
                  items: [
                    for (final s in KitchenMealSlot.values) DropdownMenuItem(value: s.apiValue, child: Text(s.label)),
                    const DropdownMenuItem(value: 'general', child: Text('Chung cả ngày')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _mealType = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Lý do xuất kho', controller: _reasonCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Xác nhận xuất FEFO', icon: Icons.outbox_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
