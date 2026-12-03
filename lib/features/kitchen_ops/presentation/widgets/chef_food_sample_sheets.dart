import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Định dạng chuỗi đếm ngược còn lại tới mốc 24 giờ lưu mẫu.
String formatSample24hRemaining(Duration remaining) {
  if (remaining <= Duration.zero) return 'Đã đủ 24h · Có thể hủy thường';
  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);
  return 'Còn ${hours}g ${minutes}p mới đủ 24h';
}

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
  final TextEditingController _fridgeCtrl = TextEditingController(text: 'Tủ lưu mẫu 01');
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
    final code = _codeCtrl.text.trim();
    final dish = _dishCtrl.text.trim();
    final fridge = _fridgeCtrl.text.trim();
    final weight = double.tryParse(_weightCtrl.text.trim());
    final temp = double.tryParse(_tempCtrl.text.trim());
    final minWeight = _unit == 'ml' ? 150.0 : 100.0;

    if (code.isEmpty || dish.isEmpty || fridge.isEmpty) {
      setState(() => _error = 'Vui lòng nhập đầy đủ mã mẫu, tên món và tủ bảo quản.');
      return;
    }
    if (weight == null || weight < minWeight) {
      setState(() => _error = 'Mẫu đặc tối thiểu 100 g, mẫu lỏng tối thiểu 150 ml.');
      return;
    }
    if (temp == null || temp < 2 || temp > 8) {
      setState(() => _error = 'Nhiệt độ tủ lưu mẫu phải trong khoảng 2–8°C.');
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
          Text('Lưu mẫu thức ăn 24 giờ', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<KitchenMealSlot>(
            initialValue: _mealType,
            decoration: const InputDecoration(labelText: 'Bữa ăn *'),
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
          AppTextField(label: 'Mã mẫu *', controller: _codeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tên món lưu mẫu *', controller: _dishCtrl),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: _unit == 'ml' ? 'Thể tích (≥150ml)' : 'Khối lượng (≥100g)',
                  controller: _weightCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              SizedBox(
                width: 96,
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: const InputDecoration(labelText: 'Đơn vị'),
                  items: const [
                    DropdownMenuItem(value: 'g', child: Text('g')),
                    DropdownMenuItem(value: 'ml', child: Text('ml')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _unit = v;
                        if (v == 'ml' && (double.tryParse(_weightCtrl.text) ?? 0) < 150) _weightCtrl.text = '150';
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppTextField(
                  label: 'Nhiệt độ (2-8°C)',
                  controller: _tempCtrl,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Tủ lưu mẫu *', controller: _fridgeCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Ghi chú cảm quan', controller: _notesCtrl, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Lưu mẫu 24h', icon: Icons.science_outlined, onPressed: _submit),
        ],
      ),
    );
  }
}

/// Bottom sheet xử lý / hủy mẫu thức ăn (`PUT /nutrition/food-samples/:id/dispose`) kèm bảo vệ 24h.
Future<void> showDisposeFoodSampleSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenFoodSample sample,
  DateTime? now,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _DisposeFoodSampleBody(bloc: bloc, sample: sample, now: now ?? DateTime.now()),
  );
}

class _DisposeFoodSampleBody extends StatefulWidget {
  const _DisposeFoodSampleBody({required this.bloc, required this.sample, required this.now});

  final ChefSafetyInventoryBloc bloc;
  final KitchenFoodSample sample;
  final DateTime now;

  @override
  State<_DisposeFoodSampleBody> createState() => _DisposeFoodSampleBodyState();
}

class _DisposeFoodSampleBodyState extends State<_DisposeFoodSampleBody> {
  late final bool _canDisposeNormal = widget.sample.canDisposeNormal(widget.now);
  late String _status = _canDisposeNormal ? 'disposed_normal' : 'investigating';
  final TextEditingController _notesCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final notes = _notesCtrl.text.trim();
    if (_status != 'disposed_normal' && notes.isEmpty) {
      setState(() => _error = 'Vui lòng nhập lý do sự cố khi niêm phong hoặc gửi xét nghiệm.');
      return;
    }
    widget.bloc.add(ChefFoodSampleDisposed(sampleId: widget.sample.id, status: _status, notes: notes));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final remaining = widget.sample.remainingUntil24h(widget.now);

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
          Text('Xử lý mẫu · ${widget.sample.dishName}', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Mã ${widget.sample.sampleCode} · Lưu lúc ${Formatters.dateTime(widget.sample.storedAt)}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!_canDisposeNormal)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.row),
              child: Text(
                '${formatSample24hRemaining(remaining)}. Hệ thống khóa hủy mẫu thường trước 24 giờ; chỉ cho phép niêm phong kiểm tra hoặc gửi xét nghiệm khi nghi ngờ sự cố ATTP.',
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (_canDisposeNormal)
                AppFilterChip(
                  label: 'Hủy thường (sau 24h)',
                  selected: _status == 'disposed_normal',
                  onSelected: (_) => setState(() => _status = 'disposed_normal'),
                ),
              AppFilterChip(
                label: 'Niêm phong kiểm tra',
                selected: _status == 'investigating',
                onSelected: (_) => setState(() => _status = 'investigating'),
              ),
              AppFilterChip(
                label: 'Gửi xét nghiệm ATTP',
                selected: _status == 'sent_to_lab',
                onSelected: (_) => setState(() => _status = 'sent_to_lab'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: _status == 'disposed_normal' ? 'Ghi chú hủy mẫu' : 'Lý do sự cố / niêm phong *',
            controller: _notesCtrl,
            maxLines: 2,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: _status == 'disposed_normal' ? 'Xác nhận hủy mẫu sau 24h' : 'Xác nhận cập nhật mẫu',
            icon: Icons.check_circle_outline_rounded,
            variant: _status == 'disposed_normal' ? AppButtonVariant.primary : AppButtonVariant.danger,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
