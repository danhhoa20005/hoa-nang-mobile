import 'package:equatable/equatable.dart';

/// Một bữa ăn đơn (bữa sáng, phụ sáng, xế chiều).
class MealEntry extends Equatable {
  const MealEntry({this.dishes = const [], this.calories = 0, this.notes = ''});

  final List<String> dishes;
  final int calories;
  final String notes;

  bool get isEmpty => dishes.isEmpty && notes.isEmpty;

  @override
  List<Object?> get props => [dishes, calories, notes];
}

/// Bữa trưa phân tách theo nhóm món (mặn, xào, canh, tráng miệng) + món bổ sung.
class LunchMeal extends Equatable {
  const LunchMeal({
    this.mainDishes = const [],
    this.stirFryDishes = const [],
    this.soupDishes = const [],
    this.desserts = const [],
    this.extraDishes = const [],
    this.calories = 0,
    this.notes = '',
  });

  final List<String> mainDishes;
  final List<String> stirFryDishes;
  final List<String> soupDishes;
  final List<String> desserts;
  final List<String> extraDishes;
  final int calories;
  final String notes;

  bool get isEmpty =>
      mainDishes.isEmpty &&
      stirFryDishes.isEmpty &&
      soupDishes.isEmpty &&
      desserts.isEmpty &&
      extraDishes.isEmpty &&
      notes.isEmpty;

  @override
  List<Object?> get props => [mainDishes, stirFryDishes, soupDishes, desserts, extraDishes, calories, notes];
}

/// Thực đơn một ngày trong tuần (`monday`..`saturday`).
class DayMenu extends Equatable {
  const DayMenu({
    required this.dayOfWeek,
    this.date,
    this.breakfast = const MealEntry(),
    this.morningSnack = const MealEntry(),
    this.lunch = const LunchMeal(),
    this.afternoonSnack = const MealEntry(),
    this.totalCalories = 0,
  });

  final String dayOfWeek;
  final DateTime? date;
  final MealEntry breakfast;
  final MealEntry morningSnack;
  final LunchMeal lunch;
  final MealEntry afternoonSnack;
  final int totalCalories;

  bool get hasAnyMeal => !breakfast.isEmpty || !morningSnack.isEmpty || !lunch.isEmpty || !afternoonSnack.isEmpty;

  @override
  List<Object?> get props => [dayOfWeek, date, breakfast, morningSnack, lunch, afternoonSnack, totalCalories];
}

/// Thực đơn tuần của một lớp học.
class WeeklyMenu extends Equatable {
  const WeeklyMenu({
    required this.id,
    this.classroomId,
    this.className = '',
    this.schoolYear = '',
    this.weekNumber = 0,
    this.startDate,
    this.endDate,
    this.status = 'published',
    this.dietaryType = 'standard',
    this.approvalNote = '',
    this.medicalNotes = '',
    this.allergensExcluded = const [],
    this.days = const [],
  });

  final String id;
  final String? classroomId;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final String dietaryType;
  final String approvalNote;
  final String medicalNotes;
  final List<String> allergensExcluded;
  final List<DayMenu> days;

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    schoolYear,
    weekNumber,
    startDate,
    endDate,
    status,
    dietaryType,
    approvalNote,
    medicalNotes,
    allergensExcluded,
    days,
  ];
}

/// Một dị ứng cụ thể của học sinh trong cảnh báo dinh dưỡng lớp.
class StudentAllergyItem extends Equatable {
  const StudentAllergyItem({required this.allergen, this.severity = 'moderate', this.note = ''});

  /// Chuẩn hóa mã mức độ dị ứng hợp lệ theo enum backend (`mild` | `moderate` | `severe`).
  static String normalizeSeverity(String? raw) => switch (raw?.trim().toLowerCase()) {
    'mild' => 'mild',
    'severe' => 'severe',
    _ => 'moderate',
  };

  final String allergen;
  final String severity;
  final String note;

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Học sinh cần lưu ý dị ứng/chế độ ăn đặc biệt trong lớp.
class StudentDietaryAlert extends Equatable {
  const StudentDietaryAlert({
    required this.studentId,
    required this.studentName,
    this.allergies = const [],
    this.medicalReviewRequired = false,
    this.medicalNote = '',
  });

  final String studentId;
  final String studentName;
  final List<StudentAllergyItem> allergies;
  final bool medicalReviewRequired;
  final String medicalNote;

  @override
  List<Object?> get props => [studentId, studentName, allergies, medicalReviewRequired, medicalNote];
}

/// Tổng hợp cảnh báo dị ứng của một lớp học (chỉ dành cho giáo viên/nhân sự).
class ClassroomDietaryAlerts extends Equatable {
  const ClassroomDietaryAlerts({
    required this.classroomName,
    required this.count,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomName;
  final int count;
  final List<String> blockedAllergens;
  final List<StudentDietaryAlert> alerts;

  @override
  List<Object?> get props => [classroomName, count, blockedAllergens, alerts];
}

/// Bản ghi vận hành suất ăn trong ngày của một lớp (`GET /nutrition/servings/operations`).
///
/// NOTE: Giáo viên chỉ được xác nhận nhận suất khi bếp đã giao (`deliveredAt != null`),
/// lớp chưa xác nhận (`receivedAt == null`) và `dateKey` là ngày hiện tại theo giờ trường.
class MealServingRecord extends Equatable {
  const MealServingRecord({
    required this.id,
    required this.dateKey,
    required this.classroomId,
    required this.plannedAtCook,
    required this.cookedCount,
    this.deliveredCount,
    this.deliveredAt,
    this.receivedCount,
    this.receivedAt,
  });

  static const int noteMaxLength = 500;

  final String id;
  final String dateKey;
  final String classroomId;
  final int plannedAtCook;
  final int cookedCount;
  final int? deliveredCount;
  final DateTime? deliveredAt;
  final int? receivedCount;
  final DateTime? receivedAt;

  bool get isDelivered => deliveredAt != null;

  bool get isReceived => receivedAt != null;

  bool get canConfirmReceived => deliveredAt != null && receivedAt == null;

  @override
  List<Object?> get props => [
    id,
    dateKey,
    classroomId,
    plannedAtCook,
    cookedCount,
    deliveredCount,
    deliveredAt,
    receivedCount,
    receivedAt,
  ];
}
