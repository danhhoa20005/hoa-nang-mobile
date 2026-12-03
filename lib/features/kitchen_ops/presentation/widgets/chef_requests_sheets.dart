import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet tạo phiếu đề xuất nhà bếp (`POST /nutrition/requests`).
Future<void> showCreateKitchenRequestSheet(BuildContext context, {required ChefSafetyInventoryBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateKitchenRequestBody(bloc: bloc));
}

class _CreateKitchenRequestBody extends StatefulWidget {
  const _CreateKitchenRequestBody({required this.bloc});

  final ChefSafetyInventoryBloc bloc;

  @override
  State<_CreateKitchenRequestBody> createState() => _CreateKitchenRequestBodyState();
}

class _CreateKitchenRequestBodyState extends State<_CreateKitchenRequestBody> {
  final _codeCtrl = TextEditingController(
    text: 'KR-${SchoolTime.todayKey().replaceAll('-', '')}-${DateTime.now().millisecondsSinceEpoch % 1000}',
  );
  final _titleCtrl = TextEditingController();
  final _itemNameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _unitCtrl = TextEditingController(text: 'kg');
  final _costCtrl = TextEditingController(text: '0');
  String _type = 'ingredient_purchase';
  String _priority = 'medium';
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _itemNameCtrl.dispose();
    _qtyCtrl.dispose();
    _unitCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeCtrl.text.trim();
    final title = _titleCtrl.text.trim();
    final itemName = _itemNameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final unit = _unitCtrl.text.trim();
    if (code.isEmpty || title.isEmpty || itemName.isEmpty || qty == null || qty <= 0 || unit.isEmpty) {
      setState(() => _error = 'Vui lòng nhập đầy đủ mã phiếu, tiêu đề và thông tin hạng mục.');
      return;
    }
    widget.bloc.add(
      ChefKitchenRequestCreated(
        requestCode: code,
        requestType: _type,
        title: title,
        priority: _priority,
        items: [
          KitchenRequestItem(
            name: itemName,
            quantity: qty,
            unit: unit,
            estimatedCost: int.tryParse(_costCtrl.text.trim()) ?? 0,
          ),
        ],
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
          Text('Tạo phiếu đề xuất nhà bếp', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Mã phiếu *', controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tiêu đề đề xuất *', controller: _titleCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Loại đề xuất'),
                  items: const [
                    DropdownMenuItem(value: 'ingredient_purchase', child: Text('Mua thực phẩm')),
                    DropdownMenuItem(value: 'equipment_repair', child: Text('Sửa thiết bị')),
                    DropdownMenuItem(value: 'equipment_new', child: Text('Mua thiết bị')),
                    DropdownMenuItem(value: 'special_diet', child: Text('Chế độ ăn riêng')),
                    DropdownMenuItem(value: 'cleaning_supplies', child: Text('Vật tư vệ sinh')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _type = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: const InputDecoration(labelText: 'Mức ưu tiên'),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Thấp')),
                    DropdownMenuItem(value: 'medium', child: Text('Bình thường')),
                    DropdownMenuItem(value: 'high', child: Text('Cao')),
                    DropdownMenuItem(value: 'urgent', child: Text('Khẩn cấp')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _priority = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tên hạng mục *', controller: _itemNameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Số lượng *', controller: _qtyCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Đơn vị *', controller: _unitCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Dự kiến (₫)', controller: _costCtrl, keyboardType: TextInputType.number),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Gửi đề xuất bếp', icon: Icons.send_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}

/// Bottom sheet tạo đề xuất mua sắm tập trung (`POST /procurement/requests`).
Future<void> showCreateProcurementRequestSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required List<ProcurementCatalogItem> catalogItems,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateProcurementBody(bloc: bloc, catalogItems: catalogItems),
  );
}

class _CreateProcurementBody extends StatefulWidget {
  const _CreateProcurementBody({required this.bloc, required this.catalogItems});

  final ChefSafetyInventoryBloc bloc;
  final List<ProcurementCatalogItem> catalogItems;

  @override
  State<_CreateProcurementBody> createState() => _CreateProcurementBodyState();
}

class _CreateProcurementBodyState extends State<_CreateProcurementBody> {
  String? _selectedCatalogId;
  String _category = 'food';
  String _urgency = 'normal';
  final _itemNameCtrl = TextEditingController();
  final _unitCtrl = TextEditingController(text: 'cái');
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController(text: '0');
  final _reasonCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _itemNameCtrl.dispose();
    _unitCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _itemNameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    final reason = _reasonCtrl.text.trim();
    if (name.isEmpty || qty == null || qty <= 0 || reason.isEmpty) {
      setState(() => _error = 'Vui lòng nhập tên mặt hàng, số lượng > 0 và lý do mua sắm.');
      return;
    }
    widget.bloc.add(
      ChefProcurementRequestCreated(
        category: _category,
        urgency: _urgency,
        reason: reason,
        items: [
          ProcurementRequestItem(
            itemId: _selectedCatalogId,
            itemName: name,
            quantity: qty,
            unit: _unitCtrl.text.trim().isEmpty ? 'cái' : _unitCtrl.text.trim(),
            estimatedPrice: price < 0 ? 0 : price,
          ),
        ],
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
          Text('Đề xuất mua sắm chung', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          if (widget.catalogItems.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: _selectedCatalogId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Chọn từ danh mục vật tư (tùy chọn)'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('— Nhập tay mặt hàng —')),
                for (final item in widget.catalogItems) DropdownMenuItem(value: item.id, child: Text(item.name)),
              ],
              onChanged: (id) {
                setState(() {
                  _selectedCatalogId = id;
                  if (id != null) {
                    final found = widget.catalogItems.firstWhere((e) => e.id == id);
                    _itemNameCtrl.text = found.name;
                    _unitCtrl.text = found.unit;
                    _priceCtrl.text = '${found.defaultUnitPrice}';
                    _category = found.category;
                  }
                });
              },
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Danh mục'),
                  items: const [
                    DropdownMenuItem(value: 'food', child: Text('Thực phẩm')),
                    DropdownMenuItem(value: 'equipment', child: Text('Thiết bị')),
                    DropdownMenuItem(value: 'stationery', child: Text('Vật tư khác')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _urgency,
                  decoration: const InputDecoration(labelText: 'Độ khẩn'),
                  items: const [
                    DropdownMenuItem(value: 'normal', child: Text('Bình thường')),
                    DropdownMenuItem(value: 'urgent', child: Text('Gấp')),
                    DropdownMenuItem(value: 'critical', child: Text('Rất khẩn')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _urgency = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tên mặt hàng *', controller: _itemNameCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Số lượng *', controller: _qtyCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Đơn vị', controller: _unitCtrl),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Đơn giá (₫)', controller: _priceCtrl, keyboardType: TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Lý do đề xuất mua sắm *', controller: _reasonCtrl, maxLines: 2, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Gửi đề xuất mua sắm', icon: Icons.shopping_cart_checkout_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
