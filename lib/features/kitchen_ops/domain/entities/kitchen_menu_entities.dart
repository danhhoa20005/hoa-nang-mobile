import 'package:equatable/equatable.dart';

/// Danh mục mã dị nguyên chuẩn hóa khớp `nutritionService.js` (`ALLERGEN_CODES`).
abstract final class KitchenAllergenCatalog {
  static const List<String> codes = [
    'gluten',
    'crustacean',
    'fish',
    'egg',
    'milk',
    'peanut',
    'soy',
    'sesame',
    'tree_nut',
    'mollusc',
  ];

  static String label(String code) => switch (code.toLowerCase().trim()) {
    'gluten' => 'Gluten / Lúa mì',
    'crustacean' => 'Tôm / Cua / Giáp xác',
    'fish' => 'Cá',
    'egg' => 'Trứng',
    'milk' => 'Sữa bò / Lactose',
    'peanut' => 'Đậu phộng / Lạc',
    'soy' => 'Đậu nành',
    'sesame' => 'Mè / Vừng',
    'tree_nut' => 'Hạt cây',
    'mollusc' => 'Nhuyễn thể (nghêu/sò/mực)',
    _ => code,
  };
}

/// Danh mục nhóm món ăn khớp `Dish.js`.
abstract final class KitchenDishCategoryCatalog {
  static const List<String> codes = ['main_course', 'stir_fry', 'soup', 'snack', 'dessert', 'beverage', 'side_dish'];

  static String label(String code) => switch (code) {
    'main_course' => 'Món mặn chính',
    'stir_fry' => 'Món xào / Rau',
    'soup' => 'Món canh',
    'snack' => 'Bữa phụ / Cháo / Súp',
    'dessert' => 'Tráng miệng',
    'beverage' => 'Đồ uống / Sữa',
    'side_dish' => 'Món ăn kèm',
    _ => code,
  };
}

/// Một món ăn trong danh mục nhà bếp (`GET /nutrition/dishes`).
class KitchenDish extends Equatable {
  const KitchenDish({
    required this.id,
    required this.name,
    required this.category,
    this.calories = 0,
    this.servingSizeGram = 100,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.allergens = const [],
    this.recipe = '',
    this.status = 'active',
  });

  final String id;
  final String name;
  final String category;
  final double calories;
  final double servingSizeGram;
  final double protein;
  final double fat;
  final double carbs;
  final List<String> allergens;
  final String recipe;
  final String status;

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    calories,
    servingSizeGram,
    protein,
    fat,
    carbs,
    allergens,
    recipe,
    status,
  ];
}

/// Tham chiếu một món ăn trong từng bữa của thực đơn tuần.
class KitchenMenuMealItem extends Equatable {
  const KitchenMenuMealItem({required this.dishName, this.dishId, this.calories = 0, this.notes = ''});

  final String? dishId;
  final String dishName;
  final double calories;
  final String notes;

  @override
  List<Object?> get props => [dishId, dishName, calories, notes];
}

/// Một bữa ăn đơn (`breakfast`, `morningSnack`, `afternoonSnack`).
class KitchenMenuMeal extends Equatable {
  const KitchenMenuMeal({this.items = const [], this.calories = 0, this.notes = ''});

  final List<KitchenMenuMealItem> items;
  final double calories;
  final String notes;

  bool get isEmpty => items.isEmpty;
  String get summaryText => items.map((e) => e.dishName).where((n) => n.isNotEmpty).join(', ');

  @override
  List<Object?> get props => [items, calories, notes];
}

/// Bữa trưa gồm 4 nhóm món: mặn, xào, canh, tráng miệng.
class KitchenMenuLunch extends Equatable {
  const KitchenMenuLunch({
    this.mainDishes = const [],
    this.stirFryDishes = const [],
    this.soupDishes = const [],
    this.desserts = const [],
    this.calories = 0,
    this.notes = '',
  });

  final List<KitchenMenuMealItem> mainDishes;
  final List<KitchenMenuMealItem> stirFryDishes;
  final List<KitchenMenuMealItem> soupDishes;
  final List<KitchenMenuMealItem> desserts;
  final double calories;
  final String notes;

  bool get isReadyForSubmit => mainDishes.isNotEmpty && soupDishes.isNotEmpty;

  @override
  List<Object?> get props => [mainDishes, stirFryDishes, soupDishes, desserts, calories, notes];
}

/// Một ngày phục vụ trong thực đơn tuần (`monday`..`friday`).
class KitchenMenuDay extends Equatable {
  const KitchenMenuDay({
    required this.dayOfWeek,
    this.date,
    this.breakfast = const KitchenMenuMeal(),
    this.morningSnack = const KitchenMenuMeal(),
    this.lunch = const KitchenMenuLunch(),
    this.afternoonSnack = const KitchenMenuMeal(),
    this.totalCalories = 0,
  });

  final String dayOfWeek;
  final DateTime? date;
  final KitchenMenuMeal breakfast;
  final KitchenMenuMeal morningSnack;
  final KitchenMenuLunch lunch;
  final KitchenMenuMeal afternoonSnack;
  final double totalCalories;

  bool get isCompleteForSubmit =>
      !breakfast.isEmpty && !morningSnack.isEmpty && lunch.isReadyForSubmit && !afternoonSnack.isEmpty;

  static String dayLabel(String dayOfWeek) => switch (dayOfWeek.toLowerCase()) {
    'monday' => 'Thứ Hai',
    'tuesday' => 'Thứ Ba',
    'wednesday' => 'Thứ Tư',
    'thursday' => 'Thứ Năm',
    'friday' => 'Thứ Sáu',
    'saturday' => 'Thứ Bảy',
    _ => dayOfWeek,
  };

  @override
  List<Object?> get props => [dayOfWeek, date, breakfast, morningSnack, lunch, afternoonSnack, totalCalories];
}

/// Cảnh báo xung đột dị ứng giữa thực đơn và hồ sơ học sinh lớp.
class KitchenMenuAllergyWarning extends Equatable {
  const KitchenMenuAllergyWarning({
    required this.studentName,
    required this.allergenMatched,
    required this.dishName,
    this.studentId = '',
    this.severity = 'moderate',
    this.dayOfWeek = '',
    this.mealType = '',
    this.resolved = false,
  });

  final String studentId;
  final String studentName;
  final String allergenMatched;
  final String severity;
  final String dishName;
  final String dayOfWeek;
  final String mealType;
  final bool resolved;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    allergenMatched,
    severity,
    dishName,
    dayOfWeek,
    mealType,
    resolved,
  ];
}

/// Thực đơn tuần của một lớp (`GET /nutrition/menus`).
class KitchenWeeklyMenu extends Equatable {
  const KitchenWeeklyMenu({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.weekNumber,
    this.schoolYear = '',
    this.startDate,
    this.endDate,
    this.dietaryType = 'standard',
    this.medicalNotes = '',
    this.allergensExcluded = const [],
    this.days = const [],
    this.allergyWarnings = const [],
    this.status = 'draft',
    this.createdByName = '',
    this.approvedByName = '',
    this.approvalNote = '',
  });

  final String id;
  final String classroomId;
  final String className;
  final int weekNumber;
  final String schoolYear;
  final DateTime? startDate;
  final DateTime? endDate;
  final String dietaryType;
  final String medicalNotes;
  final List<String> allergensExcluded;
  final List<KitchenMenuDay> days;
  final List<KitchenMenuAllergyWarning> allergyWarnings;
  final String status;
  final String createdByName;
  final String approvedByName;
  final String approvalNote;

  bool get isDraft => status == 'draft';
  bool get isPendingApproval => status == 'pending_approval';
  bool get isPublished => status == 'published';
  bool get hasUnresolvedWarnings => allergyWarnings.any((w) => !w.resolved);

  String get statusLabel => switch (status) {
    'draft' => 'Bản nháp',
    'pending_approval' => 'Chờ BGH duyệt',
    'published' => 'Đã công bố',
    'archived' => 'Đã lưu trữ',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    weekNumber,
    schoolYear,
    startDate,
    endDate,
    dietaryType,
    medicalNotes,
    allergensExcluded,
    days,
    allergyWarnings,
    status,
    createdByName,
    approvedByName,
    approvalNote,
  ];
}
