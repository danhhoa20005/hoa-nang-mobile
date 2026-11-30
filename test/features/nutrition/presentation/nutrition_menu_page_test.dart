import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/pages/nutrition_menu_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

void main() {
  testWidgets('NutritionMenuView giáo viên hiển thị cảnh báo dị ứng và món ăn theo ngày', (tester) async {
    final classBloc = _MockClassSelectorBloc();
    final nutritionBloc = _MockNutritionBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1')],
        selectedId: 'c1',
      ),
    );
    when(() => nutritionBloc.state).thenReturn(
      const NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        selectedMenuId: 'm1',
        dietaryAlerts: ClassroomDietaryAlerts(
          classroomName: 'Lớp Mầm 1',
          count: 1,
          blockedAllergens: ['tôm'],
          alerts: [
            StudentDietaryAlert(
              studentId: 's1',
              studentName: 'Bé Mẫu',
              allergies: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
            ),
          ],
        ),
        menus: [
          WeeklyMenu(
            id: 'm1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            weekNumber: 47,
            days: [
              DayMenu(
                dayOfWeek: 'monday',
                breakfast: MealEntry(dishes: ['Phở gà']),
                lunch: LunchMeal(mainDishes: ['Cá hồi áp chảo'], soupDishes: ['Canh bí đỏ']),
                totalCalories: 850,
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bé Mẫu'), findsOneWidget);
    expect(find.text('850 kcal'), findsOneWidget);
    expect(find.text('Phở gà'), findsOneWidget);
    expect(find.textContaining('Cá hồi áp chảo'), findsOneWidget);
  });
}
