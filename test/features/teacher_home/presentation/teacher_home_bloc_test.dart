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
import 'package:school_mobile/features/teacher_home/domain/usecases/teacher_home_usecases.dart';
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

  TeacherHomeBloc build() => TeacherHomeBloc(
    getUnreadNotifications: GetTeacherUnreadNotifications(repo),
    getClassOverview: GetTeacherClassOverview(repo),
    getPickupOverview: GetTeacherPickupOverview(repo),
    getPendingLeaves: GetClassPendingLeaves(repo),
    getDietaryAlerts: GetClassDietaryAlerts(repo),
    getOperationalAlerts: GetTeacherOperationalAlerts(repo),
    clock: () => _now,
  );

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
}
