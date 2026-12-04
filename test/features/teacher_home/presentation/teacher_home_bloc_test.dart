import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';

class _MockRepo extends Mock implements TeacherHomeRepository {}

final _now = DateTime(2026, 11, 30, 8);
const _overviewA = ClassOverview(
  className: 'Mầm 1',
  totalStudents: 20,
  present: 16,
  late: 1,
  absent: 2,
  absentPermission: 1,
);
const _overviewB = ClassOverview(
  className: 'Chồi 1',
  totalStudents: 18,
  present: 18,
  late: 0,
  absent: 0,
  absentPermission: 0,
);
const _pickup = PickupOverview(totalStudents: 20, presentCount: 17, departedCount: 5, waitingCount: 12);
const _leave = PendingLeaveItem(
  id: 'l1',
  studentName: 'Bé Gia Hân',
  classroomId: 'c1',
  startDate: '2026-12-01',
  endDate: '2026-12-02',
  reason: 'Sốt',
);
const _dietary = DietaryAlertsOverview(classroomName: 'Mầm 1', count: 1, blockedAllergens: ['peanut']);
const _alert = OperationalAlert(key: 'k1', title: 'Chưa điểm danh', message: 'Còn 2 bé');

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  TeacherHomeBloc build({DateTime Function()? clock, bool Function(String module)? isModuleEnabled}) =>
      TeacherHomeBloc(repository: repo, clock: clock ?? () => _now, isModuleEnabled: isModuleEnabled);

  void stubSuccess(String cid, ClassOverview overview) {
    when(
      () => repo.getUnreadNotificationCount(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(2));
    when(
      () => repo.getClassOverview(cid, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => Result.success(overview));
    when(
      () => repo.getPickupOverview(
        cid,
        dateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_pickup));
    when(
      () => repo.getPendingLeaves(cid, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_leave]));
    when(
      () => repo.getDietaryAlerts(cid, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_dietary));
    when(
      () => repo.getOperationalAlerts(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_alert]));
  }

  blocTest<TeacherHomeBloc, TeacherHomeState>(
    'tải song song tất cả 6 nguồn thành công',
    setUp: () => stubSuccess('c1', _overviewA),
    build: build,
    act: (b) => b.add(const TeacherHomeStarted('c1')),
    verify: (b) {
      expect(b.state.unreadCount, 2);
      expect(b.state.classOverview.data, _overviewA);
      expect(b.state.pickup.data, _pickup);
      expect(b.state.pendingLeaves.data, const [_leave]);
      expect(b.state.dietaryAlerts.data, _dietary);
      expect(b.state.operationalAlerts.data, const [_alert]);
      expect(b.state.lastUpdated, _now);
    },
  );

  blocTest<TeacherHomeBloc, TeacherHomeState>(
    'lỗi độc lập 1 section không ảnh hưởng các section khác và thử lại riêng thành công',
    setUp: () {
      var pickupCalls = 0;
      stubSuccess('c1', _overviewA);
      when(
        () => repo.getPickupOverview(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        pickupCalls++;
        return pickupCalls == 1 ? const Result.failure(NetworkFailure()) : const Result.success(_pickup);
      });
    },
    build: build,
    act: (b) async {
      b.add(const TeacherHomeStarted('c1'));
      await Future<void>.delayed(Duration.zero);
      expect(b.state.classOverview.status, LoadStatus.success);
      expect(b.state.pickup.status, LoadStatus.failure);
      b.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup));
    },
    verify: (b) {
      expect(b.state.classOverview.status, LoadStatus.success);
      expect(b.state.pickup.status, LoadStatus.success);
      expect(b.state.pickup.data, _pickup);
    },
  );

  blocTest<TeacherHomeBloc, TeacherHomeState>(
    'lỗi khi làm mới giữ dữ liệu cũ và gắn refreshFailure cho SnackBar',
    setUp: () {
      stubSuccess('c1', _overviewA);
      when(
        () => repo.getDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure()));
    },
    build: build,
    seed: () => const TeacherHomeState(
      classroomId: 'c1',
      classOverview: SectionSlice(status: LoadStatus.success, data: _overviewA),
      pickup: SectionSlice(status: LoadStatus.success, data: _pickup),
      pendingLeaves: SectionSlice(status: LoadStatus.success, data: [_leave]),
      dietaryAlerts: SectionSlice(status: LoadStatus.success, data: _dietary),
      operationalAlerts: SectionSlice(status: LoadStatus.success, data: [_alert]),
    ),
    act: (b) => b.add(const TeacherHomeRefreshed()),
    verify: (b) {
      expect(b.state.dietaryAlerts.status, LoadStatus.success);
      expect(b.state.dietaryAlerts.data, _dietary);
      expect(b.state.refreshFailure, const ServerFailure());
    },
  );

  test('đổi lớp nhanh hủy request lớp cũ (restartable + Cancellation), bỏ stale response', () async {
    final slowClassA = Completer<Result<ClassOverview>>();
    Cancellation? cancelA;
    stubSuccess('cA', _overviewA);
    stubSuccess('cB', _overviewB);
    when(() => repo.getClassOverview('cA', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
      cancelA = inv.namedArguments[#cancellation] as Cancellation?;
      return slowClassA.future;
    });

    final bloc = build();
    bloc.add(const TeacherHomeStarted('cA'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const TeacherHomeStarted('cB'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(cancelA?.isCancelled, isTrue);
    slowClassA.complete(const Result.success(_overviewA));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.classroomId, 'cB');
    expect(bloc.state.classOverview.data?.className, 'Chồi 1');
    await bloc.close();
  });

  group('Batch 3A regressions (STATE-01 / STATE-05 / OBS-06)', () {
    blocTest<TeacherHomeBloc, TeacherHomeState>(
      'STATE-01: _onRetrySection chặn phân hệ bị tắt và không gọi API',
      build: () => build(isModuleEnabled: (m) => m != 'pickups'),
      seed: () => const TeacherHomeState(
        classroomId: 'c1',
        pickup: SectionSlice(status: LoadStatus.failure, failure: NetworkFailure()),
      ),
      act: (b) => b.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup)),
      verify: (b) {
        expect(b.state.pickup.status, LoadStatus.failure);
        expect(b.state.pickup.failure, isA<ForbiddenFailure>());
        expect((b.state.pickup.failure! as ForbiddenFailure).code, 'MODULE_DISABLED_BY_SUPERADMIN');
        verifyNever(
          () => repo.getPickupOverview(
            any(),
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    blocTest<TeacherHomeBloc, TeacherHomeState>(
      'STATE-01: _singleSlice bỏ qua CancelledFailure (không emit failure)',
      setUp: () => when(
        () => repo.getPickupOverview(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(CancelledFailure())),
      build: build,
      seed: () => TeacherHomeState(
        classroomId: 'c1',
        pickup: SectionSlice(status: LoadStatus.success, data: _pickup, updatedAt: _now),
      ),
      act: (b) => b.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup)),
      verify: (b) {
        expect(b.state.pickup.status, isNot(LoadStatus.failure));
        expect(b.state.pickup.data, _pickup);
        expect(b.state.pickup.failure, isNull);
      },
    );

    test('STATE-01 & STATE-02: TeacherHomeCleared hủy retry đang chạy và xóa sạch dữ liệu lớp cũ', () async {
      final pendingRetry = Completer<Result<PickupOverview>>();
      Cancellation? retryCancel;
      when(
        () => repo.getPickupOverview(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        retryCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return pendingRetry.future;
      });

      final bloc = build();
      stubSuccess('c1', _overviewA);
      bloc.add(const TeacherHomeStarted('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.classroomId, 'c1');

      // Chèn stub pending cho retry section pickup.
      when(
        () => repo.getPickupOverview(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        retryCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return pendingRetry.future;
      });
      bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const TeacherHomeCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(retryCancel?.isCancelled, isTrue);
      expect(bloc.state.classroomId, isNull);
      expect(bloc.state.classOverview.data, isNull);
      expect(bloc.state.pickup.data, isNull);

      pendingRetry.complete(const Result.success(_pickup));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.pickup.data, isNull);
      await bloc.close();
    });

    test('STATE-05: _mergeSlice giữ slice failure & updatedAt cũ khi refresh lỗi, retry OK cập nhật lại', () async {
      final t1 = DateTime(2026, 11, 30, 8);
      final t2 = DateTime(2026, 11, 30, 9);
      final t3 = DateTime(2026, 11, 30, 10);
      var currentTime = t1;
      stubSuccess('c1', _overviewA);

      final bloc = build(clock: () => currentTime);
      bloc.add(const TeacherHomeStarted('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.dietaryAlerts.updatedAt, t1);
      expect(bloc.state.classOverview.updatedAt, t1);

      // Refresh lần 2: dietaryAlerts lỗi -> giữ data + updatedAt = t1 + slice.failure = ServerFailure.
      currentTime = t2;
      when(
        () => repo.getDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(ServerFailure()));
      bloc.add(const TeacherHomeRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.classOverview.updatedAt, t2);
      expect(bloc.state.dietaryAlerts.updatedAt, t1);
      expect(bloc.state.dietaryAlerts.failure, const ServerFailure());
      expect(bloc.state.refreshFailure, const ServerFailure());

      // Retry dietaryAlerts thành công ở t3 -> cập nhật updatedAt = t3, lastUpdated = t3, xóa refreshFailure.
      currentTime = t3;
      when(
        () => repo.getDietaryAlerts('c1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_dietary));
      bloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.dietaryAlerts.updatedAt, t3);
      expect(bloc.state.dietaryAlerts.failure, isNull);
      expect(bloc.state.lastUpdated, t3);
      expect(bloc.state.refreshFailure, isNull);
      await bloc.close();
    });
  });
}
