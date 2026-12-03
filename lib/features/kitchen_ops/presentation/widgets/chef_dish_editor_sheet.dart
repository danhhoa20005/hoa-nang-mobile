import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';

/// Bottom sheet thêm mới hoặc chỉnh sửa món ăn kèm thẻ dị nguyên & chỉ số dinh dưỡng.
Future<void> showChefDishEditorSheet(BuildContext context, {required ChefMenusBloc bloc, KitchenDish? existing}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _DishEditorBody(bloc: bloc, existing: existing),
  );
}

class _DishEditorBody extends StatefulWidget {
  const _DishEditorBody({required this.bloc, this.existing});

  final ChefMenusBloc bloc;
  final KitchenDish? existing;

  @override
  State<_DishEditorBody> createState() => _DishEditorBodyState();
}

class _DishEditorBodyState extends State<_DishEditorBody> {
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _calCtrl = TextEditingController(
    text: widget.existing != null ? '${widget.existing!.calories.round()}' : '220',
  );
  late final TextEditingController _gramCtrl = TextEditingController(
    text: widget.existing != null ? '${widget.existing!.servingSizeGram.round()}' : '150',
  );
  late final TextEditingController _proteinCtrl = TextEditingController(text: '${widget.existing?.protein ?? 0}');
  late final TextEditingController _fatCtrl = TextEditingController(text: '${widget.existing?.fat ?? 0}');
  late final TextEditingController _carbsCtrl = TextEditingController(text: '${widget.existing?.carbs ?? 0}');
  late final TextEditingController _recipeCtrl = TextEditingController(text: widget.existing?.recipe ?? '');
  late String _category = widget.existing?.category ?? 'main_course';
  late final Set<String> _allergens = {...(widget.existing?.allergens ?? const <String>[])};
  String? _nameError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    _gramCtrl.dispose();
    _proteinCtrl.dispose();
    _fatCtrl.dispose();
    _carbsCtrl.dispose();
    _recipeCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Vui lòng nhập tên món ăn');
      return;
    }
    widget.bloc.add(
      ChefDishSaved(
        dishId: widget.existing?.id,
        name: name,
        category: _category,
        calories: double.tryParse(_calCtrl.text.trim()) ?? 0,
        servingSizeGram: (double.tryParse(_gramCtrl.text.trim()) ?? 100).clamp(1, 5000),
        protein: double.tryParse(_proteinCtrl.text.trim()) ?? 0,
        fat: double.tryParse(_fatCtrl.text.trim()) ?? 0,
        carbs: double.tryParse(_carbsCtrl.text.trim()) ?? 0,
        allergens: _allergens.toList(growable: false),
        recipe: _recipeCtrl.text.trim(),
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
          Text(widget.existing == null ? 'Thêm món ăn mới' : 'Chỉnh sửa món ăn', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Tên món ăn *',
            controller: _nameCtrl,
            errorText: _nameError,
            onChanged: (_) => setState(() => _nameError = null),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Nhóm món'),
            items: [
              for (final code in KitchenDishCategoryCatalog.codes)
                DropdownMenuItem(value: code, child: Text(KitchenDishCategoryCatalog.label(code))),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Năng lượng (kcal)',
                  controller: _calCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Khẩu phần (g)', controller: _gramCtrl, keyboardType: TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(label: 'Đạm (g)', controller: _proteinCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Béo (g)', controller: _fatCtrl, keyboardType: TextInputType.number),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(label: 'Tinh bột (g)', controller: _carbsCtrl, keyboardType: TextInputType.number),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Dị nguyên có trong món (chọn để tự cảnh báo)', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final code in KitchenAllergenCatalog.codes)
                AppFilterChip(
                  label: KitchenAllergenCatalog.label(code),
                  selected: _allergens.contains(code),
                  onSelected: (selected) => setState(() => selected ? _allergens.add(code) : _allergens.remove(code)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Cách chế biến / ghi chú', controller: _recipeCtrl, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lưu món ăn', icon: Icons.save_outlined, onPressed: _save),
        ],
      ),
    );
  }
}
