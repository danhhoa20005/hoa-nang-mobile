import '../../../../core/network/api_response.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Mapper phòng thủ cho `/nutrition/menus` và `/nutrition/classrooms/:id/dietary-alerts`.
///
/// NOTE: Backend `Menu.js` đồng thời lưu cả trường đơn cũ (`dishName`, `mainDish`)
/// lẫn mảng mới (`items[]`, `mainDishes[]`). Mapper ưu tiên mảng và fallback về
/// trường đơn để không bao giờ rỗng hoặc trùng lặp món.
abstract final class NutritionMapper {
  static const _dayOrder = <String, int>{
    'monday': 1,
    'tuesday': 2,
    'wednesday': 3,
    'thursday': 4,
    'friday': 5,
    'saturday': 6,
  };

  static WeeklyMenu weeklyMenu(JsonMap json) {
    final days = json.objList('days').map(_dayMenu).toList(growable: false)
      ..sort((a, b) => (_dayOrder[a.dayOfWeek] ?? 99).compareTo(_dayOrder[b.dayOfWeek] ?? 99));
    return WeeklyMenu(
      id: json.id('_id') ?? '',
      classroomId: json.id('classroomId'),
      className: json.strOr('className'),
      schoolYear: json.strOr('schoolYear'),
      weekNumber: json.intOr('weekNumber'),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      status: json.strOr('status'),
      dietaryType: json.strOr('dietaryType', 'standard'),
      approvalNote: json.strOr('approvalNote'),
      medicalNotes: json.strOr('medicalNotes'),
      allergensExcluded: json.strList('allergensExcluded'),
      days: days,
    );
  }

  static ClassroomDietaryAlerts dietaryAlerts(JsonMap root) {
    final alerts = requireDataList(root).map(_studentAlert).toList(growable: false);
    return ClassroomDietaryAlerts(
      classroomName: root.strOr('classroomName'),
      count: root.intOr('count', alerts.length),
      blockedAllergens: root.strList('blockedAllergens'),
      alerts: alerts,
    );
  }

  /// Đọc danh sách vận hành suất ăn từ envelope `{ success: true, data: [...] }`.
  static List<MealServingRecord> mealServings(Object? body) {
    return requireDataList(body).map(mealServing).toList(growable: false);
  }

  /// Đọc một bản ghi vận hành suất ăn của lớp.
  static MealServingRecord mealServing(JsonMap json) {
    return MealServingRecord(
      id: json.id('_id') ?? '',
      dateKey: json.strOr('dateKey'),
      classroomId: json.id('classroomId') ?? '',
      plannedAtCook: json.intOr('plannedAtCook'),
      cookedCount: json.intOr('cookedCount'),
      deliveredCount: json.integer('deliveredCount'),
      deliveredAt: json.dateTime('deliveredAt'),
      receivedCount: json.integer('receivedCount'),
      receivedAt: json.dateTime('receivedAt'),
    );
  }

  static DayMenu _dayMenu(JsonMap json) {
    return DayMenu(
      dayOfWeek: json.strOr('dayOfWeek').toLowerCase(),
      date: json.dateTime('date'),
      breakfast: _mealEntry(json['breakfast']),
      morningSnack: _mealEntry(json['morningSnack']),
      lunch: _lunchMeal(json['lunch']),
      afternoonSnack: _mealEntry(json['afternoonSnack']),
      totalCalories: json.intOr('totalCalories'),
    );
  }

  static MealEntry _mealEntry(Object? raw) {
    if (raw is String) {
      final clean = raw.trim();
      return clean.isEmpty ? const MealEntry() : MealEntry(dishes: [clean]);
    }
    if (raw is! Map<String, Object?>) return const MealEntry();
    final dishes = _extractItemNames(raw['items']);
    if (dishes.isEmpty) {
      final single = raw.str('dishName')?.trim() ?? raw.str('name')?.trim() ?? '';
      if (single.isNotEmpty) dishes.add(single);
    }
    return MealEntry(
      dishes: List<String>.unmodifiable(dishes),
      calories: raw.intOr('calories'),
      notes: raw.strOr('notes').trim(),
    );
  }

  static LunchMeal _lunchMeal(Object? raw) {
    if (raw is String) {
      final clean = raw.trim();
      return clean.isEmpty ? const LunchMeal() : LunchMeal(extraDishes: [clean]);
    }
    if (raw is! Map<String, Object?>) return const LunchMeal();

    final main = _lunchGroup(raw, 'mainDishes', 'mainDish');
    final stirFry = _lunchGroup(raw, 'stirFryDishes', 'stirFryDish');
    final soup = _lunchGroup(raw, 'soupDishes', 'soupDish');
    final dessert = _lunchGroup(raw, 'desserts', 'dessert');

    // NOTE: Nếu không có nhóm con nào (dữ liệu dạng phẳng `items[]`), đọc fallback.
    final hasGroups = main.isNotEmpty || stirFry.isNotEmpty || soup.isNotEmpty || dessert.isNotEmpty;
    final extra = hasGroups ? const <String>[] : _extractItemNames(raw['items']);
    if (!hasGroups && extra.isEmpty) {
      final single = raw.str('dishName')?.trim() ?? '';
      if (single.isNotEmpty) {
        return LunchMeal(extraDishes: [single], calories: raw.intOr('calories'), notes: raw.strOr('notes').trim());
      }
    }
    return LunchMeal(
      mainDishes: main,
      stirFryDishes: stirFry,
      soupDishes: soup,
      desserts: dessert,
      extraDishes: extra,
      calories: raw.intOr('calories'),
      notes: raw.strOr('notes').trim(),
    );
  }

  static List<String> _lunchGroup(JsonMap lunch, String listKey, String legacyKey) {
    final fromList = _extractItemNames(lunch[listKey]);
    if (fromList.isNotEmpty) return List<String>.unmodifiable(fromList);
    final legacy = lunch[legacyKey];
    if (legacy is String && legacy.trim().isNotEmpty) return [legacy.trim()];
    if (legacy is Map<String, Object?>) {
      final nested = _extractItemNames(legacy['items']);
      if (nested.isNotEmpty) return List<String>.unmodifiable(nested);
      final name = legacy.str('dishName')?.trim() ?? legacy.str('name')?.trim() ?? '';
      if (name.isNotEmpty) return [name];
    }
    return const [];
  }

  static List<String> _extractItemNames(Object? rawList) {
    if (rawList is! List<Object?>) return <String>[];
    final names = <String>[];
    for (final item in rawList) {
      final name = switch (item) {
        final String s => s.trim(),
        final Map<String, Object?> m => (m.str('dishName') ?? m.str('name') ?? '').trim(),
        _ => '',
      };
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return names;
  }

  static StudentDietaryAlert _studentAlert(JsonMap json) {
    final rawAllergies = json['allergies'];
    final allergies = <StudentAllergyItem>[];
    if (rawAllergies is List<Object?>) {
      for (final entry in rawAllergies) {
        if (entry is String) {
          final allergen = entry.trim();
          if (allergen.isNotEmpty) allergies.add(StudentAllergyItem(allergen: allergen));
        } else if (entry is Map<String, Object?>) {
          final allergen = (entry.str('allergen') ?? entry.str('name') ?? '').trim();
          final note = entry.strOr('note').trim();
          if (allergen.isEmpty && note.isEmpty) continue;
          allergies.add(
            StudentAllergyItem(
              allergen: allergen.isEmpty ? note : allergen,
              severity: StudentAllergyItem.normalizeSeverity(entry.str('severity')),
              note: allergen.isEmpty ? '' : note,
            ),
          );
        }
      }
    }
    return StudentDietaryAlert(
      studentId: json.id('studentId') ?? json.id('_id') ?? '',
      studentName: json.strOr('studentName'),
      allergies: List<StudentAllergyItem>.unmodifiable(allergies),
      medicalReviewRequired: json.boolOr('medicalReviewRequired'),
      medicalNote: json.strOr('medicalNote'),
    );
  }
}
