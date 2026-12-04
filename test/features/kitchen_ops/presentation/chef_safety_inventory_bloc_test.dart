import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

const _dateKey = '2026-12-03';
final _fixedClock = DateTime.utc(2026, 12, 3, 2, 0);

const _safetyDay = KitchenSafetyDayReport(
  dateKey: _dateKey,
  expectedByMeal: {
    'lunch': ['Cá hồi áp chảo'],
  },
);

const _sampleLot = KitchenInventoryLot(
  id: 'lot1',
  ingredientId: 'ing1',
  ingredientName: 'Thịt heo',
  batchNumber: 'LOT-001',
  quantity: 5,
  unit: 'kg',
);

const _sampleInspection = KitchenFoodInspection(
  id: 'insp1',
  mealDateKey: _dateKey,
  mealType: 'lunch',
  stage: 'raw_checked',
);

const _sampleFood = KitchenFoodSample(
  id: 'smp1',
  sampleCode: 'MAU-01',
  mealType: 'lunch',
  dishName: 'Cá hồi áp chảo',
  storageFridge: 'Tủ 01',
);

void main() {
  late _MockKitchenOpsRepository repo;

  setUpAll(() {
    registerFallbackValue(KitchenMealSlot.lunch);
  });

  setUp(() {
    repo = _MockKitchenOpsRepository();
    when(
      () => repo.getSafetyDay(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_safetyDay));
    when(
      () => repo.getFoodSamples(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_sampleFood]));
    when(
      () => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(KitchenInventoryAlerts()));
    when(
      () => repo.getInventory(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_sampleLot]));
    when(
      () => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(<KitchenInventoryTransaction>[]));
    when(
      () => repo.getIngredients(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(<KitchenIngredient>[]));
    when(
      () => repo.getKitchenRequests(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(<KitchenRequest>[]));
    when(
      () => repo.getProcurementItems(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
    when(
      () => repo.getProcurementRequests(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN')));
    when(
      () => repo.getSuppliers(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(<KitchenSupplier>[]));
    when(
      () => repo.getEquipments(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(<KitchenEquipment>[]));
  });

  blocTest<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
    'tải ATTP & Kho FEFO thành công và hạ procurementAvailable=false khi phân hệ mua sắm tắt',
    build: () => ChefSafetyInventoryBloc(repo, clock: () => _fixedClock),
    act: (bloc) => bloc.add(const ChefSafetyInventoryLoaded(dateKey: _dateKey)),
    expect: () => [
      isA<ChefSafetyInventoryState>().having((s) => s.status, 'loading', LoadStatus.loading),
      isA<ChefSafetyInventoryState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.inventoryLots.length, 'lots', 1)
          .having((s) => s.foodSamples.length, 'samples', 1)
          .having((s) => s.procurementAvailable, 'procurementAvailable', isFalse),
    ],
  );

  blocTest<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
    'ChefSafetyStepSubmitted ghi nhận kiểm thực Bước 1 và làm mới dữ liệu',
    setUp: () {
      when(
        () => repo.recordSafetyStep(
          dateKey: _dateKey,
          mealType: KitchenMealSlot.lunch,
          step: 1,
          checks: any(named: 'checks'),
          note: '',
        ),
      ).thenAnswer((_) async => const Result.success(_sampleInspection));
    },
    build: () => ChefSafetyInventoryBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefSafetyInventoryState(status: LoadStatus.success, dateKey: _dateKey),
    act: (bloc) => bloc.add(
      const ChefSafetyStepSubmitted(
        mealType: KitchenMealSlot.lunch,
        step: 1,
        checks: {'sourceVerified': true, 'packagingPassed': true, 'sensoryPassed': true},
      ),
    ),
    expect: () => [
      isA<ChefSafetyInventoryState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
      isA<ChefSafetyInventoryState>()
          .having((s) => s.submitStatus, 'success', SubmitStatus.success)
          .having((s) => s.feedbackMessage, 'msg', contains('Bước 1')),
      isA<ChefSafetyInventoryState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      isA<ChefSafetyInventoryState>().having((s) => s.submitStatus, 'idle', SubmitStatus.idle),
    ],
  );

  blocTest<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
    'ChefFoodSampleDisposed giữ nguyên thông điệp lỗi 409 khi chưa đủ 24 giờ',
    setUp: () {
      when(() => repo.disposeFoodSample(sampleId: 'smp1', status: 'disposed_normal', notes: '')).thenAnswer(
        (_) async => const Result.failure(ConflictFailure(message: 'Chỉ được hủy mẫu bình thường sau ít nhất 24 giờ')),
      );
    },
    build: () => ChefSafetyInventoryBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefSafetyInventoryState(status: LoadStatus.success, dateKey: _dateKey),
    act: (bloc) => bloc.add(const ChefFoodSampleDisposed(sampleId: 'smp1', status: 'disposed_normal')),
    expect: () => [
      isA<ChefSafetyInventoryState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
      isA<ChefSafetyInventoryState>()
          .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
          .having((s) => s.submitFailure?.message, 'msg', contains('24 giờ')),
    ],
  );

  blocTest<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
    'ghi nhận trung thực partialLoadErrors khi cảnh báo kho hoặc danh mục nguyên liệu tải lỗi',
    setUp: () {
      when(
        () => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(
        () => repo.getIngredients(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: '500')));
    },
    build: () => ChefSafetyInventoryBloc(repo, clock: () => _fixedClock),
    act: (bloc) => bloc.add(const ChefSafetyInventoryLoaded(dateKey: _dateKey)),
    expect: () => [
      isA<ChefSafetyInventoryState>().having((s) => s.status, 'loading', LoadStatus.loading),
      isA<ChefSafetyInventoryState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.hasPartialLoadErrors, 'hasPartialLoadErrors', isTrue)
          .having((s) => s.partialLoadErrors, 'errors', containsAll(['Cảnh báo kho FEFO', 'Danh mục nguyên liệu'])),
    ],
  );

  blocTest<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
    'F-25 P1-4: đổi ngày sang ngày mới khi getSafetyDay lỗi phải xóa safetyDay ngày cũ',
    setUp: () {
      when(
        () => repo.getSafetyDay(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng ATTP')));
    },
    build: () => ChefSafetyInventoryBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefSafetyInventoryState(
      status: LoadStatus.success,
      dateKey: _dateKey,
      safetyDay: _safetyDay,
      inventoryLots: [_sampleLot],
    ),
    act: (bloc) => bloc.add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-04')),
    expect: () => [
      isA<ChefSafetyInventoryState>()
          .having((s) => s.status, 'loading', LoadStatus.loading)
          .having((s) => s.dateKey, 'new date', '2026-12-04')
          .having((s) => s.safetyDay, 'cleared safetyDay', isNull),
      isA<ChefSafetyInventoryState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.dateKey, 'new date', '2026-12-04')
          .having((s) => s.safetyDay, 'still null safetyDay', isNull)
          .having((s) => s.hasPartialLoadErrors, 'hasPartialLoadErrors', isTrue),
    ],
  );
}
