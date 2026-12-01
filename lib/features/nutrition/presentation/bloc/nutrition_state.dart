part of 'nutrition_bloc.dart';

/// Trạng thái thực đơn tuần, cảnh báo dị ứng và nhận suất ăn lớp (cho giáo viên).
final class NutritionState extends Equatable {
  const NutritionState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.isTeacher = false,
    this.menus = const [],
    this.selectedMenuId,
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
    this.servingStatus = LoadStatus.initial,
    this.mealServing,
    this.servingFailure,
    this.servingDateKey,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? classroomId;
  final bool isTeacher;
  final List<WeeklyMenu> menus;
  final String? selectedMenuId;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final LoadStatus servingStatus;
  final MealServingRecord? mealServing;
  final Failure? servingFailure;
  final String? servingDateKey;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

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
    bool? isTeacher,
    List<WeeklyMenu>? menus,
    String? selectedMenuId,
    bool clearSelectedMenu = false,
    ClassroomDietaryAlerts? dietaryAlerts,
    bool clearDietaryAlerts = false,
    Failure? dietaryAlertsFailure,
    bool clearDietaryAlertsFailure = false,
    LoadStatus? servingStatus,
    MealServingRecord? mealServing,
    bool clearMealServing = false,
    Failure? servingFailure,
    bool clearServingFailure = false,
    String? servingDateKey,
    bool clearServingDateKey = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return NutritionState(
      status: status ?? this.status,
      classroomId: classroomId ?? this.classroomId,
      isTeacher: isTeacher ?? this.isTeacher,
      menus: menus ?? this.menus,
      selectedMenuId: clearSelectedMenu ? null : (selectedMenuId ?? this.selectedMenuId),
      dietaryAlerts: clearDietaryAlerts ? null : (dietaryAlerts ?? this.dietaryAlerts),
      dietaryAlertsFailure: clearDietaryAlertsFailure ? null : (dietaryAlertsFailure ?? this.dietaryAlertsFailure),
      servingStatus: servingStatus ?? this.servingStatus,
      mealServing: clearMealServing ? null : (mealServing ?? this.mealServing),
      servingFailure: clearServingFailure ? null : (servingFailure ?? this.servingFailure),
      servingDateKey: clearServingDateKey ? null : (servingDateKey ?? this.servingDateKey),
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
    isTeacher,
    menus,
    selectedMenuId,
    dietaryAlerts,
    dietaryAlertsFailure,
    servingStatus,
    mealServing,
    servingFailure,
    servingDateKey,
    submitStatus,
    submitFailure,
    failure,
    lastUpdated,
  ];
}
