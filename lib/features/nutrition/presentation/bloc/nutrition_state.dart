part of 'nutrition_bloc.dart';

/// Trạng thái thực đơn tuần và cảnh báo dị ứng (cho giáo viên).
final class NutritionState extends Equatable {
  const NutritionState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.isTeacher = false,
    this.menus = const [],
    this.selectedMenuId,
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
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
    failure,
    lastUpdated,
  ];
}
