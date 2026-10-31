import '../../domain/entities/weekly_menu.dart';

/// Mô hình dữ liệu Thực đơn tuần (`Menu` — `GET /api/nutrition/menus`).
class WeeklyMenuModel {
  const WeeklyMenuModel({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.schoolYear,
    required this.weekNumber,
    required this.status,
    this.dietaryType = 'standard',
    this.startDate,
    this.endDate,
    this.days = const [],
  });

  final String id;
  final String classroomId;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final String status;
  final String dietaryType;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<DailyMealPlan> days;

  static String _mealText(dynamic raw) {
    if (raw is! Map<String, dynamic>) return '';
    final items = raw['items'];
    if (items is List && items.isNotEmpty) {
      final names = items
          .whereType<Map<String, dynamic>>()
          .map((e) => (e['dishName'] ?? '').toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (names.isNotEmpty) return names.join(', ');
    }
    return (raw['dishName'] ?? '').toString().trim();
  }

  static String _lunchText(dynamic raw) {
    if (raw is! Map<String, dynamic>) return '';
    final parts = <String>[
      _mealText(raw['mainDish']),
      _mealText(raw['stirFryDish']),
      _mealText(raw['soupDish']),
      _mealText(raw['dessert']),
    ].where((s) => s.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(' • ');
    return _mealText(raw);
  }

  static DailyMealPlan _parseDay(Map<String, dynamic> json) {
    return DailyMealPlan(
      dayOfWeek: (json['dayOfWeek'] ?? 'monday').toString(),
      breakfastSummary: _mealText(json['breakfast']),
      morningSnackSummary: _mealText(json['morningSnack']),
      lunchSummary: _lunchText(json['lunch']),
      afternoonSnackSummary: _mealText(json['afternoonSnack']),
      totalCalories: (json['totalCalories'] as num?)?.toInt() ?? 0,
    );
  }

  factory WeeklyMenuModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final days = rawDays is List
        ? rawDays.whereType<Map<String, dynamic>>().map(_parseDay).toList()
        : const <DailyMealPlan>[];

    return WeeklyMenuModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      classroomId: (json['classroomId'] ?? '').toString(),
      className: (json['className'] ?? 'Lớp học').toString(),
      schoolYear: (json['schoolYear'] ?? '2025-2026').toString(),
      weekNumber: (json['weekNumber'] as num?)?.toInt() ?? 1,
      status: (json['status'] ?? 'published').toString(),
      dietaryType: (json['dietaryType'] ?? 'standard').toString(),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
      days: days,
    );
  }

  WeeklyMenu toEntity() => WeeklyMenu(
    id: id,
    classroomId: classroomId,
    className: className,
    schoolYear: schoolYear,
    weekNumber: weekNumber,
    status: status,
    dietaryType: dietaryType,
    startDate: startDate,
    endDate: endDate,
    days: days,
  );
}
