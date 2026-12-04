import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_kitchen_history_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_menus_bloc.dart';

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

const _classrooms = [KitchenClassroomSummary(id: 'c1', name: 'Lớp Mầm 1')];
const _menu = KitchenWeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Lớp Mầm 1', weekNumber: 49);
final _fixedClock = DateTime.utc(2026, 12, 3, 2, 0);

void main() {
  late _MockKitchenOpsRepository repo;

  setUp(() {
    repo = _MockKitchenOpsRepository();
    when(
      () => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_classrooms));
    when(
      () => repo.getDishes(
        search: any(named: 'search'),
        category: any(named: 'category'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(<KitchenDish>[]));
    when(
      () => repo.getMenus(
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([_menu]));
  });

  group('ChefMenusBloc allergy failure safety', () {
    blocTest<ChefMenusBloc, ChefMenusState>(
      'ghi nhận allergyLoadFailed=true khi getClassroomDietaryAlerts thất bại thay vì bỏ qua im lặng',
      setUp: () {
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: 'c1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất kết nối')));
      },
      build: () => ChefMenusBloc(repo),
      act: (bloc) => bloc.add(const ChefMenusStarted()),
      expect: () => [
        isA<ChefMenusState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<ChefMenusState>().having((s) => s.selectedClassroomId, 'selectedClass', 'c1'),
        isA<ChefMenusState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.allergyLoadFailed, 'allergyLoadFailed', isTrue)
            .having((s) => s.failedAllergyClassroomIds, 'failedIds', ['c1'])
            .having((s) => s.failedAllergyClassroomNames, 'failedNames', ['Lớp Mầm 1'])
            .having((s) => s.dietaryAlerts, 'alerts null', isNull),
      ],
    );

    test(
      'F-25 P0-2: chặn race cross-bucket giữa ChefMenusStarted (lớp A) và ChefMenusClassroomSelected (lớp B)',
      () async {
        final c1Menus = Completer<Result<List<KitchenWeeklyMenu>>>();
        final c1Alerts = Completer<Result<ClassroomAllergySummary>>();
        final c2Menus = Completer<Result<List<KitchenWeeklyMenu>>>();
        final c2Alerts = Completer<Result<ClassroomAllergySummary>>();

        when(() => repo.getKitchenClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            KitchenClassroomSummary(id: 'c1', name: 'Lớp Mầm 1'),
            KitchenClassroomSummary(id: 'c2', name: 'Lớp Chồi 1'),
          ]),
        );
        when(
          () => repo.getMenus(
            classroomId: 'c1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => c1Menus.future);
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: 'c1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => c1Alerts.future);
        when(
          () => repo.getMenus(
            classroomId: 'c2',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => c2Menus.future);
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: 'c2',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => c2Alerts.future);

        final bloc = ChefMenusBloc(repo);
        // Bucket 1: ChefMenusStarted bắt đầu tải lớp đầu tiên c1 (chậm)
        bloc.add(const ChefMenusStarted());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        // Bucket 2: Người dùng chọn nhanh sang lớp c2 trong lúc c1 còn đang bay
        bloc.add(const ChefMenusClassroomSelected('c2'));
        await Future<void>.delayed(Duration.zero);

        // Lớp B hoàn tất trước với cảnh báo dị ứng đậu phộng
        c2Menus.complete(
          const Result.success([
            KitchenWeeklyMenu(id: 'm2', classroomId: 'c2', className: 'Lớp Chồi 1', weekNumber: 49),
          ]),
        );
        c2Alerts.complete(
          const Result.success(
            ClassroomAllergySummary(
              classroomId: 'c2',
              classroomName: 'Lớp Chồi 1',
              count: 1,
              blockedAllergens: ['peanut'],
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Response trễ của lớp A (không có dị ứng) hoàn tất sau -> tuyệt đối KHÔNG được ghi đè lớp B!
        c1Menus.complete(const Result.success([_menu]));
        c1Alerts.complete(
          const Result.success(ClassroomAllergySummary(classroomId: 'c1', classroomName: 'Lớp Mầm 1', count: 0)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.selectedClassroomId, 'c2');
        expect(bloc.state.dietaryAlerts?.classroomId, 'c2');
        expect(bloc.state.dietaryAlerts?.blockedAllergens, ['peanut']);
        expect(bloc.state.menus.single.id, 'm2');
        await bloc.close();
      },
    );

    blocTest<ChefMenusBloc, ChefMenusState>(
      'F-25 P0-4/P1-4: ChefDishesFiltered phơi bày dishesFailure khi lỗi và ChefMenusRefreshed luôn emit loading',
      setUp: () {
        when(
          () => repo.getDishes(
            search: 'cá',
            category: any(named: 'category'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi lọc món')));
        when(
          () => repo.getClassroomDietaryAlerts(
            classroomId: 'c1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(ClassroomAllergySummary(classroomId: 'c1', classroomName: 'Lớp Mầm 1')),
        );
      },
      build: () => ChefMenusBloc(repo),
      act: (bloc) async {
        bloc.add(const ChefMenusRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const ChefDishesFiltered(search: 'cá'));
      },
      expect: () => [
        isA<ChefMenusState>().having((s) => s.status, 'loading before await', LoadStatus.loading),
        isA<ChefMenusState>().having((s) => s.selectedClassroomId, 'c1', 'c1'),
        isA<ChefMenusState>().having((s) => s.status, 'success', LoadStatus.success),
        isA<ChefMenusState>().having((s) => s.dishSearch, 'search', 'cá'),
        isA<ChefMenusState>().having((s) => s.dishesFailure, 'dishesFailure exposed', isA<NetworkFailure>()),
      ],
    );
  });

  group('ChefKitchenHistoryBloc (CH11)', () {
    blocTest<ChefKitchenHistoryBloc, ChefKitchenHistoryState>(
      'tải giao dịch kho theo type/startDate/endDate và truyền đủ query xuống repository',
      setUp: () {
        when(
          () => repo.getInventoryTransactions(
            type: 'export',
            startDate: '2026-12-01',
            endDate: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            KitchenInventoryTransaction(
              id: 'tx1',
              type: 'export',
              ingredientId: 'ing1',
              ingredientName: 'Gạo ST25',
              quantity: 5,
              unit: 'kg',
            ),
          ]),
        );
      },
      build: () => ChefKitchenHistoryBloc(repo, clock: () => _fixedClock),
      act: (bloc) => bloc.add(
        const ChefKitchenHistoryTransactionsLoaded(type: 'export', startDate: '2026-12-01', endDate: '2026-12-03'),
      ),
      expect: () => [
        isA<ChefKitchenHistoryState>()
            .having((s) => s.txStatus, 'loading', LoadStatus.loading)
            .having((s) => s.txTypeFilter, 'type', 'export'),
        isA<ChefKitchenHistoryState>()
            .having((s) => s.txStatus, 'success', LoadStatus.success)
            .having((s) => s.transactions.length, 'count', 1),
      ],
    );

    blocTest<ChefKitchenHistoryBloc, ChefKitchenHistoryState>(
      'tải lịch sử sổ kiểm thực 3 bước (chỉ đọc), mẫu lưu 24h và đối soát ngày',
      setUp: () {
        when(() => repo.getFoodInspections(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            KitchenFoodInspection(id: 'fi1', mealDateKey: '2026-12-03', mealType: 'lunch', stage: 'ready'),
          ]),
        );
        when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            KitchenFoodSample(id: 's1', sampleCode: 'MAU-01', mealType: 'lunch', dishName: 'Cá hồi'),
          ]),
        );
        when(
          () => repo.getReconciliation(
            dateKey: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenReconciliationReport(
              dateKey: '2026-12-03',
              rows: [ReconciliationRow(classroomId: 'c1', className: 'Lớp Mầm 1', planned: 20, cooked: 20)],
            ),
          ),
        );
      },
      build: () => ChefKitchenHistoryBloc(repo, clock: () => _fixedClock),
      act: (bloc) async {
        bloc.add(const ChefKitchenHistoryInspectionsLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChefKitchenHistorySamplesLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChefKitchenHistoryReconciliationLoaded(dateKey: '2026-12-03'));
      },
      verify: (_) {
        verify(() => repo.getFoodInspections(cancellation: any(named: 'cancellation'))).called(1);
        verify(() => repo.getFoodSamples(cancellation: any(named: 'cancellation'))).called(1);
        verify(
          () => repo.getReconciliation(
            dateKey: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
      expect: () => [
        isA<ChefKitchenHistoryState>().having((s) => s.inspectionsStatus, 'insp loading', LoadStatus.loading),
        isA<ChefKitchenHistoryState>()
            .having((s) => s.inspectionsStatus, 'insp ok', LoadStatus.success)
            .having((s) => s.inspections.length, 'insp count', 1),
        isA<ChefKitchenHistoryState>().having((s) => s.samplesStatus, 'samples loading', LoadStatus.loading),
        isA<ChefKitchenHistoryState>()
            .having((s) => s.samplesStatus, 'samples ok', LoadStatus.success)
            .having((s) => s.samples.length, 'samples count', 1),
        isA<ChefKitchenHistoryState>().having((s) => s.reconciliationStatus, 'rec loading', LoadStatus.loading),
        isA<ChefKitchenHistoryState>()
            .having((s) => s.reconciliationStatus, 'rec ok', LoadStatus.success)
            .having((s) => s.reconciliation?.rows.length, 'rec count', 1),
      ],
    );
  });
}
