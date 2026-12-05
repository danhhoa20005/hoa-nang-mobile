part of 'nutrition_bloc.dart';

/// Trạng thái thực đơn tuần, cảnh báo dị ứng và nhận suất ăn lớp (cho giáo viên).
final class NutritionState extends Equatable {
  const NutritionState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.studentId,
    this.isTeacher = false,
    this.menus = const [],
    this.selectedMenuId,
    this.childAllergies = const [],
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
    this.servingStatus = LoadStatus.initial,
    this.mealServing,
    this.plannedServings,
    this.servingFailure,
    String? servingDateKey,
    String? selectedServingDateKey,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.failure,
    this.lastUpdated,
  }) : servingDateKey = selectedServingDateKey ?? servingDateKey;

  final LoadStatus status;
  final String? classroomId;
  final String? studentId;
  final bool isTeacher;
  final List<WeeklyMenu> menus;
  final String? selectedMenuId;
  final List<StudentAllergyItem> childAllergies;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final LoadStatus servingStatus;
  final MealServingRecord? mealServing;
  final int? plannedServings;
  final Failure? servingFailure;
  final String? servingDateKey;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

  /// Ngày đang xem thông tin suất ăn & lịch sử giao nhận (mặc định `todayKey`).
  String? get selectedServingDateKey => servingDateKey;

  WeeklyMenu? get selectedMenu {
    if (menus.isEmpty) return null;
    for (final menu in menus) {
      if (menu.id == selectedMenuId) return menu;
    }
    return menus.first;
  }

  NutritionState copyWith({
    LoadStatus? status,
    String? classroomId,
    String? studentId,
    bool clearStudentId = false,
    bool? isTeacher,
    List<WeeklyMenu>? menus,
    String? selectedMenuId,
    bool clearSelectedMenu = false,
    List<StudentAllergyItem>? childAllergies,
    ClassroomDietaryAlerts? dietaryAlerts,
    bool clearDietaryAlerts = false,
    Failure? dietaryAlertsFailure,
    bool clearDietaryAlertsFailure = false,
    LoadStatus? servingStatus,
    MealServingRecord? mealServing,
    bool clearMealServing = false,
    int? plannedServings,
    bool clearPlannedServings = false,
    Failure? servingFailure,
    bool clearServingFailure = false,
    String? servingDateKey,
    String? selectedServingDateKey,
    bool clearServingDateKey = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    final nextDateKey = clearServingDateKey ? null : (selectedServingDateKey ?? servingDateKey ?? this.servingDateKey);
    return NutritionState(
      status: status ?? this.status,
      classroomId: classroomId ?? this.classroomId,
      studentId: clearStudentId ? null : (studentId ?? this.studentId),
      isTeacher: isTeacher ?? this.isTeacher,
      menus: menus ?? this.menus,
      selectedMenuId: clearSelectedMenu ? null : (selectedMenuId ?? this.selectedMenuId),
      childAllergies: childAllergies ?? this.childAllergies,
      dietaryAlerts: clearDietaryAlerts ? null : (dietaryAlerts ?? this.dietaryAlerts),
      dietaryAlertsFailure: clearDietaryAlertsFailure ? null : (dietaryAlertsFailure ?? this.dietaryAlertsFailure),
      servingStatus: servingStatus ?? this.servingStatus,
      mealServing: clearMealServing ? null : (mealServing ?? this.mealServing),
      plannedServings: clearPlannedServings ? null : (plannedServings ?? this.plannedServings),
      servingFailure: clearServingFailure ? null : (servingFailure ?? this.servingFailure),
      servingDateKey: nextDateKey,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    status,
    classroomId,
    studentId,
    isTeacher,
    menus,
    selectedMenuId,
    childAllergies,
    dietaryAlerts,
    dietaryAlertsFailure,
    servingStatus,
    mealServing,
    plannedServings,
    servingFailure,
    servingDateKey,
    submitStatus,
    submitFailure,
    failure,
    lastUpdated,
  ];
}
