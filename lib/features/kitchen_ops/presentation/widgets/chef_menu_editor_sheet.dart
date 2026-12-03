import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';

const List<String> _weekdays = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];

/// Chuẩn hóa bất kỳ ngày nào về ngày Thứ Hai cùng tuần (khớp quy tắc `isMonday` của backend).
DateTime snapToMonday(DateTime date) =>
    DateTime(date.year, date.month, date.day).subtract(Duration(days: date.weekday - 1));

/// Tính số tuần ISO-8601 khớp `getIsoWeekNumber` trong `nutritionController.js`.
int isoWeekNumber(DateTime date) {
  final utc = DateTime.utc(date.year, date.month, date.day);
  final weekday = utc.weekday;
  final thursday = utc.add(Duration(days: 4 - weekday));
  final yearStart = DateTime.utc(thursday.year, 1, 1);
  return ((thursday.difference(yearStart).inDays + 1) / 7).ceil();
}

/// Tính năm học chuẩn `YYYY-(YYYY+1)` bắt đầu từ tháng 8.
String schoolYearForDate(DateTime date) =>
    date.month >= 8 ? '${date.year}-${date.year + 1}' : '${date.year - 1}-${date.year}';

/// Bottom sheet tạo mới hoặc chỉnh sửa thực đơn tuần (chỉ bản nháp).
Future<void> showChefMenuEditorSheet(
  BuildContext context, {
  required ChefMenusBloc bloc,
  required String classroomId,
  required String classroomName,
  required List<KitchenDish> dishes,
  KitchenWeeklyMenu? existing,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _MenuEditorBody(
      bloc: bloc,
      classroomId: classroomId,
      classroomName: classroomName,
      dishes: dishes,
      existing: existing,
    ),
  );
}

class _MenuEditorBody extends StatefulWidget {
  const _MenuEditorBody({
    required this.bloc,
    required this.classroomId,
    required this.classroomName,
    required this.dishes,
    this.existing,
  });

  final ChefMenusBloc bloc;
  final String classroomId;
  final String classroomName;
  final List<KitchenDish> dishes;
  final KitchenWeeklyMenu? existing;

  @override
  State<_MenuEditorBody> createState() => _MenuEditorBodyState();
}

class _MenuEditorBodyState extends State<_MenuEditorBody> {
  late DateTime _monday = snapToMonday(widget.existing?.startDate ?? SchoolTime.now());
  late String _dietaryType = widget.existing?.dietaryType ?? 'standard';
  late final TextEditingController _notesCtrl = TextEditingController(text: widget.existing?.medicalNotes ?? '');
  String _activeDay = 'monday';
  late final Map<String, Map<String, KitchenMenuMealItem?>> _slots = _initSlots();
  String? _error;

  Map<String, Map<String, KitchenMenuMealItem?>> _initSlots() {
    final map = <String, Map<String, KitchenMenuMealItem?>>{};
    for (final day in _weekdays) {
      KitchenMenuDay? found;
      for (final d in widget.existing?.days ?? const <KitchenMenuDay>[]) {
        if (d.dayOfWeek == day) found = d;
      }
      map[day] = {
        'breakfast': found?.breakfast.items.firstOrNull,
        'morningSnack': found?.morningSnack.items.firstOrNull,
        'lunchMain': found?.lunch.mainDishes.firstOrNull,
        'lunchStirFry': found?.lunch.stirFryDishes.firstOrNull,
        'lunchSoup': found?.lunch.soupDishes.firstOrNull,
        'lunchDessert': found?.lunch.desserts.firstOrNull,
        'afternoonSnack': found?.afternoonSnack.items.firstOrNull,
      };
    }
    return map;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  List<KitchenMenuDay> _buildDays() {
    List<KitchenMenuMealItem> wrap(KitchenMenuMealItem? item) => item == null ? const [] : [item];
    return [
      for (final day in _weekdays)
        KitchenMenuDay(
          dayOfWeek: day,
          breakfast: KitchenMenuMeal(items: wrap(_slots[day]!['breakfast'])),
          morningSnack: KitchenMenuMeal(items: wrap(_slots[day]!['morningSnack'])),
          lunch: KitchenMenuLunch(
            mainDishes: wrap(_slots[day]!['lunchMain']),
            stirFryDishes: wrap(_slots[day]!['lunchStirFry']),
            soupDishes: wrap(_slots[day]!['lunchSoup']),
            desserts: wrap(_slots[day]!['lunchDessert']),
          ),
          afternoonSnack: KitchenMenuMeal(items: wrap(_slots[day]!['afternoonSnack'])),
        ),
    ];
  }

  void _save() {
    final days = _buildDays();
    final hasAnyDish = days.any(
      (d) =>
          !d.breakfast.isEmpty || !d.morningSnack.isEmpty || d.lunch.mainDishes.isNotEmpty || !d.afternoonSnack.isEmpty,
    );
    if (!hasAnyDish) {
      setState(() => _error = 'Vui lòng chọn ít nhất một món ăn cho thực đơn.');
      return;
    }
    if (widget.existing == null) {
      widget.bloc.add(
        ChefMenuCreated(
          classroomId: widget.classroomId,
          startDateKey: SchoolTime.dateKey(_monday),
          days: days,
          dietaryType: _dietaryType,
          medicalNotes: _notesCtrl.text.trim(),
        ),
      );
    } else {
      widget.bloc.add(
        ChefMenuUpdated(
          menuId: widget.existing!.id,
          days: days,
          dietaryType: _dietaryType,
          medicalNotes: _notesCtrl.text.trim(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daySlots = _slots[_activeDay]!;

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
          Text(
            widget.existing == null
                ? 'Tạo thực đơn tuần · ${widget.classroomName}'
                : 'Sửa thực đơn · ${widget.classroomName}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.existing == null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_rounded),
              title: Text('Thứ Hai bắt đầu: ${Formatters.date(_monday)} (Tuần ${isoWeekNumber(_monday)})'),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await pickAppDate(context, initial: _monday);
                  if (picked != null && mounted) setState(() => _monday = snapToMonday(picked));
                },
                child: const Text('Đổi tuần'),
              ),
            ),
          DropdownButtonFormField<String>(
            initialValue: _dietaryType,
            decoration: const InputDecoration(labelText: 'Chế độ dinh dưỡng'),
            items: const [
              DropdownMenuItem(value: 'standard', child: Text('Tiêu chuẩn')),
              DropdownMenuItem(value: 'allergy_adjusted', child: Text('Điều chỉnh dị ứng')),
              DropdownMenuItem(value: 'medical_diet', child: Text('Chế độ bệnh lý')),
              DropdownMenuItem(value: 'custom', child: Text('Tùy chỉnh')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _dietaryType = v);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final day in _weekdays) ...[
                  AppFilterChip(
                    label: KitchenMenuDay.dayLabel(day),
                    selected: _activeDay == day,
                    onSelected: (_) => setState(() => _activeDay = day),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _DishDropdown(
            label: 'Bữa sáng',
            value: daySlots['breakfast'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['breakfast'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Phụ sáng',
            value: daySlots['morningSnack'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['morningSnack'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Trưa · Món mặn chính',
            value: daySlots['lunchMain'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchMain'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Trưa · Món xào / Rau',
            value: daySlots['lunchStirFry'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchStirFry'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Trưa · Món canh',
            value: daySlots['lunchSoup'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchSoup'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Trưa · Tráng miệng',
            value: daySlots['lunchDessert'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchDessert'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: 'Xế chiều',
            value: daySlots['afternoonSnack'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['afternoonSnack'] = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Ghi chú y tế / dị ứng', controller: _notesCtrl, maxLines: 2, errorText: _error),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Kiểm dị ứng',
                  icon: Icons.health_and_safety_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: () {
                    widget.bloc.add(ChefMenuAllergiesChecked(classroomId: widget.classroomId, days: _buildDays()));
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppButton(label: 'Lưu thực đơn', icon: Icons.save_outlined, onPressed: _save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DishDropdown extends StatelessWidget {
  const _DishDropdown({required this.label, required this.value, required this.dishes, required this.onChanged});

  final String label;
  final KitchenMenuMealItem? value;
  final List<KitchenDish> dishes;
  final ValueChanged<KitchenMenuMealItem?> onChanged;

  @override
  Widget build(BuildContext context) {
    final currentId = dishes.any((d) => d.id == value?.dishId) ? value?.dishId : null;
    return DropdownButtonFormField<String?>(
      initialValue: currentId,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('— Chưa chọn —')),
        for (final d in dishes)
          DropdownMenuItem<String?>(
            value: d.id,
            child: Text('${d.name} (${d.calories.round()} kcal)', overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (id) {
        if (id == null) {
          onChanged(null);
          return;
        }
        final dish = dishes.firstWhere((d) => d.id == id);
        onChanged(KitchenMenuMealItem(dishId: dish.id, dishName: dish.name, calories: dish.calories));
      },
    );
  }
}
