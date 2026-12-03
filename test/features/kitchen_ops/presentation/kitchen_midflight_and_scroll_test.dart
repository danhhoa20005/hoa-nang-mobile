import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_allergy_directory_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_ingredient_detail_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_meal_dish_detail_sheet.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_servings_breakdown_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

Future<void> _expectZeroZoneErrors(Future<void> Function() body) async {
  final errors = <Object>[];
  await runZonedGuarded(() async {
    await body();
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }, (error, _) => errors.add(error));
  expect(errors, isEmpty);
}

void main() {
  late _MockKitchenOpsRepository repo;

  setUp(() {
    repo = _MockKitchenOpsRepository();
  });

  group('KitchenOps mid-flight close safety (100X-01)', () {
    test(
      'ChefMenusBloc: đóng giữa _onStarted, _onClassroomSelected và _onDishesFiltered không ném StateError',
      () async {
        final classesCompleter = Completer<Result<List<KitchenClassroomSummary>>>();
        final dishesCompleter = Completer<Result<List<KitchenDish>>>();
        final menusCompleter = Completer<Result<List<KitchenWeeklyMenu>>>();
        final alertsCompleter = Completer<Result<ClassroomAllergySummary>>();

        when(
          () => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) => classesCompleter.future);
        when(
          () => repo.getDishes(
            search: any(named: 'search'),
            category: any(named: 'category'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => dishesCompleter.future);
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => menusCompleter.future);
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => alertsCompleter.future);

        await _expectZeroZoneErrors(() async {
          final bloc = ChefMenusBloc(repo)
            ..add(const ChefMenusStarted())
            ..add(const ChefMenusClassroomSelected('c1'))
            ..add(const ChefDishesFiltered(search: 'cháo'));
          await Future<void>.delayed(Duration.zero);
          await bloc.close();

          classesCompleter.complete(const Result.success([KitchenClassroomSummary(id: 'c1', name: 'Mầm 1')]));
          dishesCompleter.complete(const Result.success(<KitchenDish>[]));
          menusCompleter.complete(const Result.success(<KitchenWeeklyMenu>[]));
          alertsCompleter.complete(
            const Result.success(ClassroomAllergySummary(classroomId: 'c1', classroomName: 'Mầm 1')),
          );
        });
      },
    );

    test('ChefDailyBloc & ChefSafetyInventoryBloc: đóng giữa load và ghi không ném StateError', () async {
      final planCompleter = Completer<Result<DailyServingPlan>>();
      final safetyCompleter = Completer<Result<KitchenSafetyDayReport>>();
      final cookedCompleter = Completer<Result<MealServingOperation>>();
      final disposeCompleter = Completer<Result<KitchenInventoryLot>>();

      when(
        () => repo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => planCompleter.future);
      when(
        () => repo.getServingOperations(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getReconciliation(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(KitchenReconciliationReport(dateKey: '2026-12-03')));
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getSafetyDay(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => safetyCompleter.future);
      when(
        () => repo.getFoodSamples(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
      when(
        () => repo.getInventory(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getIngredients(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getKitchenRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getProcurementItems(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getProcurementRequests(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getSuppliers(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getEquipments(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.recordCooked(
          classroomId: any(named: 'classroomId'),
          dateKey: any(named: 'dateKey'),
          count: any(named: 'count'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) => cookedCompleter.future);
      when(
        () => repo.disposeInventoryLot(
          lotId: any(named: 'lotId'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) => disposeCompleter.future);

      await _expectZeroZoneErrors(() async {
        // 1. Restartable loads closed mid-flight while Completers are pending
        final loadDaily = ChefDailyBloc(repo)..add(const ChefDailyLoaded(dateKey: '2026-12-03'));
        final loadSafety = ChefSafetyInventoryBloc(repo)..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-03'));
        await Future<void>.delayed(Duration.zero);
        await loadDaily.close();
        await loadSafety.close();
        planCompleter.complete(const Result.success(DailyServingPlan(dateKey: '2026-12-03')));
        safetyCompleter.complete(const Result.success(KitchenSafetyDayReport(dateKey: '2026-12-03')));

        // 2. Droppable writes completing while closing
        final dailyBloc = ChefDailyBloc(repo)..add(const ChefDailyCookedRecorded(classroomId: 'c1', count: 20));
        final safetyBloc = ChefSafetyInventoryBloc(repo)
          ..add(const ChefInventoryDisposed(lotId: 'lot-1', reason: 'Hết hạn'));
        await Future<void>.delayed(Duration.zero);
        final closeDaily = dailyBloc.close();
        final closeSafety = safetyBloc.close();
        cookedCompleter.complete(
          const Result.success(
            MealServingOperation(
              id: 'op1',
              dateKey: '2026-12-03',
              classroomId: 'c1',
              plannedAtCook: 20,
              cookedCount: 20,
            ),
          ),
        );
        disposeCompleter.complete(
          const Result.success(
            KitchenInventoryLot(
              id: 'lot-1',
              ingredientId: 'ing-1',
              ingredientName: 'Gạo ST25',
              batchNumber: 'LO-01',
              quantity: 0,
              unit: 'kg',
              status: 'disposed',
            ),
          ),
        );
        await Future.wait([closeDaily, closeSafety]);
      });
    });
  });

  group('KitchenOps scroll & localization safety (100X-02 / UX-03)', () {
    test('KitchenSupplier.statusLabel Việt hóa mọi trạng thái hợp tác', () {
      const inactive = KitchenSupplier(id: 's1', name: 'NCC A', code: 'A', phone: '0901', status: 'inactive');
      const suspended = KitchenSupplier(id: 's2', name: 'NCC B', code: 'B', phone: '0902', status: 'suspended');
      const active = KitchenSupplier(id: 's3', name: 'NCC C', code: 'C', phone: '0903', status: 'active');
      expect(inactive.statusLabel, 'Ngừng hợp tác');
      expect(suspended.statusLabel, 'Tạm ngưng');
      expect(active.statusLabel, 'Đang hợp tác');
    });

    testWidgets('5 modal bếp cuộn mượt không dùng shrinkWrap: true và không overflow', (tester) async {
      final alerts = List<KitchenDietaryAlert>.generate(
        25,
        (i) => KitchenDietaryAlert(
          studentId: 'st-$i',
          studentName: 'Bé Dị Ứng $i',
          allergies: const [KitchenAllergyItem(allergen: 'egg', severity: 'severe')],
        ),
      );
      final classes = List<ClassroomServingPlan>.generate(
        14,
        (i) => ClassroomServingPlan(
          classroomId: 'c-$i',
          className: 'Lớp Số $i',
          totalEnrolledStudents: 25,
          actualPresentStudents: 24,
          recommendedServings: 24,
          attendanceComplete: true,
        ),
      );
      final dailyState = ChefDailyState(
        status: LoadStatus.success,
        dateKey: '2026-12-03',
        servingPlan: DailyServingPlan(dateKey: '2026-12-03', totalRecommendedServings: 336, classBreakdown: classes),
        allergyByClass: {
          'c-0': ClassroomAllergySummary(classroomId: 'c-0', classroomName: 'Lớp Số 0', count: 25, alerts: alerts),
        },
      );
      const dish = KitchenDish(
        id: 'd-1',
        name: 'Cháo cá hồi bí đỏ',
        category: 'main',
        servingSizeGram: 220,
        calories: 320,
        protein: 18,
        recipe: 'Nấu nhừ gạo ST25 với bí đỏ hấp và cá hồi áp chảo.',
      );
      const menu = KitchenWeeklyMenu(id: 'm-1', classroomId: 'c-0', className: 'Lớp Số 0', weekNumber: 49);
      const day = KitchenMenuDay(
        dayOfWeek: 'monday',
        breakfast: KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Cháo cá hồi bí đỏ')]),
        lunch: KitchenMenuLunch(mainDishes: [KitchenMenuMealItem(dishName: 'Thịt kho trứng')]),
      );
      const safetyState = ChefSafetyInventoryState(
        status: LoadStatus.success,
        ingredients: [KitchenIngredient(id: 'ing-1', name: 'Gạo ST25', code: 'GAO-01', category: 'grain', unit: 'kg')],
      );

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => Wrap(
                children: [
                  ElevatedButton(
                    onPressed: () => showChefAllergyDirectorySheet(ctx, state: dailyState),
                    child: const Text('Allergy'),
                  ),
                  ElevatedButton(
                    onPressed: () => showChefServingsBreakdownSheet(ctx, state: dailyState),
                    child: const Text('Servings'),
                  ),
                  ElevatedButton(
                    onPressed: () => showChefDishDetailSheet(ctx, dish: dish),
                    child: const Text('Dish'),
                  ),
                  ElevatedButton(
                    onPressed: () => showChefMenuDayDetailSheet(ctx, menu: menu, day: day, dishes: const [dish]),
                    child: const Text('MenuDay'),
                  ),
                  ElevatedButton(
                    onPressed: () => showChefIngredientDetailSheet(
                      ctx,
                      ingredientId: 'ing-1',
                      fallbackName: 'Gạo ST25',
                      state: safetyState,
                    ),
                    child: const Text('Ingredient'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 1. Sổ dị ứng: ListView ảo hóa (shrinkWrap == false) và cuộn tới bé thứ 24
      await tester.tap(find.text('Allergy'));
      await tester.pumpAndSettle();
      final allergyList = tester.widget<ListView>(find.byType(ListView).last);
      expect(allergyList.shrinkWrap, isFalse);
      await tester.scrollUntilVisible(find.text('Bé Dị Ứng 24'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Bé Dị Ứng 24'), findsOneWidget);
      Navigator.of(tester.element(find.text('Bé Dị Ứng 24'))).pop();
      await tester.pumpAndSettle();

      // 2. Bảng suất ăn theo lớp: cuộn mượt tới Lớp Số 13
      await tester.tap(find.text('Servings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Lớp Số 13'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Lớp Số 13'), findsOneWidget);
      Navigator.of(tester.element(find.text('Lớp Số 13'))).pop();
      await tester.pumpAndSettle();

      // 3-5. Chi tiết món, chi tiết ngày, chi tiết nguyên liệu mở sạch không dùng shrinkWrap
      for (final (btn, expected) in [
        ('Dish', 'Cháo cá hồi bí đỏ'),
        ('MenuDay', 'Bữa trưa (4 nhóm món)'),
        ('Ingredient', 'Gạo ST25'),
      ]) {
        await tester.tap(find.text(btn));
        await tester.pumpAndSettle();
        expect(find.text(expected), findsOneWidget);
        expect(find.byType(ListView), findsNothing);
        Navigator.of(tester.element(find.text(expected))).pop();
        await tester.pumpAndSettle();
      }
    });
  });
}
