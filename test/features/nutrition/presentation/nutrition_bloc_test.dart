import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';

class _MockNutritionRepo extends Mock implements NutritionRepository {}

final _now = DateTime(2026, 11, 18, 9, 0);

const _menuC1 = WeeklyMenu(id: 'm1', classroomId: 'c1', className: 'Mầm 1', weekNumber: 47);
const _menuC2 = WeeklyMenu(id: 'm2', classroomId: 'c2', className: 'Chồi 1', weekNumber: 47);
const _alertsC1 = ClassroomDietaryAlerts(
  classroomName: 'Mầm 1',
  count: 1,
  blockedAllergens: ['shrimp'],
  alerts: [StudentDietaryAlert(studentId: 's1', studentName: 'Bé A')],
);

void main() {
  late _MockNutritionRepo repo;

  setUp(() => repo = _MockNutritionRepo());

  NutritionBloc build() => NutritionBloc(
    getWeeklyMenus: GetWeeklyMenus(repo),
    getDietaryAlerts: GetClassroomDietaryAlerts(repo),
    clock: () => _now,
  );

  group('NutritionBloc', () {
    blocTest<NutritionBloc, NutritionState>(
      'phụ huynh lọc khớp classroomId của con, fallback tất cả nếu không khớp',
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
      verify: (_) => verifyNever(() => repo.getClassroomDietaryAlerts(any(), cancellation: any(named: 'cancellation'))),
    );

    blocTest<NutritionBloc, NutritionState>(
      'giáo viên lọc đúng lớp và tải thêm cảnh báo dị ứng',
      setUp: () {
        when(
          () => repo.getMenus(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_menuC1, _menuC2]));
        when(
          () => repo.getClassroomDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_alertsC1));
      },
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c1', isTeacher: true),
        NutritionState(
          status: LoadStatus.success,
          classroomId: 'c1',
          isTeacher: true,
          menus: const [_menuC1],
          selectedMenuId: 'm1',
          dietaryAlerts: _alertsC1,
          lastUpdated: _now,
        ),
      ],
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
      },
      build: build,
      act: (b) async {
        b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        b.add(const NutritionRequested(classroomId: 'c2', isTeacher: true));
      },
      wait: const Duration(milliseconds: 80),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c1', isTeacher: true),
        const NutritionState(status: LoadStatus.loading, classroomId: 'c2', isTeacher: true),
        NutritionState(
          status: LoadStatus.success,
          classroomId: 'c2',
          isTeacher: true,
          menus: const [_menuC2],
          selectedMenuId: 'm2',
          dietaryAlerts: const ClassroomDietaryAlerts(classroomName: 'Chồi 1', count: 0),
          lastUpdated: _now,
        ),
      ],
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
