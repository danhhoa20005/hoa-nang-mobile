import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/pages/nutrition_menu_page.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/dietary_alerts_card.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_serving_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

Widget _app(Widget child, {NutritionBloc? nutritionBloc, ClassSelectorBloc? classBloc}) {
  final providers = [
    if (nutritionBloc != null) BlocProvider<NutritionBloc>.value(value: nutritionBloc),
    if (classBloc != null) BlocProvider<ClassSelectorBloc>.value(value: classBloc),
  ];
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: providers.isEmpty ? child : MultiBlocProvider(providers: providers, child: child),
  );
}

const _alerts = ClassroomDietaryAlerts(
  classroomName: 'Lớp Mầm 1',
  count: 1,
  blockedAllergens: ['Đậu phộng'],
  alerts: [
    StudentDietaryAlert(
      studentId: 's1',
      studentName: 'Bé An',
      allergies: [StudentAllergyItem(allergen: 'Đậu phộng', severity: 'severe')],
    ),
  ],
);

final _serving = MealServingRecord(
  id: 'ms1',
  dateKey: '2026-12-03',
  classroomId: 'c1',
  plannedAtCook: 20,
  cookedCount: 20,
  deliveredCount: 20,
  deliveredAt: DateTime(2026, 12, 3, 10, 45),
);

void main() {
  late _MockNutritionBloc nutritionBloc;
  late _MockClassBloc classBloc;

  setUp(() {
    nutritionBloc = _MockNutritionBloc();
    classBloc = _MockClassBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
  });

  testWidgets('T11: DietaryAlertsCard hiển thị PHÍA TRÊN MealServingCard khi tải thực đơn thành công', (tester) async {
    when(() => nutritionBloc.state).thenReturn(
      NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: const [WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 49)],
        selectedMenuId: 'm1',
        dietaryAlerts: _alerts,
        servingStatus: LoadStatus.success,
        mealServing: _serving,
        servingDateKey: '2026-12-03',
      ),
    );

    await tester.pumpWidget(
      _app(const NutritionMenuView(isTeacher: true), nutritionBloc: nutritionBloc, classBloc: classBloc),
    );
    await tester.pumpAndSettle();

    final alertTop = tester.getTopLeft(find.byType(DietaryAlertsCard)).dy;
    final servingTop = tester.getTopLeft(find.byType(MealServingCard)).dy;
    expect(alertTop, lessThan(servingTop));
  });

  testWidgets('T11: DietaryAlertsCard vẫn hiển thị khi tải danh sách thực đơn thất bại', (tester) async {
    when(() => nutritionBloc.state).thenReturn(
      NutritionState(
        status: LoadStatus.failure,
        failure: const NetworkFailure(),
        classroomId: 'c1',
        isTeacher: true,
        dietaryAlerts: _alerts,
        servingStatus: LoadStatus.success,
        mealServing: _serving,
        servingDateKey: '2026-12-03',
      ),
    );

    await tester.pumpWidget(
      _app(const NutritionMenuView(isTeacher: true), nutritionBloc: nutritionBloc, classBloc: classBloc),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DietaryAlertsCard), findsOneWidget);
    expect(find.text('Bé An'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(DietaryAlertsCard)).dy,
      lessThan(tester.getTopLeft(find.byType(MealServingCard)).dy),
    );
  });

  testWidgets('T11: DietaryAlertsCard hiện cảnh báo lỗi + nút Thử lại phía trên danh sách dị ứng cũ khi refresh lỗi', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SingleChildScrollView(
            child: DietaryAlertsCard(alerts: _alerts, failure: const NetworkFailure(), onRetry: () => retried = true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không cập nhật được cảnh báo dị ứng'), findsOneWidget);
    expect(find.text('Bé An'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retried, isTrue);
  });
}
