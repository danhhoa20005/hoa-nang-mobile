import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_kitchen_history_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_home_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/pages/chef_menus_page.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_allergy_directory_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_ingredient_detail_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_inventory_tab.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_kitchen_history_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_menu_editor_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_serving_action_sheets.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_servings_breakdown_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChefDailyBloc extends MockBloc<ChefDailyEvent, ChefDailyState> implements ChefDailyBloc {}

class _MockChefMenusBloc extends MockBloc<ChefMenusEvent, ChefMenusState> implements ChefMenusBloc {}

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

class _MockChefKitchenHistoryBloc extends MockBloc<ChefKitchenHistoryEvent, ChefKitchenHistoryState>
    implements ChefKitchenHistoryBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

const _todayKey = '2026-12-03';
final _todayNow = DateTime.utc(2026, 12, 3, 3, 30);

void main() {
  setUpAll(() {
    registerFallbackValue(const ChefDailyAllergiesRetried());
    registerFallbackValue(const ChefKitchenHistoryTransactionsLoaded());
    registerFallbackValue(const ChefMenuUpdated(menuId: 'm1', days: []));
  });

  testWidgets(
    'CH01: khi tải dữ liệu dị ứng lỗi, hiện DANGER banner + Thử lại và KHÔNG hiển thị thông điệp không có dị ứng',
    (tester) async {
      final bloc = _MockChefDailyBloc();
      when(() => bloc.state).thenReturn(
        const ChefDailyState(
          status: LoadStatus.success,
          dateKey: _todayKey,
          servingPlan: DailyServingPlan(
            dateKey: _todayKey,
            totalRecommendedServings: 20,
            classBreakdown: [
              ClassroomServingPlan(
                classroomId: 'c1',
                className: 'Lớp Mầm 1',
                totalEnrolledStudents: 20,
                actualPresentStudents: 20,
                recommendedServings: 20,
                attendanceComplete: true,
                presentStudentIds: ['s1'],
              ),
            ],
          ),
          failedAllergyClassroomIds: ['c1'],
          failedAllergyClassroomNames: ['Lớp Mầm 1'],
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<ChefDailyBloc>.value(
            value: bloc,
            child: ChefHomeView(now: _todayNow),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('KHÔNG suy diễn là không có dị ứng'), findsWidgets);
      expect(find.text('Không có cảnh báo khay dị ứng phát sinh hôm nay.'), findsNothing);
      expect(find.text('ATTP B1'), findsNothing);
      expect(find.text('Đủ điểm danh'), findsOneWidget);
      expect(find.text('Đã nấu suất'), findsOneWidget);

      await tester.tap(find.text('Thử lại').first);
      await tester.pump();
      verify(() => bloc.add(const ChefDailyAllergiesRetried())).called(1);
    },
  );

  testWidgets('CH01/CH04/CH05: Việt hóa mức độ dị ứng, tách suất thường/đặc biệt và tra cứu Sổ dị ứng', (tester) async {
    const state = ChefDailyState(
      status: LoadStatus.success,
      dateKey: _todayKey,
      servingPlan: DailyServingPlan(
        dateKey: _todayKey,
        totalRecommendedServings: 22,
        classBreakdown: [
          ClassroomServingPlan(
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            totalEnrolledStudents: 24,
            actualPresentStudents: 22,
            recommendedServings: 22,
            attendanceComplete: true,
            presentStudentIds: ['s1', 's2'],
          ),
        ],
      ),
      allergyByClass: {
        'c1': ClassroomAllergySummary(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          count: 1,
          blockedAllergens: ['egg'],
          alerts: [
            KitchenDietaryAlert(
              studentId: 's1',
              studentName: 'Bé An Nhiên',
              allergies: [KitchenAllergyItem(allergen: 'egg', severity: 'severe', note: 'Thay bằng thịt nạc')],
              medicalNote: 'Hen phế quản nhẹ',
            ),
          ],
        ),
      },
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showChefAllergyDirectorySheet(ctx, state: state),
                  child: const Text('Mở CH05'),
                ),
                ElevatedButton(
                  onPressed: () => showChefServingsBreakdownSheet(ctx, state: state),
                  child: const Text('Mở CH04'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở CH05'));
    await tester.pumpAndSettle();
    expect(find.text('Bé An Nhiên'), findsOneWidget);
    expect(find.textContaining('Nghiêm trọng'), findsOneWidget);
    expect(find.textContaining('severe'), findsNothing);
    expect(find.textContaining('Thay bằng thịt nạc'), findsOneWidget);
    expect(find.textContaining('Hen phế quản nhẹ'), findsOneWidget);

    await tester.enterText(find.byType(AppSearchBar), 'khong_ton_tai');
    await tester.pumpAndSettle();
    expect(find.text('Xóa bộ lọc'), findsOneWidget);

    Navigator.of(tester.element(find.text('Sổ theo dõi dị ứng & chế độ ăn riêng'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở CH04'));
    await tester.pumpAndSettle();
    expect(find.text('Suất thường: 21'), findsOneWidget);
    expect(find.text('Suất đặc biệt: 1'), findsOneWidget);
    expect(find.text('Đã chốt ĐD'), findsWidgets);
  });

  testWidgets('CH02/CH03: hiển thị đủ Phụ sáng, Món xào, Tráng miệng và không dựng giả 0 kcal ở món ăn', (
    tester,
  ) async {
    final bloc = _MockChefMenusBloc();
    const fullDay = KitchenMenuDay(
      dayOfWeek: 'monday',
      breakfast: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Phở bò')]),
      morningSnack: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Sữa hạt óc chó')]),
      lunch: KitchenMenuLunch(
        mainDishes: [KitchenMenuMealItem(dishName: 'Cá hồi áp chảo')],
        stirFryDishes: [KitchenMenuMealItem(dishName: 'Su su xào cà rốt')],
        soupDishes: [KitchenMenuMealItem(dishName: 'Canh rau ngót')],
        desserts: [KitchenMenuMealItem(dishName: 'Dưa hấu tươi')],
      ),
      afternoonSnack: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Cháo gà nấm')]),
      totalCalories: 0,
    );
    when(() => bloc.state).thenReturn(
      const ChefMenusState(
        status: LoadStatus.success,
        classrooms: [KitchenClassroomSummary(id: 'c1', name: 'Lớp Mầm 1')],
        selectedClassroomId: 'c1',
        failedAllergyClassroomIds: ['c1'],
        failedAllergyClassroomNames: ['Lớp Mầm 1'],
        menus: [
          KitchenWeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 49, days: [fullDay]),
        ],
        dishes: [
          KitchenDish(
            id: 'd1',
            name: 'Su su xào cà rốt',
            category: 'stir_fry',
            ageGroup: ['3-4'],
            calories: 0,
            ingredients: [KitchenDishIngredient(ingredientName: 'Su su', quantity: 40, unit: 'g')],
            recipe: 'Xào chín mềm.',
          ),
        ],
      ),
    );

    await tester.pumpWidget(_wrap(BlocProvider<ChefMenusBloc>.value(value: bloc, child: const ChefMenusView())));
    await tester.pumpAndSettle();

    expect(find.textContaining('KHÔNG suy diễn là không có dị ứng'), findsOneWidget);
    expect(find.textContaining('Sữa hạt óc chó', findRichText: true), findsOneWidget);
    expect(find.textContaining('Su su xào cà rốt', findRichText: true), findsOneWidget);
    expect(find.textContaining('Dưa hấu tươi', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Danh mục món ăn'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có dữ liệu dinh dưỡng'), findsOneWidget);
    expect(find.text('0 kcal'), findsNothing);

    await tester.tap(find.text('Su su xào cà rốt'));
    await tester.pumpAndSettle();
    expect(find.text('3–4 tuổi'), findsOneWidget);
    expect(find.textContaining('Su su'), findsWidgets);
    expect(find.text('Xào chín mềm.'), findsOneWidget);
  });

  testWidgets('CH06/CH07/CH10/CH11: lọc kho, cảnh báo khác ĐVT chi tiết nguyên liệu, bảng chênh lệch và Lịch sử bếp', (
    tester,
  ) async {
    final invBloc = _MockChefSafetyInventoryBloc();
    final invState = ChefSafetyInventoryState(
      status: LoadStatus.success,
      dateKey: _todayKey,
      ingredients: const [
        KitchenIngredient(
          id: 'ing1',
          name: 'Thịt thăn heo',
          code: 'TH-01',
          category: 'meat',
          unit: 'kg',
          minStockAlert: 5,
        ),
      ],
      inventoryLots: [
        KitchenInventoryLot(
          id: 'lot1',
          ingredientId: 'ing1',
          ingredientName: 'Thịt thăn heo',
          batchNumber: 'LOT-01',
          quantity: 500,
          unit: 'g',
          expiryDate: DateTime.utc(2026, 12, 6),
          supplierName: 'Thực phẩm Sạch',
          updatedAt: DateTime.utc(2026, 12, 3, 2, 0),
        ),
      ],
    );
    when(() => invBloc.state).thenReturn(invState);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<ChefSafetyInventoryBloc>.value(
            value: invBloc,
            child: ChefInventoryTab(state: invState, isKitchenHelper: false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cảnh báo khác đơn vị tính'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Lịch sử bếp'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(AppSearchBar), 'khong_co');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa bộ lọc'), findsOneWidget);

    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();

    // Mở CH07 chi tiết nguyên liệu
    await tester.ensureVisible(find.text('Thịt thăn heo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thịt thăn heo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mã: TH-01'), findsOneWidget);
    expect(find.text('Cảnh báo khác đơn vị tính'), findsWidgets);
  });

  testWidgets('CH07 rỗng, CH10 bảng đối chiếu trong sheet chốt sổ & CH11 Lịch sử bếp chỉ đọc', (tester) async {
    const invState = ChefSafetyInventoryState(status: LoadStatus.success, dateKey: _todayKey);
    final dailyBloc = _MockChefDailyBloc();
    final histBloc = _MockChefKitchenHistoryBloc();
    when(() => histBloc.state).thenReturn(
      const ChefKitchenHistoryState(
        txStatus: LoadStatus.success,
        transactions: [
          KitchenInventoryTransaction(
            id: 'tx1',
            type: 'import',
            ingredientId: 'ing1',
            ingredientName: 'Thịt thăn heo',
            quantity: 10,
            unit: 'kg',
          ),
        ],
        inspectionsStatus: LoadStatus.success,
        inspections: [KitchenFoodInspection(id: 'fi1', mealDateKey: _todayKey, mealType: 'lunch', stage: 'ready')],
      ),
    );

    const report = KitchenReconciliationReport(
      dateKey: _todayKey,
      rows: [
        ReconciliationRow(
          classroomId: 'c1',
          className: 'Lớp Mầm 1',
          planned: 20,
          cooked: 20,
          delivered: 19,
          received: 19,
        ),
      ],
      stockMovements: [
        ReconciliationStockMovement(ingredientId: 'ing1', ingredientName: 'Gạo ST25', unit: 'kg', exported: 5),
      ],
      safety: [ReconciliationSafetyStatus(mealType: 'lunch', dishes: 3, ready: true)],
      totalPlanned: 20,
      totalCooked: 20,
      totalDelivered: 19,
      totalReceived: 19,
      hasVariance: true,
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showCloseReconciliationSheet(ctx, bloc: dailyBloc, report: report),
                  child: const Text('Mở CH10'),
                ),
                ElevatedButton(
                  onPressed: () => showChefKitchenHistorySheet(ctx, bloc: histBloc),
                  child: const Text('Mở CH11'),
                ),
                ElevatedButton(
                  onPressed: () => showChefIngredientDetailSheet(
                    ctx,
                    ingredientId: 'empty_ing',
                    fallbackName: 'Gia vị muối',
                    state: invState,
                  ),
                  child: const Text('Mở CH07 rỗng'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở CH10'));
    await tester.pumpAndSettle();
    expect(find.text('Đối chiếu suất theo lớp (1 lớp)'), findsOneWidget);
    expect(find.text('Gạo ST25'), findsOneWidget);
    expect(find.text('Trượt để chốt đối soát cuối ngày'), findsOneWidget);
    Navigator.of(tester.element(find.text('Chốt đối soát suất ăn cuối ngày'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở CH11'));
    await tester.pumpAndSettle();
    expect(find.text('Lịch sử bếp (chỉ đọc)'), findsOneWidget);
    expect(find.textContaining('Thịt thăn heo'), findsOneWidget);
    await tester.tap(find.text('Kiểm thực 3 bước'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hoàn tất 3 bước'), findsOneWidget);
    Navigator.of(tester.element(find.text('Lịch sử bếp (chỉ đọc)'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở CH07 rỗng'));
    await tester.pumpAndSettle();
    expect(find.textContaining('không hiển thị hạn sử dụng giả định'), findsOneWidget);
  });

  test('F-25 P1-4: snapToMonday chuẩn hóa UTC về giờ trường UTC+7 và không lệch tuần', () {
    // 2026-12-06 18:00 UTC == 2026-12-07 01:00 ICT (Thứ Hai)
    final monday = snapToMonday(DateTime.utc(2026, 12, 6, 18, 0));
    expect(monday, DateTime(2026, 12, 7));
  });

  testWidgets('F-25 P1-4: ChefMenuEditorSheet bảo toàn món phụ, Thứ Bảy và giữ nguyên draft khi lưu thất bại', (
    tester,
  ) async {
    final bloc = _MockChefMenusBloc();
    final states = StreamController<ChefMenusState>.broadcast();
    when(() => bloc.state).thenReturn(const ChefMenusState(status: LoadStatus.success));
    whenListen(bloc, states.stream, initialState: const ChefMenusState(status: LoadStatus.success));

    const existing = KitchenWeeklyMenu(
      id: 'm1',
      classroomId: 'c1',
      className: 'Lớp Mầm 1',
      weekNumber: 49,
      days: [
        KitchenMenuDay(
          dayOfWeek: 'monday',
          breakfast: KitchenMenuMeal(
            items: [
              KitchenMenuMealItem(dishId: 'd1', dishName: 'Phở gà', calories: 250),
              KitchenMenuMealItem(dishId: 'd2', dishName: 'Sữa hạt', calories: 120),
            ],
          ),
        ),
        KitchenMenuDay(
          dayOfWeek: 'saturday',
          breakfast: KitchenMenuMeal(
            items: [KitchenMenuMealItem(dishId: 'd3', dishName: 'Bánh cuốn', calories: 220)],
          ),
        ),
      ],
    );
    const dishes = [
      KitchenDish(id: 'd1', name: 'Phở gà', category: 'breakfast', calories: 250),
      KitchenDish(id: 'd2', name: 'Sữa hạt', category: 'beverage', calories: 120),
      KitchenDish(id: 'd3', name: 'Bánh cuốn', category: 'breakfast', calories: 220),
    ];

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showChefMenuEditorSheet(
                ctx,
                bloc: bloc,
                classroomId: 'c1',
                classroomName: 'Lớp Mầm 1',
                dishes: dishes,
                existing: existing,
              ),
              child: const Text('Mở sửa thực đơn'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở sửa thực đơn'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lưu thực đơn'));
    await tester.tap(find.text('Lưu thực đơn'));
    await tester.pump();

    final captured = verify(() => bloc.add(captureAny())).captured.single as ChefMenuUpdated;
    final mon = captured.days.firstWhere((d) => d.dayOfWeek == 'monday');
    expect(mon.breakfast.items.map((e) => e.dishId).toList(), ['d1', 'd2']);
    final sat = captured.days.where((d) => d.dayOfWeek == 'saturday');
    expect(sat, hasLength(1));
    expect(sat.single.breakfast.items.single.dishId, 'd3');

    // Khi lưu thất bại -> sheet vẫn mở, giữ draft và hiện thông báo lỗi
    states.add(const ChefMenusState(submitStatus: SubmitStatus.failure, submitFailure: NetworkFailure()));
    await tester.pumpAndSettle();
    expect(find.text('Lưu thực đơn'), findsOneWidget);

    await states.close();
  });
}
