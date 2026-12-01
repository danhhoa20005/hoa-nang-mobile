import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';

class _MockNutritionRepo extends Mock implements NutritionRepository {}

final _now = DateTime.utc(2026, 11, 18, 2, 0); // 09:00 giờ VN (2026-11-18)
const _todayKey = '2026-11-18';

const _menuC1 = WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Mầm 1', weekNumber: 47);
const _menuC2 = WeeklyMenu(id: 'm2', classroomId: 'c2', className: 'Chồi 1', weekNumber: 47);
const _alertsC1 = ClassroomDietaryAlerts(
  classroomName: 'Mầm 1',
  count: 1,
  blockedAllergens: ['shrimp'],
  alerts: [StudentDietaryAlert(studentId: 's1', studentName: 'Bé A')],
);

final _servingDeliveredC1 = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 18, 3, 30),
);

final _servingConfirmedC1 = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 18, 3, 30),
  receivedCount: 20,
  receivedAt: DateTime.utc(2026, 11, 18, 3, 45),
);

final _servingReloadedC1 = MealServingRecord(
  id: 'ms-1',
  dateKey: _todayKey,
  classroomId: 'c1',
  plannedAtCook: 22,
  cookedCount: 22,
  deliveredCount: 20,
  deliveredAt: DateTime.utc(2026, 11, 18, 3, 30),
  receivedCount: 20,
  receivedAt: DateTime.utc(2026, 11, 18, 3, 46),
);

void main() {
  late _MockNutritionRepo repo;

  setUp(() => repo = _MockNutritionRepo());

  NutritionBloc build({DateTime Function()? clock}) => NutritionBloc(
    getWeeklyMenus: GetWeeklyMenus(repo),
    getDietaryAlerts: GetClassroomDietaryAlerts(repo),
    getMealServings: GetMealServings(repo),
    confirmMealReceived: ConfirmMealReceived(repo),
    clock: clock ?? () => _now,
  );

  group('NutritionBloc', () {
    blocTest<NutritionBloc, NutritionState>(
      'phụ huynh lọc khớp classroomId của con, fallback tất cả và không gọi API suất ăn',
      setUp: () => when(
        () => repo.getMenus(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([_menuC1, _menuC2])),
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c99', isTeacher: false)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c99', isTeacher: false),
        NutritionState(
          status: LoadStatus.success,
          classroomId: 'c99',
          isTeacher: false,
          menus: const [_menuC1, _menuC2],
          selectedMenuId: 'm1',
          lastUpdated: _now,
        ),
      ],
      verify: (_) {
        verifyNever(() => repo.getClassroomDietaryAlerts(any(), cancellation: any(named: 'cancellation')));
        verifyNever(
          () => repo.getMealServings(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'giáo viên lọc đúng lớp, tải cảnh báo dị ứng và suất ăn hôm nay song song',
      setUp: () {
        when(
          () => repo.getMenus(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_menuC1, _menuC2]));
        when(
          () => repo.getClassroomDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_alertsC1));
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success([_servingDeliveredC1]));
      },
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true)),
      expect: () => [
        const NutritionState(
          status: LoadStatus.loading,
          classroomId: 'c1',
          isTeacher: true,
          servingStatus: LoadStatus.loading,
          servingDateKey: _todayKey,
        ),
        NutritionState(
          status: LoadStatus.success,
          classroomId: 'c1',
          isTeacher: true,
          menus: const [_menuC1],
          selectedMenuId: 'm1',
          dietaryAlerts: _alertsC1,
          servingStatus: LoadStatus.success,
          mealServing: _servingDeliveredC1,
          servingDateKey: _todayKey,
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<NutritionBloc, NutritionState>(
      'lỗi tải suất ăn KHÔNG làm mất thực đơn của giáo viên',
      setUp: () {
        when(
          () => repo.getMenus(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_menuC1]));
        when(
          () => repo.getClassroomDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_alertsC1));
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      },
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true)),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.menus, const [_menuC1]);
        expect(b.state.servingStatus, LoadStatus.failure);
        expect(b.state.servingFailure, const NetworkFailure());
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'giáo viên đổi lớp → hủy request cũ (stale scope)',
      setUp: () {
        when(() => repo.getMenus(cancellation: any(named: 'cancellation'))).thenAnswer((inv) async {
          final cancel = inv.namedArguments[#cancellation] as Cancellation?;
          await Future<void>.delayed(const Duration(milliseconds: 30));
          if (cancel?.isCancelled ?? false) return const Result.failure(CancelledFailure());
          return const Result.success([_menuC1, _menuC2]);
        });
        when(
          () => repo.getClassroomDietaryAlerts(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(ClassroomDietaryAlerts(classroomName: 'Chồi 1', count: 0)));
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      act: (b) async {
        b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        b.add(const NutritionRequested(classroomId: 'c2', isTeacher: true));
      },
      wait: const Duration(milliseconds: 80),
      expect: () => [
        const NutritionState(
          status: LoadStatus.loading,
          classroomId: 'c1',
          isTeacher: true,
          servingStatus: LoadStatus.loading,
          servingDateKey: _todayKey,
        ),
        const NutritionState(
          status: LoadStatus.loading,
          classroomId: 'c2',
          isTeacher: true,
          servingStatus: LoadStatus.loading,
          servingDateKey: _todayKey,
        ),
        NutritionState(
          status: LoadStatus.success,
          classroomId: 'c2',
          isTeacher: true,
          menus: const [_menuC2],
          selectedMenuId: 'm2',
          dietaryAlerts: const ClassroomDietaryAlerts(classroomName: 'Chồi 1', count: 0),
          servingStatus: LoadStatus.empty,
          servingDateKey: _todayKey,
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<NutritionBloc, NutritionState>(
      'xác nhận nhận suất lệch số lượng mà không có ghi chú → bị chặn không gọi API',
      build: build,
      seed: () => NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: const [_menuC1],
        servingStatus: LoadStatus.success,
        mealServing: _servingDeliveredC1,
        servingDateKey: _todayKey,
      ),
      act: (b) => b.add(const NutritionMealReceiptSubmitted(count: 19, note: '   ')),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.failure);
        expect(b.state.submitFailure, isA<ValidationFailure>());
        expect(b.state.mealServing?.isReceived, isFalse);
        verifyNever(
          () => repo.confirmMealReceived(
            classroomId: any(named: 'classroomId'),
            dateKey: any(named: 'dateKey'),
            count: any(named: 'count'),
            note: any(named: 'note'),
          ),
        );
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'xác nhận nhận suất hợp lệ (non-optimistic) đợi 200 rồi reload lại từ server',
      build: build,
      seed: () => NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: const [_menuC1],
        servingStatus: LoadStatus.success,
        mealServing: _servingDeliveredC1,
        servingDateKey: _todayKey,
      ),
      act: (b) async {
        final completer = Completer<Result<MealServingRecord>>();
        when(
          () => repo.confirmMealReceived(classroomId: 'c1', dateKey: _todayKey, count: 20, note: ''),
        ).thenAnswer((_) => completer.future);
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success([_servingReloadedC1]));

        b.add(const NutritionMealReceiptSubmitted(count: 20));
        await Future<void>.delayed(Duration.zero);
        // Non-optimistic: trong lúc chờ server 200, mealServing vẫn chưa đánh dấu đã nhận.
        expect(b.state.submitStatus, SubmitStatus.submitting);
        expect(b.state.mealServing?.isReceived, isFalse);

        // Bấm gửi trùng trong lúc đang submit bị droppable bỏ qua.
        b.add(const NutritionMealReceiptSubmitted(count: 20));

        completer.complete(Result.success(_servingConfirmedC1));
      },
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.success);
        expect(b.state.mealServing, _servingReloadedC1);
        verify(() => repo.confirmMealReceived(classroomId: 'c1', dateKey: _todayKey, count: 20, note: '')).called(1);
        verify(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'xác nhận nhận suất thất bại → submitStatus=failure và giữ nguyên mealServing',
      setUp: () => when(
        () => repo.confirmMealReceived(classroomId: 'c1', dateKey: _todayKey, count: 18, note: 'Thiếu 2 suất'),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Ngày bếp đã chốt'))),
      build: build,
      seed: () => NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: const [_menuC1],
        servingStatus: LoadStatus.success,
        mealServing: _servingDeliveredC1,
        servingDateKey: _todayKey,
      ),
      act: (b) => b.add(const NutritionMealReceiptSubmitted(count: 18, note: 'Thiếu 2 suất')),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.failure);
        expect(b.state.submitFailure, const ConflictFailure(message: 'Ngày bếp đã chốt'));
        expect(b.state.mealServing, _servingDeliveredC1);
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'đổi lớp trong lúc đang xác nhận suất ăn → bỏ qua response cũ (generation + classroomId guard)',
      build: build,
      seed: () => NutritionState(
        status: LoadStatus.success,
        classroomId: 'c1',
        isTeacher: true,
        menus: const [_menuC1],
        servingStatus: LoadStatus.success,
        mealServing: _servingDeliveredC1,
        servingDateKey: _todayKey,
      ),
      act: (b) async {
        final submitCompleter = Completer<Result<MealServingRecord>>();
        when(
          () => repo.confirmMealReceived(classroomId: 'c1', dateKey: _todayKey, count: 20, note: ''),
        ).thenAnswer((_) => submitCompleter.future);
        when(
          () => repo.getMenus(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_menuC2]));
        when(
          () => repo.getClassroomDietaryAlerts('c2', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(ClassroomDietaryAlerts(classroomName: 'Chồi 1', count: 0)));
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));

        b.add(const NutritionMealReceiptSubmitted(count: 20));
        await Future<void>.delayed(Duration.zero);
        b.add(const NutritionRequested(classroomId: 'c2', isTeacher: true));
        await Future<void>.delayed(Duration.zero);
        submitCompleter.complete(Result.success(_servingConfirmedC1));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.classroomId, 'c2');
        expect(b.state.mealServing, isNull);
        expect(b.state.submitStatus, SubmitStatus.idle);
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'clock mặc định dùng DateTime.now (không cộng kép +7h cho lastUpdated)',
      setUp: () => when(
        () => repo.getMenus(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([_menuC1])),
      build: () =>
          NutritionBloc(getWeeklyMenus: GetWeeklyMenus(repo), getDietaryAlerts: GetClassroomDietaryAlerts(repo)),
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: false)),
      verify: (b) {
        final realNow = DateTime.now();
        expect(b.state.lastUpdated, isNotNull);
        expect(b.state.lastUpdated!.difference(realNow).abs().inSeconds, lessThan(10));
        expect(SchoolTime.toSchool(b.state.lastUpdated!).hour, SchoolTime.toSchool(realNow).hour);
        expect(SchoolTime.todayKey(b.state.lastUpdated!), SchoolTime.todayKey(realNow));
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'không có thực đơn → empty',
      setUp: () => when(
        () => repo.getMenus(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: false)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c1', isTeacher: false),
        NutritionState(status: LoadStatus.empty, classroomId: 'c1', isTeacher: false, lastUpdated: _now),
      ],
    );

    blocTest<NutritionBloc, NutritionState>(
      'lỗi mạng → failure',
      setUp: () => when(
        () => repo.getMenus(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: false)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c1', isTeacher: false),
        const NutritionState(
          status: LoadStatus.failure,
          classroomId: 'c1',
          isTeacher: false,
          failure: NetworkFailure(),
        ),
      ],
    );
  });
}
