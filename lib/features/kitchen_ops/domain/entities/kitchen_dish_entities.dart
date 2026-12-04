import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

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
    'gluten' => PureL10n.pKitchAllergenGluten(),
    'crustacean' => PureL10n.pKitchAllergenCrustacean(),
    'fish' => PureL10n.pKitchAllergenFish(),
    'egg' => PureL10n.pKitchAllergenEgg(),
    'milk' => PureL10n.pKitchAllergenMilk(),
    'peanut' => PureL10n.pKitchAllergenPeanut(),
    'soy' => PureL10n.pKitchAllergenSoy(),
    'sesame' => PureL10n.pKitchAllergenSesame(),
    'tree_nut' => PureL10n.pKitchAllergenTreeNut(),
    'mollusc' => PureL10n.pKitchAllergenMollusc(),
    _ => code,
  };
}

/// Danh mục nhóm món ăn khớp `Dish.js`.
abstract final class KitchenDishCategoryCatalog {
  static const List<String> codes = ['main_course', 'stir_fry', 'soup', 'snack', 'dessert', 'beverage', 'side_dish'];

  static String label(String code) => switch (code) {
    'main_course' => PureL10n.pKitchDishCatMain(),
    'stir_fry' => PureL10n.pKitchDishCatStirFry(),
    'soup' => PureL10n.pKitchDishCatSoup(),
    'snack' => PureL10n.pKitchDishCatSnack(),
    'dessert' => PureL10n.pKitchDishCatDessert(),
    'beverage' => PureL10n.pKitchDishCatBeverage(),
    'side_dish' => PureL10n.pKitchDishCatSide(),
    _ => code,
  };
}

/// Danh mục độ tuổi phù hợp khớp `Dish.js` (`ageGroup`).
abstract final class KitchenDishAgeGroupCatalog {
  static String label(String code) => switch (code.trim().toLowerCase()) {
    '6-12m' => PureL10n.pKitchAge6To12m(),
    '1-2' => PureL10n.pKitchAge1To2(),
    '2-3' => PureL10n.pKitchAge2To3(),
    '3-4' => PureL10n.pKitchAge3To4(),
    '4-5' => PureL10n.pKitchAge4To5(),
    '5-6' => PureL10n.pKitchAge5To6(),
    'all' => PureL10n.pKitchAgeAll(),
    _ => code,
  };
}

/// Một thành phần nguyên liệu cấu thành món ăn (`Dish.ingredients[]`).
class KitchenDishIngredient extends Equatable {
  const KitchenDishIngredient({
    this.ingredientId = '',
    required this.ingredientName,
    this.quantity = 0,
    this.unit = '',
  });

  final String ingredientId;
  final String ingredientName;
  final double quantity;
  final String unit;

  @override
  List<Object?> get props => [ingredientId, ingredientName, quantity, unit];
}

/// Một món ăn trong danh mục nhà bếp (`GET /nutrition/dishes`).
class KitchenDish extends Equatable {
  const KitchenDish({
    required this.id,
    required this.name,
    required this.category,
    this.ageGroup = const [],
    this.calories = 0,
    this.servingSizeGram = 100,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.allergens = const [],
    this.ingredients = const [],
    this.recipe = '',
    this.status = 'active',
  });

  final String id;
  final String name;
  final String category;
  final List<String> ageGroup;
  final double calories;
  final double servingSizeGram;
  final double protein;
  final double fat;
  final double carbs;
  final List<String> allergens;
  final List<KitchenDishIngredient> ingredients;
  final String recipe;
  final String status;

  /// Chỉ hiển thị thông số dinh dưỡng khi dữ liệu thật > 0 (không dựng giả `0 kcal`).
  bool get hasNutritionData => calories > 0 || protein > 0 || fat > 0 || carbs > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    ageGroup,
    calories,
    servingSizeGram,
    protein,
    fat,
    carbs,
    allergens,
    ingredients,
    recipe,
    status,
  ];
}
