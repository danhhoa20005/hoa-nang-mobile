import 'dart:async';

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
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_serving_card.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart' show StudentSummary;
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

const _todayKey = '2026-11-30';

final _readyRecord = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 30, 3, 30),
);

final _confirmedRecord = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 30, 3, 30),
  receivedCount: 20,
  receivedAt: DateTime.utc(2026, 11, 30, 3, 45),
);

Widget _wrap(Widget child, {RoleTheme role = RoleTheme.teacher}) {
  return MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const NutritionMealReceiptSubmitted(count: 20));
    registerFallbackValue(const NutritionMealReceiptStatusCleared());
  });

  testWidgets('NutritionMenuView giáo viên hiển thị cảnh báo dị ứng, thẻ suất ăn và món ăn theo ngày', (tester) async {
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
      NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        selectedMenuId: 'm1',
        servingStatus: LoadStatus.success,
        mealServing: _confirmedRecord,
        servingDateKey: _todayKey,
        dietaryAlerts: const ClassroomDietaryAlerts(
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
        menus: const [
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
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nhận suất ăn của lớp'), findsOneWidget);
    expect(find.text('Đã xác nhận nhận suất'), findsOneWidget);
    expect(find.text('Lớp đã nhận: 20 suất'), findsOneWidget);
    expect(find.text('Bé Mẫu'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Phở gà'), 250);
    expect(find.text('850 kcal'), findsOneWidget);
    expect(find.text('Phở gà'), findsOneWidget);
    expect(find.textContaining('Cá hồi áp chảo'), findsOneWidget);
  });

  testWidgets('NutritionMenuView phụ huynh KHÔNG hiển thị thẻ nhận suất ăn của giáo viên', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final nutritionBloc = _MockNutritionBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1')],
        selectedId: 's1',
      ),
    );
    when(() => nutritionBloc.state).thenReturn(
      NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: false,
        selectedMenuId: 'm1',
        servingStatus: LoadStatus.success,
        mealServing: _readyRecord,
        servingDateKey: _todayKey,
        menus: const [WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Mầm 1', weekNumber: 47)],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<NutritionBloc>.value(value: nutritionBloc),
          ],
          child: const NutritionMenuView(isTeacher: false),
        ),
        role: RoleTheme.parent,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nhận suất ăn của lớp'), findsNothing);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets('MealServingCard hiển thị trạng thái chờ bếp khi chưa giao suất', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: MealServingCard(servingStatus: LoadStatus.empty, todayKey: _todayKey),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bếp chưa giao suất ăn cho lớp hôm nay.'), findsOneWidget);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets('MealServingCard không cho xác nhận khi bản ghi không phải ngày hôm nay', (tester) async {
    final yesterdayRecord = MealServingRecord(
      id: 'ms-old',
      dateKey: '2026-11-29',
      classroomId: 'c1',
      plannedAtCook: 20,
      cookedCount: 20,
      deliveredCount: 20,
      deliveredAt: DateTime.utc(2026, 11, 29, 3, 30),
    );
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: MealServingCard(servingStatus: LoadStatus.success, record: yesterdayRecord, todayKey: _todayKey),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chỉ xác nhận nhận suất cho ngày hôm nay.'), findsOneWidget);
    expect(find.text('Xác nhận nhận suất'), findsNothing);
  });

  testWidgets('MealServingCard sheet chặn lệch suất thiếu ghi chú, giữ mở khi lỗi và đóng khi thành công', (
    tester,
  ) async {
    final nutritionBloc = _MockNutritionBloc();
    final stateController = StreamController<NutritionState>.broadcast();
    addTearDown(stateController.close);

    final baseState = NutritionState(
      status: LoadStatus.success,
      classroomId: 'c1',
      isTeacher: true,
      servingStatus: LoadStatus.success,
      mealServing: _readyRecord,
      servingDateKey: _todayKey,
    );
    whenListen(nutritionBloc, stateController.stream, initialState: baseState);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<NutritionBloc>.value(
          value: nutritionBloc,
          child: Scaffold(
            body: MealServingCard(servingStatus: LoadStatus.success, record: _readyRecord, todayKey: _todayKey),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bếp đã giao: 20 suất'), findsOneWidget);
    await tester.tap(find.text('Xác nhận nhận suất'));
    await tester.pumpAndSettle();

    // Đổi số suất sang 18 nhưng để trống ghi chú → báo lỗi cục bộ, không dispatch.
    await tester.enterText(find.byType(TextField).first, '18');
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập lý do khi số suất nhận khác số bếp giao'), findsOneWidget);
    verifyNever(() => nutritionBloc.add(any(that: isA<NutritionMealReceiptSubmitted>())));

    // Nhập ghi chú và gửi → dispatch event.
    await tester.enterText(find.byType(TextField).last, 'Thiếu 2 suất');
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    verify(() => nutritionBloc.add(const NutritionMealReceiptSubmitted(count: 18, note: 'Thiếu 2 suất'))).called(1);

    // Server trả lỗi → sheet VẪN MỞ và hiển thị lỗi server.
    stateController.add(
      baseState.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: const ConflictFailure(message: 'Ngày bếp đã chốt'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ngày bếp đã chốt'), findsOneWidget);
    expect(find.text('Số suất thực nhận'), findsOneWidget);

    // Server trả thành công → sheet TỰ ĐÓNG.
    stateController.add(baseState.copyWith(submitStatus: SubmitStatus.success, mealServing: _confirmedRecord));
    await tester.pumpAndSettle();
    expect(find.text('Số suất thực nhận'), findsNothing);
  });
}
