part of 'chef_menus_bloc.dart';

sealed class ChefMenusEvent extends Equatable {
  const ChefMenusEvent();

  @override
  List<Object?> get props => [];
}

final class ChefMenusStarted extends ChefMenusEvent {
  const ChefMenusStarted();
}

final class ChefMenusRefreshed extends ChefMenusEvent {
  const ChefMenusRefreshed();
}

final class ChefMenusClassroomSelected extends ChefMenusEvent {
  const ChefMenusClassroomSelected(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class ChefMenuCreated extends ChefMenusEvent {
  const ChefMenuCreated({
    required this.classroomId,
    required this.startDateKey,
    required this.days,
    this.dietaryType = 'standard',
    this.medicalNotes = '',
    this.allergensExcluded = const [],
  });

  final String classroomId;
  final String startDateKey;
  final List<KitchenMenuDay> days;
  final String dietaryType;
  final String medicalNotes;
  final List<String> allergensExcluded;

  @override
  List<Object?> get props => [classroomId, startDateKey, days, dietaryType, medicalNotes, allergensExcluded];
}

final class ChefMenuUpdated extends ChefMenusEvent {
  const ChefMenuUpdated({
    required this.menuId,
    required this.days,
    this.dietaryType,
    this.medicalNotes,
    this.allergensExcluded,
  });

  final String menuId;
  final List<KitchenMenuDay> days;
  final String? dietaryType;
  final String? medicalNotes;
  final List<String>? allergensExcluded;

  @override
  List<Object?> get props => [menuId, days, dietaryType, medicalNotes, allergensExcluded];
}

final class ChefMenuAllergiesChecked extends ChefMenusEvent {
  const ChefMenuAllergiesChecked({required this.classroomId, required this.days});

  final String classroomId;
  final List<KitchenMenuDay> days;

  @override
  List<Object?> get props => [classroomId, days];
}

final class ChefMenuCloned extends ChefMenusEvent {
  const ChefMenuCloned({
    required this.sourceMenuId,
    required this.targetClassroomId,
    required this.targetWeekNumber,
    required this.targetSchoolYear,
    required this.targetStartDateKey,
    required this.targetEndDateKey,
  });

  final String sourceMenuId;
  final String targetClassroomId;
  final int targetWeekNumber;
  final String targetSchoolYear;
  final String targetStartDateKey;
  final String targetEndDateKey;

  @override
  List<Object?> get props => [
    sourceMenuId,
    targetClassroomId,
    targetWeekNumber,
    targetSchoolYear,
    targetStartDateKey,
    targetEndDateKey,
  ];
}

final class ChefMenuSubmitted extends ChefMenusEvent {
  const ChefMenuSubmitted({required this.menuId, this.note = ''});

  final String menuId;
  final String note;

  @override
  List<Object?> get props => [menuId, note];
}

final class ChefDishesFiltered extends ChefMenusEvent {
  const ChefDishesFiltered({this.search = '', this.category});

  final String search;
  final String? category;

  @override
  List<Object?> get props => [search, category];
}

final class ChefDishSaved extends ChefMenusEvent {
  const ChefDishSaved({
    this.dishId,
    required this.name,
    required this.category,
    this.calories = 0,
    this.servingSizeGram = 100,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.allergens = const [],
    this.recipe = '',
  });

  final String? dishId;
  final String name;
  final String category;
  final double calories;
  final double servingSizeGram;
  final double protein;
  final double fat;
  final double carbs;
  final List<String> allergens;
  final String recipe;

  @override
  List<Object?> get props => [
    dishId,
    name,
    category,
    calories,
    servingSizeGram,
    protein,
    fat,
    carbs,
    allergens,
    recipe,
  ];
}

final class ChefDishDeleted extends ChefMenusEvent {
  const ChefDishDeleted(this.dishId);

  final String dishId;

  @override
  List<Object?> get props => [dishId];
}

final class ChefMenusFeedbackCleared extends ChefMenusEvent {
  const ChefMenusFeedbackCleared();
}
