import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Mapper phòng thủ cho `/nutrition/menus`, `/nutrition/classrooms/:id/dietary-alerts`,
/// `/nutrition/servings/operations` và `/nutrition/servings/daily`.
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
    final warnings = json.strictObjList('allergyWarnings').map(_menuAllergyWarning).toList(growable: false);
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
      allergyWarnings: warnings,
      days: days,
    );
  }

  static ClassroomDietaryAlerts dietaryAlerts(JsonMap root) {
    final alerts = requireStrictDataList(root).map(_studentAlert).toList(growable: false);
    final blockedAllergens = root.strList('blockedAllergens');
    final rawCount = root.integer('count') ?? 0;
    final minEffective = alerts.isNotEmpty ? alerts.length : (blockedAllergens.isNotEmpty ? 1 : 0);
    return ClassroomDietaryAlerts(
      classroomName: root.strOr('classroomName'),
      count: rawCount >= minEffective ? rawCount : minEffective,
      blockedAllergens: blockedAllergens,
      alerts: alerts,
    );
  }

  /// Đọc danh sách vận hành suất ăn từ envelope `{ success: true, data: [...] }`.
  static List<MealServingRecord> mealServings(Object? body) {
    return requireDataList(body).map(mealServing).toList(growable: false);
  }

  /// Đọc một bản ghi vận hành suất ăn của lớp kèm lịch sử `history[]`.
  static MealServingRecord mealServing(JsonMap json) {
    final history = json.objList('history').map(_servingHistoryEntry).toList(growable: false);
    return MealServingRecord(
      id: json.id('_id') ?? '',
      dateKey: json.strOr('dateKey'),
      classroomId: json.id('classroomId') ?? '',
      plannedAtCook: _nonNegativeIntOrNull(json, 'plannedAtCook'),
      cookedCount: _nonNegativeIntOrNull(json, 'cookedCount'),
      deliveredCount: _nonNegativeIntOrNull(json, 'deliveredCount'),
      deliveredAt: json.dateTime('deliveredAt'),
      receivedCount: _nonNegativeIntOrNull(json, 'receivedCount'),
      receivedAt: json.dateTime('receivedAt'),
      history: history,
    );
  }

  /// Trích `recommendedServings` của [classroomId] từ `GET /nutrition/servings/daily`.
  static int? plannedClassServings(Object? body, {required String classroomId}) {
    final data = requireDataMap(body);
    for (final row in data.objList('classBreakdown')) {
      if (row.id('classroomId') == classroomId) {
        return _nonNegativeIntOrNull(row, 'recommendedServings');
      }
    }
    return null;
  }

  static int? _nonNegativeIntOrNull(JsonMap json, String key) {
    final value = json.integer(key);
    if (value == null || value < 0) return null;
    return value;
  }

  static MealServingHistoryEntry _servingHistoryEntry(JsonMap json) {
    return MealServingHistoryEntry(
      action: json.strOr('action').trim().toLowerCase(),
      count: json.intOr('count'),
      note: json.strOr('note').trim(),
      at: json.dateTime('at'),
    );
  }

  static MenuAllergyWarning _menuAllergyWarning(JsonMap json) {
    return MenuAllergyWarning(
      studentId: json.id('studentId') ?? '',
      studentName: json.strOr('studentName').trim(),
      allergenMatched: json.strOr('allergenMatched').trim(),
      diseaseMatched: json.strOr('diseaseMatched').trim(),
      dishName: json.strOr('dishName').trim(),
      dayOfWeek: json.strOr('dayOfWeek').trim().toLowerCase(),
      mealType: json.strOr('mealType').trim(),
      resolved: json.boolOr('resolved'),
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
    if (rawAllergies != null) {
      if (rawAllergies is! List<Object?>) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid dietary alert allergies field type'));
      }
      for (final entry in rawAllergies) {
        if (entry is! String && entry is! Map<String, Object?>) {
          throw const AppException(MalformedResponseFailure(message: 'Corrupted dietary alert allergy entry'));
        }
        final parsed = _parseAllergyEntry(entry);
        if (parsed != null) allergies.add(parsed);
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

  static StudentAllergyItem? _parseAllergyEntry(Object? entry) {
    if (entry is String) {
      final allergen = entry.trim();
      return allergen.isEmpty ? null : StudentAllergyItem(allergen: allergen);
    }
    if (entry is Map<String, Object?>) {
      final allergen = (entry.str('allergen') ?? entry.str('name') ?? '').trim();
      final note = entry.strOr('note').trim();
      if (allergen.isEmpty && note.isEmpty) return null;
      return StudentAllergyItem(
        allergen: allergen.isEmpty ? note : allergen,
        severity: StudentAllergyItem.normalizeSeverity(entry.str('severity')),
        note: allergen.isEmpty ? '' : note,
      );
    }
    return null;
  }
}
