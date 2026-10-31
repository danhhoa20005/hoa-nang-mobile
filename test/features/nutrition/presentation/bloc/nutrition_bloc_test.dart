import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/entities/classroom_dietary_alert.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/entities/weekly_menu.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/usecases/get_classroom_dietary_alerts_usecase.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/usecases/get_weekly_menus_usecase.dart';
import 'package:hoa_nang_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:hoa_nang_mobile/features/nutrition/presentation/bloc/nutrition_event.dart';
import 'package:hoa_nang_mobile/features/nutrition/presentation/bloc/nutrition_state.dart';

class _FakeNutritionRepository implements NutritionRepository {
  @override
  Future<List<WeeklyMenu>> getWeeklyMenus({
    String? classroomId,
    int? weekNumber,
    String? schoolYear,
  }) async {
    return const [
      WeeklyMenu(
        id: 'menu-1',
        classroomId: 'cls-1',
        className: 'Mầm 1',
        schoolYear: '2025-2026',
        weekNumber: 44,
        status: 'published',
        days: [
          DailyMealPlan(
            dayOfWeek: 'monday',
            breakfastSummary: 'Cháo thịt bằm bí đỏ',
            morningSnackSummary: 'Sữa tươi tiệt trùng',
            lunchSummary: 'Thịt kho trứng cút • Canh rau ngót • Chuối chín',
            afternoonSnackSummary: 'Súp gà nấm hương',
            totalCalories: 920,
          ),
        ],
      ),
    ];
  }

  @override
  Future<WeeklyMenu> getMenuById(String menuId) async {
    final list = await getWeeklyMenus();
    return list.first;
  }

  @override
  Future<ClassroomDietaryAlert> getClassroomDietaryAlerts(
    String classroomId,
  ) async {
    return ClassroomDietaryAlert(
      classroomId: classroomId,
      className: 'Mầm 1',
      blockedAllergens: const ['hải sản', 'đậu phộng'],
      alerts: const [
        StudentDietaryAlertItem(
          studentId: 'stu-1',
          studentName: 'Bé Nguyễn An',
          allergens: ['hải sản'],
        ),
      ],
    );
  }
}

void main() {
  late _FakeNutritionRepository repository;

  setUp(() {
    repository = _FakeNutritionRepository();
  });

  NutritionBloc buildBloc() => NutritionBloc(
    getWeeklyMenusUseCase: GetWeeklyMenusUseCase(repository),
    getClassroomDietaryAlertsUseCase: GetClassroomDietaryAlertsUseCase(
      repository,
    ),
  );

  group('NutritionBloc (P3-01)', () {
    blocTest<NutritionBloc, NutritionState>(
      'tải danh sách thực đơn tuần và cảnh báo dị ứng lớp học thành công',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const WeeklyMenusRequested(
          classroomId: 'cls-1',
          includeDietaryAlerts: true,
        ),
      ),
      expect: () => [
        isA<NutritionState>()
            .having((s) => s.status, 'status', NutritionStatus.loading)
            .having((s) => s.requestGeneration, 'requestGeneration', 1),
        isA<NutritionState>()
            .having((s) => s.status, 'status', NutritionStatus.success)
            .having((s) => s.menus.length, 'menus.length', 1)
            .having(
              (s) => s.selectedMenu?.weekNumber,
              'selectedMenu.weekNumber',
              44,
            )
            .having(
              (s) => s.dietaryAlert?.blockedAllergens,
              'blockedAllergens',
              contains('hải sản'),
            ),
      ],
    );
  });
}
