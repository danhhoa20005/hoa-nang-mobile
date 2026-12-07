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
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockNutritionRepo extends Mock implements NutritionRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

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
  late _MockStudentRepo studentRepo;

  setUp(() {
    repo = _MockNutritionRepo();
    studentRepo = _MockStudentRepo();
  });

  NutritionBloc build({DateTime Function()? clock}) => NutritionBloc(
    getWeeklyMenus: GetWeeklyMenus(repo),
    getDietaryAlerts: GetClassroomDietaryAlerts(repo),
    getMealServings: GetMealServings(repo),
    confirmMealReceived: ConfirmMealReceived(repo),
    clock: clock ?? () => _now,
  );

  group('NutritionBloc', () {
    blocTest<NutritionBloc, NutritionState>(
      'C-01: phụ huynh lọc nghiêm ngặt theo classroomId của con (c99 không khớp -> empty, tuyệt đối không rò rỉ lớp khác)',
      setUp: () => when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_menuC1, _menuC2])),
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c99', isTeacher: false)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c99', isTeacher: false),
        NutritionState(status: LoadStatus.empty, classroomId: 'c99', isTeacher: false, lastUpdated: _now),
      ],
      verify: (_) {
        verify(
          () => repo.getMenus(
            classroomId: 'c99',
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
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
      'STT 32.4 & 94 + C-01: phụ huynh bị chặn hoàn toàn thực đơn draft/pending_approval/returned/archived và status rỗng',
      setUp: () =>
          when(
            () => repo.getMenus(
              classroomId: any(named: 'classroomId'),
              cancellation: any(named: 'cancellation'),
            ),
          ).thenAnswer(
            (_) async => const Result.success([
              WeeklyMenu(id: 'm-empty', classroomId: 'c1', status: ''),
              WeeklyMenu(id: 'm-draft', classroomId: 'c1', status: 'draft'),
              WeeklyMenu(id: 'm-pend', classroomId: 'c1', status: 'pending_approval'),
              WeeklyMenu(id: 'm-ret', classroomId: 'c1', status: 'returned'),
              WeeklyMenu(id: 'm-arch', classroomId: 'c1', status: 'archived'),
            ]),
          ),
      build: build,
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: false)),
      expect: () => [
        const NutritionState(status: LoadStatus.loading, classroomId: 'c1', isTeacher: false),
        NutritionState(status: LoadStatus.empty, classroomId: 'c1', isTeacher: false, lastUpdated: _now),
      ],
    );

    blocTest<NutritionBloc, NutritionState>(
      'STT 32.3 & 34.4: phụ huynh tải dị ứng thực tế của bé qua GetStudentDetail(studentId)',
      setUp: () {
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_menuC1]));
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            StudentDetail(
              summary: StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1'),
              allergyItems: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')],
            ),
          ),
        );
      },
      build: () => NutritionBloc(
        getWeeklyMenus: GetWeeklyMenus(repo),
        getDietaryAlerts: GetClassroomDietaryAlerts(repo),
        getStudentDetail: GetStudentDetail(studentRepo),
        clock: () => _now,
      ),
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', studentId: 's1', isTeacher: false)),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.childAllergies, const [StudentAllergyItem(allergen: 'Tôm', severity: 'severe')]);
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'STT 71.3 & 72.4: giáo viên đổi ngày xem suất ăn & chặn gửi confirmMealReceived khi khác hôm nay',
      setUp: () {
        when(
          () => repo.getMealServings(
            dateKey: '2026-11-17',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success([
            MealServingRecord(
              id: 'ms-prev',
              dateKey: '2026-11-17',
              classroomId: 'c1',
              plannedAtCook: 21,
              cookedCount: 21,
              deliveredCount: 21,
              deliveredAt: DateTime.utc(2026, 11, 17, 3, 30),
            ),
          ]),
        );
        when(
          () => repo.getPlannedClassServings(
            classroomId: 'c1',
            dateKey: '2026-11-17',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(21));
      },
      build: () => NutritionBloc(
        getWeeklyMenus: GetWeeklyMenus(repo),
        getDietaryAlerts: GetClassroomDietaryAlerts(repo),
        getMealServings: GetMealServings(repo),
        getPlannedClassServings: GetPlannedClassServings(repo),
        confirmMealReceived: ConfirmMealReceived(repo),
        clock: () => _now,
      ),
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
        b.add(const NutritionServingDateSelected('2026-11-17'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const NutritionMealReceiptSubmitted(count: 21));
      },
      verify: (b) {
        expect(b.state.selectedServingDateKey, '2026-11-17');
        expect(b.state.plannedServings, 21);
        expect(b.state.submitStatus, SubmitStatus.failure);
        expect(b.state.submitFailure, isA<ValidationFailure>());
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
      'giáo viên lọc đúng lớp, tải cảnh báo dị ứng và suất ăn hôm nay song song',
      setUp: () {
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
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
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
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
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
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
        expect(b.state.submitStatus, SubmitStatus.submitting);
        expect(b.state.mealServing?.isReceived, isFalse);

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
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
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
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_menuC1])),
      build: () =>
          NutritionBloc(getWeeklyMenus: GetWeeklyMenus(repo), getDietaryAlerts: GetClassroomDietaryAlerts(repo)),
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: false)),
      verify: (b) {
        final realNow = DateTime.now();
        expect(b.state.lastUpdated, isNotNull);
        expect(b.state.lastUpdated!.difference(realNow).abs().inSeconds, lessThan(10));
        expect(SchoolTime.toSchool(b.state.lastUpdated!).hour, SchoolTime.toSchool(realNow).hour);
        expect(SchoolTime.todayKey(b.state.lastUpdated), SchoolTime.todayKey(realNow));
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'không có thực đơn → empty',
      setUp: () => when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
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
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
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

    blocTest<NutritionBloc, NutritionState>(
      'P-08 & PT-02: khi module students tắt -> KHÔNG gọi GetStudentDetail và đánh dấu childAllergiesStatus=failure',
      setUp: () => when(
        () => repo.getMenus(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([WeeklyMenu(id: 'mp', classroomId: 'c1', status: 'published')])),
      build: () => NutritionBloc(
        getWeeklyMenus: GetWeeklyMenus(repo),
        getDietaryAlerts: GetClassroomDietaryAlerts(repo),
        getStudentDetail: GetStudentDetail(studentRepo),
        isModuleEnabled: (m) => m != 'students',
        clock: () => _now,
      ),
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', studentId: 's1', isTeacher: false)),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.childAllergiesStatus, LoadStatus.failure);
        expect(b.state.childAllergiesFailure, const ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN'));
        verifyNever(() => studentRepo.getStudentDetail(any(), cancellation: any(named: 'cancellation')));
      },
    );

    blocTest<NutritionBloc, NutritionState>(
      'P-08 & T-10: bảo toàn childAllergiesFailure khi lỗi API và dailySummaryFailure khi lỗi /servings/daily',
      setUp: () {
        when(
          () => repo.getMenus(
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_menuC1]));
        when(
          () => repo.getClassroomDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_alertsC1));
        when(
          () => repo.getMealServings(
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success([_servingDeliveredC1]));
        when(
          () => repo.getPlannedClassServings(
            classroomId: 'c1',
            dateKey: _todayKey,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi tổng hợp suất ngày')));
      },
      build: () => NutritionBloc(
        getWeeklyMenus: GetWeeklyMenus(repo),
        getDietaryAlerts: GetClassroomDietaryAlerts(repo),
        getMealServings: GetMealServings(repo),
        getPlannedClassServings: GetPlannedClassServings(repo),
        clock: () => _now,
      ),
      act: (b) => b.add(const NutritionRequested(classroomId: 'c1', isTeacher: true)),
      verify: (b) {
        expect(b.state.dailySummaryFailure, const ServerFailure(message: 'Lỗi tổng hợp suất ngày'));
        expect(b.state.plannedServings, isNull);
      },
    );
  });
}
