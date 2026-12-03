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

/// Danh mục độ tuổi phù hợp khớp `Dish.js` (`ageGroup`).
abstract final class KitchenDishAgeGroupCatalog {
  static String label(String code) => switch (code.trim().toLowerCase()) {
    '6-12m' => '6–12 tháng',
    '1-2' => '1–2 tuổi',
    '2-3' => '2–3 tuổi',
    '3-4' => '3–4 tuổi',
    '4-5' => '4–5 tuổi',
    '5-6' => '5–6 tuổi',
    'all' => 'Mọi độ tuổi',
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
