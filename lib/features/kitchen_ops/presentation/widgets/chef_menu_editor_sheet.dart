import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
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
      setState(() => _error = context.l10n.kitchErrMenuNoDish);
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
    final l10n = context.l10n;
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
                ? l10n.kitchCreateMenuTitle(widget.classroomName)
                : l10n.kitchEditMenuTitle(widget.classroomName),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.existing == null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_rounded),
              title: Text(l10n.kitchMenuMondayStart(Formatters.date(_monday), isoWeekNumber(_monday))),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await pickAppDate(context, initial: _monday);
                  if (picked != null && mounted) setState(() => _monday = snapToMonday(picked));
                },
                child: Text(l10n.kitchBtnChangeWeek),
              ),
            ),
          DropdownButtonFormField<String>(
            initialValue: _dietaryType,
            decoration: InputDecoration(labelText: l10n.kitchFieldDietaryType),
            items: [
              DropdownMenuItem(value: 'standard', child: Text(l10n.kitchDietStandard)),
              DropdownMenuItem(value: 'allergy_adjusted', child: Text(l10n.kitchDietAllergyAdjusted)),
              DropdownMenuItem(value: 'medical_diet', child: Text(l10n.kitchDietMedical)),
              DropdownMenuItem(value: 'custom', child: Text(l10n.kitchDietCustom)),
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
            label: l10n.kitchMealBreakfast,
            value: daySlots['breakfast'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['breakfast'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchMealMorningSnack,
            value: daySlots['morningSnack'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['morningSnack'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchSlotLunchMain,
            value: daySlots['lunchMain'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchMain'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchSlotLunchStirFry,
            value: daySlots['lunchStirFry'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchStirFry'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchSlotLunchSoup,
            value: daySlots['lunchSoup'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchSoup'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchSlotLunchDessert,
            value: daySlots['lunchDessert'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['lunchDessert'] = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DishDropdown(
            label: l10n.kitchMealAfternoonSnack,
            value: daySlots['afternoonSnack'],
            dishes: widget.dishes,
            onChanged: (v) => setState(() => daySlots['afternoonSnack'] = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.kitchFieldMedicalAllergyNote,
            controller: _notesCtrl,
            maxLines: 2,
            errorText: _error,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.kitchBtnCheckAllergies,
                  icon: Icons.health_and_safety_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: () {
                    widget.bloc.add(ChefMenuAllergiesChecked(classroomId: widget.classroomId, days: _buildDays()));
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppButton(label: l10n.kitchBtnSaveMenu, icon: Icons.save_outlined, onPressed: _save),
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
        DropdownMenuItem<String?>(value: null, child: Text(context.l10n.kitchDropdownUnselected)),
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
