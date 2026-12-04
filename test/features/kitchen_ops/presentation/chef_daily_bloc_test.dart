import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_daily_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_menu_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_daily_bloc.dart';

class _MockKitchenOpsRepository extends Mock implements KitchenOpsRepository {}

const _dateKey = '2026-12-03';
final _fixedClock = DateTime.utc(2026, 12, 3, 2, 0);

const _samplePlan = DailyServingPlan(
  dateKey: _dateKey,
  totalEnrolledStudents: 25,
  totalStudentsPresent: 22,
  totalRecommendedServings: 22,
  classBreakdown: [
    ClassroomServingPlan(
      classroomId: 'c1',
      className: 'Lớp Mầm 1',
      totalEnrolledStudents: 25,
      actualPresentStudents: 22,
      recommendedServings: 22,
    ),
  ],
);

const _sampleOp = MealServingOperation(
  id: 'op1',
  dateKey: _dateKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
);

const _sampleRec = KitchenReconciliationReport(
  dateKey: _dateKey,
  totalPlanned: 22,
  totalCooked: 22,
  totalDelivered: 22,
  totalReceived: 22,
);

const _sampleAllergy = ClassroomAllergySummary(
  classroomId: 'c1',
  classroomName: 'Lớp Mầm 1',
  count: 2,
  blockedAllergens: ['crustacean'],
);

void main() {
  late _MockKitchenOpsRepository repo;

  setUp(() {
    repo = _MockKitchenOpsRepository();
    when(
      () => repo.getDailyServingPlan(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_samplePlan));
    when(
      () => repo.getServingOperations(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([_sampleOp]));
    when(
      () => repo.getReconciliation(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_sampleRec));
    when(
      () => repo.getClassroomDietaryAlerts(
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_sampleAllergy));
    when(
      () => repo.getMenus(
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
  });

  blocTest<ChefDailyBloc, ChefDailyState>(
    'ChefDailyLoaded tải song song kế hoạch, vận hành, đối soát và cảnh báo dị ứng lớp',
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    act: (bloc) => bloc.add(const ChefDailyLoaded(dateKey: _dateKey)),
    expect: () => [
      isA<ChefDailyState>()
          .having((s) => s.status, 'status', LoadStatus.loading)
          .having((s) => s.dateKey, 'dateKey', _dateKey),
      isA<ChefDailyState>()
          .having((s) => s.status, 'status', LoadStatus.success)
          .having((s) => s.totalPlanned, 'planned', 22)
          .having((s) => s.totalCooked, 'cooked', 22)
          .having((s) => s.totalAllergyStudents, 'allergyCount', 2),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'ChefDailyCookedRecorded gọi PUT cooked thành công và tải lại dữ liệu ngày',
    setUp: () {
      when(
        () => repo.recordCooked(classroomId: 'c1', dateKey: _dateKey, count: 22, note: ''),
      ).thenAnswer((_) async => const Result.success(_sampleOp));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefDailyState(status: LoadStatus.success, dateKey: _dateKey, servingPlan: _samplePlan),
    act: (bloc) => bloc.add(const ChefDailyCookedRecorded(classroomId: 'c1', count: 22)),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
      isA<ChefDailyState>()
          .having((s) => s.submitStatus, 'success', SubmitStatus.success)
          .having((s) => s.feedbackMessage, 'msg', contains('22 suất')),
      isA<ChefDailyState>().having((s) => s.status, 'reloaded', LoadStatus.success),
      isA<ChefDailyState>().having((s) => s.submitStatus, 'idle', SubmitStatus.idle),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'ChefDailyReconciliationClosed báo lỗi rõ khi backend trả 409 ConflictFailure',
    setUp: () {
      when(
        () => repo.closeReconciliation(dateKey: _dateKey, leftoverCookedCount: 0, disposedCookedCount: 0, note: ''),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Còn bữa ăn chưa hoàn tất kiểm thực')));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefDailyState(status: LoadStatus.success, dateKey: _dateKey, servingPlan: _samplePlan),
    act: (bloc) => bloc.add(const ChefDailyReconciliationClosed(leftoverCookedCount: 0, disposedCookedCount: 0)),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
      isA<ChefDailyState>()
          .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
          .having((s) => s.submitFailure?.message, 'message', contains('kiểm thực')),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'ChefDailyLoaded tải thực đơn hôm nay khi getMenus có lịch trùng ngày và không chặn khi getMenus lỗi',
    setUp: () {
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => Result.success([
          KitchenWeeklyMenu(
            id: 'm1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            weekNumber: 49,
            status: 'published',
            startDate: DateTime.utc(2026, 11, 30),
            endDate: DateTime.utc(2026, 12, 5),
            days: [
              KitchenMenuDay(
                dayOfWeek: 'thursday',
                date: DateTime.utc(2026, 12, 3),
                breakfast: const KitchenMenuMeal(items: [KitchenMenuMealItem(dishName: 'Cháo thịt bằm')]),
                lunch: const KitchenMenuLunch(
                  mainDishes: [KitchenMenuMealItem(dishName: 'Cá hồi áp chảo')],
                  soupDishes: [KitchenMenuMealItem(dishName: 'Canh bí đỏ')],
                ),
              ),
            ],
          ),
        ]),
      );
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    act: (bloc) => bloc.add(const ChefDailyLoaded(dateKey: _dateKey)),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.status, 'loading', LoadStatus.loading),
      isA<ChefDailyState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.activeMenu?.id, 'activeMenu', 'm1')
          .having((s) => s.todayMenuDay?.breakfast.summaryText, 'breakfast', 'Cháo thịt bằm'),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'ChefDailyLoaded vẫn tải kế hoạch suất ăn bình thường ngay cả khi getMenus thất bại',
    setUp: () {
      when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng tạm thời')));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    act: (bloc) => bloc.add(const ChefDailyLoaded(dateKey: _dateKey)),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.status, 'loading', LoadStatus.loading),
      isA<ChefDailyState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.totalPlanned, 'planned', 22)
          .having((s) => s.todayMenuDay, 'todayMenuDay', isNull),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'KHÔNG âm thầm bỏ qua lỗi getClassroomDietaryAlerts: ghi nhận failedAllergyClassroomIds/Names và cho phép thử lại',
    setUp: () {
      const twoClassPlan = DailyServingPlan(
        dateKey: _dateKey,
        totalRecommendedServings: 40,
        classBreakdown: [
          ClassroomServingPlan(
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            actualPresentStudents: 22,
            recommendedServings: 22,
            presentStudentIds: ['s1'],
          ),
          ClassroomServingPlan(
            classroomId: 'c2',
            className: 'Lớp Chồi 1',
            actualPresentStudents: 18,
            recommendedServings: 18,
            presentStudentIds: ['s2'],
          ),
        ],
      );
      when(
        () => repo.getDailyServingPlan(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(twoClassPlan));
      var c2Calls = 0;
      when(
        () => repo.getClassroomDietaryAlerts(
          classroomId: 'c2',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        c2Calls++;
        if (c2Calls == 1) return const Result.failure(NetworkFailure(message: 'Timeout dị ứng'));
        return const Result.success(ClassroomAllergySummary(classroomId: 'c2', classroomName: 'Lớp Chồi 1', count: 0));
      });
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    act: (bloc) async {
      bloc.add(const ChefDailyLoaded(dateKey: _dateKey));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ChefDailyAllergiesRetried());
    },
    expect: () => [
      isA<ChefDailyState>().having((s) => s.status, 'loading', LoadStatus.loading),
      isA<ChefDailyState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.allergyLoadFailed, 'allergyLoadFailed', isTrue)
          .having((s) => s.failedAllergyClassroomIds, 'failedIds', ['c2'])
          .having((s) => s.failedAllergyClassroomNames, 'failedNames', ['Lớp Chồi 1'])
          .having((s) => s.allergyByClass.containsKey('c1'), 'c1 loaded', isTrue),
      isA<ChefDailyState>()
          .having((s) => s.allergyLoadFailed, 'retried ok', isFalse)
          .having((s) => s.failedAllergyClassroomIds, 'cleared', isEmpty)
          .having((s) => s.allergyByClass.containsKey('c2'), 'c2 loaded', isTrue),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'F-25 P0-4: khi getServingOperations lỗi trên cùng ngày, giữ nguyên số suất đã nấu thay vì xóa về 0',
    setUp: () {
      when(
        () => repo.getServingOperations(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng ops')));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefDailyState(
      status: LoadStatus.success,
      dateKey: _dateKey,
      servingPlan: _samplePlan,
      operationsByClass: {'c1': _sampleOp},
      reconciliation: _sampleRec,
    ),
    act: (bloc) => bloc.add(const ChefDailyRefreshed()),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.status, 'refreshing', LoadStatus.refreshing),
      isA<ChefDailyState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.operationsByClass['c1']?.cookedCount, 'preserved cooked', 22)
          .having((s) => s.operationsFailure, 'operationsFailure', isA<NetworkFailure>()),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'F-25 P0-4: khi đổi ngày mà ops/reconciliation lỗi, xóa dữ liệu ngày cũ (không rò sang ngày mới)',
    setUp: () {
      when(
        () => repo.getDailyServingPlan(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          DailyServingPlan(
            dateKey: '2026-12-04',
            classBreakdown: [
              ClassroomServingPlan(
                classroomId: 'c1',
                className: 'Lớp Mầm 1',
                totalEnrolledStudents: 25,
                actualPresentStudents: 20,
                recommendedServings: 20,
              ),
            ],
          ),
        ),
      );
      when(
        () => repo.getServingOperations(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng ops')));
      when(
        () => repo.getReconciliation(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng rec')));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefDailyState(
      status: LoadStatus.success,
      dateKey: _dateKey,
      servingPlan: _samplePlan,
      operationsByClass: {'c1': _sampleOp},
      reconciliation: _sampleRec,
    ),
    act: (bloc) => bloc.add(const ChefDailyLoaded(dateKey: '2026-12-04')),
    expect: () => [
      isA<ChefDailyState>()
          .having((s) => s.status, 'loading', LoadStatus.loading)
          .having((s) => s.dateKey, 'new date', '2026-12-04')
          .having((s) => s.operationsByClass, 'cleared ops', isEmpty)
          .having((s) => s.reconciliation, 'cleared rec', isNull),
      isA<ChefDailyState>()
          .having((s) => s.status, 'success', LoadStatus.success)
          .having((s) => s.dateKey, 'new date', '2026-12-04')
          .having((s) => s.operationsByClass, 'still empty ops', isEmpty)
          .having((s) => s.reconciliation, 'still null rec', isNull)
          .having((s) => s.operationsFailure, 'operationsFailure', isA<NetworkFailure>()),
    ],
  );

  blocTest<ChefDailyBloc, ChefDailyState>(
    'F-25 P0-4: khi ghi nấu suất gặp TimeoutFailure, đặt writeRecoveryFailure để yêu cầu tải lại trước khi thử lại',
    setUp: () {
      when(
        () => repo.recordCooked(classroomId: 'c1', dateKey: _dateKey, count: 22, note: ''),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    },
    build: () => ChefDailyBloc(repo, clock: () => _fixedClock),
    seed: () => const ChefDailyState(status: LoadStatus.success, dateKey: _dateKey, servingPlan: _samplePlan),
    act: (bloc) => bloc.add(const ChefDailyCookedRecorded(classroomId: 'c1', count: 22)),
    expect: () => [
      isA<ChefDailyState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
      isA<ChefDailyState>()
          .having((s) => s.submitStatus, 'failure', SubmitStatus.failure)
          .having((s) => s.writeRecoveryFailure, 'writeRecoveryFailure', isA<TimeoutFailure>()),
    ],
  );
}
