import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';

class _MockParentHomeRepo extends Mock implements ParentHomeRepository {}

final _fixedNow = DateTime.utc(2026, 11, 30, 3, 0); // 10:00 giờ VN (Thứ Hai)
const _attendance = TodayAttendance(status: 'present');
const _personalCare = TodayPersonalCare(dateKey: '2026-11-30', meals: 'Bỏ bữa sáng');
const _classCare = TodayClassCare(
  dateKey: '2026-11-30',
  className: 'Lớp Mầm 1',
  activities: 'Vẽ tranh',
  meals: 'Lớp ăn hết suất',
  privateNote: 'Bé cần uống thêm nước',
);
const _pickup = TodayPickupStatus(status: 'scheduled', pickerName: 'Mẹ Ngọc', expectedPickupTime: '16:30');
const _menu = TodayMenuSummary(lunch: 'Cơm gà');
const _tuition = TuitionDueSummary(totalRemaining: 2000000, unpaidCount: 1, totalInvoices: 2);
const _announcements = [HomeAnnouncementItem(id: 'a1', title: 'Lịch dã ngoại', content: 'Thứ Sáu này')];

void main() {
  late _MockParentHomeRepo repo;

  setUp(() {
    repo = _MockParentHomeRepo();
    when(
      () => repo.getUnreadNotifications(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(2));
    when(
      () => repo.getTodayAttendance(
        studentId: any(named: 'studentId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_attendance));
    when(
      () => repo.getTodayPersonalCare(
        studentId: any(named: 'studentId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_personalCare));
    when(
      () => repo.getTodayClassCare(
        studentId: any(named: 'studentId'),
        classroomId: any(named: 'classroomId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_classCare));
    when(
      () => repo.getTodayPickup(
        studentId: any(named: 'studentId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_pickup));
    when(
      () => repo.getTodayMenu(
        classroomId: any(named: 'classroomId'),
        today: any(named: 'today'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_menu));
    when(
      () => repo.getTuitionDue(
        studentId: any(named: 'studentId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_tuition));
    when(
      () => repo.getRecentAnnouncements(
        classroomId: any(named: 'classroomId'),
        limit: any(named: 'limit'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_announcements));
  });

  ParentHomeBloc build({DateTime Function()? clock, bool Function(String module)? isModuleEnabled}) =>
      ParentHomeBloc(repository: repo, clock: clock ?? () => _fixedNow, isModuleEnabled: isModuleEnabled);

  blocTest<ParentHomeBloc, ParentHomeState>(
    'lỗi 1 section (tuition) KHÔNG làm hỏng các section khác và KHÔNG tăng lastUpdated toàn cục (PT-04)',
    setUp: () => when(
      () => repo.getTuitionDue(
        studentId: 'stu-1',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(ServerFailure())),
    build: build,
    act: (b) => b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1')),
    expect: () => [
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-1')
          .having((s) => s.attendance.status, 'attendance', LoadStatus.loading)
          .having((s) => s.personalCare.status, 'personalCare', LoadStatus.loading)
          .having((s) => s.classCare.status, 'classCare', LoadStatus.loading)
          .having((s) => s.tuition.status, 'tuition', LoadStatus.loading),
      isA<ParentHomeState>()
          .having((s) => s.unreadCount, 'unread', 2)
          .having((s) => s.attendance.status, 'attendance', LoadStatus.success)
          .having((s) => s.personalCare.status, 'personalCare', LoadStatus.success)
          .having((s) => s.classCare.status, 'classCare', LoadStatus.success)
          .having((s) => s.todayPickup.status, 'todayPickup', LoadStatus.success)
          .having((s) => s.menu.status, 'menu', LoadStatus.success)
          .having((s) => s.tuition.status, 'tuition', LoadStatus.failure)
          .having((s) => s.tuition.failure, 'tuitionFailure', const ServerFailure())
          .having((s) => s.announcements.status, 'announcements', LoadStatus.success)
          .having((s) => s.lastUpdated, 'lastUpdated stays null when any enabled slice fails', isNull),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'P01-D & P01-E: personalCare và classCare tải/lỗi độc lập, không che lỗi hoặc gộp chéo nguồn',
    setUp: () => when(
      () => repo.getTodayPersonalCare(
        studentId: 'stu-1',
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    act: (b) => b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1')),
    verify: (b) {
      expect(b.state.personalCare.status, LoadStatus.failure);
      expect(b.state.personalCare.data, isNull);
      expect(b.state.classCare.status, LoadStatus.success);
      expect(b.state.classCare.data?.meals, 'Lớp ăn hết suất');
      expect(b.state.lastUpdated, isNull);
    },
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'P01-J: tắt dailyCare bỏ qua cả 2 API chăm sóc; tắt pickups bỏ qua getTodayPickup',
    build: () => build(isModuleEnabled: (m) => m != TenantModules.dailyCare && m != TenantModules.pickups),
    act: (b) => b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1')),
    verify: (b) {
      verifyNever(
        () => repo.getTodayPersonalCare(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(
        () => repo.getTodayClassCare(
          studentId: any(named: 'studentId'),
          classroomId: any(named: 'classroomId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(
        () => repo.getTodayPickup(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      expect(b.state.lastUpdated, _fixedNow);
    },
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'đổi con hủy request cũ, xóa ngay dữ liệu bé cũ và chỉ hiện dữ liệu bé mới (P01-F)',
    setUp: () {
      final slowStu1 = Completer<Result<TodayAttendance?>>();
      Cancellation? firstCancel;
      when(
        () => repo.getTodayAttendance(
          studentId: 'stu-1',
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return slowStu1.future;
      });
      when(
        () => repo.getTodayAttendance(
          studentId: 'stu-2',
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        expect(firstCancel?.isCancelled, isTrue);
        if (!slowStu1.isCompleted) slowStu1.complete(const Result.success(TodayAttendance(status: 'absent')));
        return const Result.success(TodayAttendance(status: 'late'));
      });
    },
    build: build,
    act: (b) async {
      b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      b.add(const ParentHomeChildChanged(studentId: 'stu-2', classroomId: 'cls-2'));
    },
    wait: const Duration(milliseconds: 50),
    expect: () => [
      isA<ParentHomeState>().having((s) => s.studentId, 'studentId', 'stu-1'),
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-2')
          .having((s) => s.attendance.data, 'oldCleared', isNull)
          .having((s) => s.personalCare.data, 'oldPersonalCleared', isNull)
          .having((s) => s.classCare.data, 'oldClassCleared', isNull),
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-2')
          .having((s) => s.attendance.data?.status, 'newStatus', 'late'),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'refresh lỗi giữ lại dữ liệu cũ của section, gắn refreshFailure và giữ nguyên lastUpdated (P01-I / PT-04)',
    setUp: () => when(
      () => repo.getTodayAttendance(
        studentId: 'stu-1',
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    seed: () => ParentHomeState(
      studentId: 'stu-1',
      classroomId: 'cls-1',
      attendance: const HomeSectionState(status: LoadStatus.success, data: _attendance),
      lastUpdated: DateTime.utc(2026, 11, 30, 1, 0),
    ),
    act: (b) => b.add(const ParentHomeRefreshed()),
    expect: () => [
      isA<ParentHomeState>()
          .having((s) => s.attendance.status, 'refreshing', LoadStatus.refreshing)
          .having((s) => s.attendance.data, 'keepsData', _attendance),
      isA<ParentHomeState>()
          .having((s) => s.attendance.status, 'staysSuccess', LoadStatus.success)
          .having((s) => s.attendance.data, 'keepsData', _attendance)
          .having((s) => s.attendance.failure, 'sectionFailurePreserved', const NetworkFailure())
          .having((s) => s.refreshFailure, 'refreshFailure', const NetworkFailure())
          .having((s) => s.lastUpdated, 'doesNotAdvanceLastUpdated', DateTime.utc(2026, 11, 30, 1, 0)),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'ParentHomeSectionRetried tải lại đúng một section bị lỗi',
    build: build,
    seed: () => const ParentHomeState(
      studentId: 'stu-1',
      classroomId: 'cls-1',
      tuition: HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
    ),
    act: (b) => b.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
    expect: () => [
      isA<ParentHomeState>().having((s) => s.tuition.status, 'loading', LoadStatus.loading),
      isA<ParentHomeState>()
          .having((s) => s.tuition.status, 'success', LoadStatus.success)
          .having((s) => s.tuition.data, 'data', _tuition)
          .having((s) => s.tuition.updatedAt, 'updatedAt', _fixedNow)
          .having((s) => s.lastUpdated, 'lastUpdated', _fixedNow),
    ],
  );

  group('Batch 3A & PT-04 regressions (STATE-01 / STATE-05 / PT-04)', () {
    blocTest<ParentHomeBloc, ParentHomeState>(
      'STATE-01: _onRetrySection chặn phân hệ bị tắt và KHÔNG gọi repository',
      build: () => build(isModuleEnabled: (m) => m != 'finance'),
      seed: () => const ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        tuition: HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
      ),
      act: (b) => b.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
      verify: (b) {
        expect(b.state.tuition.status, LoadStatus.failure);
        expect(b.state.tuition.failure, isA<ForbiddenFailure>());
        expect((b.state.tuition.failure! as ForbiddenFailure).code, 'MODULE_DISABLED_BY_SUPERADMIN');
        verifyNever(
          () => repo.getTuitionDue(
            studentId: any(named: 'studentId'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    test('STATE-01: retry section cũ bị hủy khi retry lại hoặc đổi con/load mới', () async {
      final bloc = build();
      bloc.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.tuition.data, _tuition);

      final firstRetry = Completer<Result<TuitionDueSummary>>();
      Cancellation? firstCancel;
      var retryCalls = 0;
      when(
        () => repo.getTuitionDue(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        retryCalls++;
        if (retryCalls == 1) {
          firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return firstRetry.future;
        }
        return Future.value(
          const Result.success(TuitionDueSummary(totalRemaining: 500000, unpaidCount: 1, totalInvoices: 1)),
        );
      });

      bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(firstCancel?.isCancelled, isTrue);
      firstRetry.complete(
        const Result.success(TuitionDueSummary(totalRemaining: 9999999, unpaidCount: 9, totalInvoices: 9)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.tuition.data?.totalRemaining, 500000);
      await bloc.close();
    });

    test(
      'PT-04: khi 2 section cùng lỗi lúc refresh, retry thành công 1 section chưa xóa refreshFailure hay tăng lastUpdated cho tới khi section còn lại cũng OK',
      () async {
        final t1 = DateTime.utc(2026, 11, 30, 3, 0);
        final t2 = DateTime.utc(2026, 11, 30, 4, 0);
        final t3 = DateTime.utc(2026, 11, 30, 5, 0);
        final t4 = DateTime.utc(2026, 11, 30, 6, 0);
        var currentTime = t1;

        final bloc = build(clock: () => currentTime);
        bloc.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.lastUpdated, t1);

        // Refresh ở t2: cả tuition và menu đều lỗi.
        currentTime = t2;
        when(
          () => repo.getTuitionDue(
            studentId: 'stu-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(ServerFailure()));
        when(
          () => repo.getTodayMenu(
            classroomId: any(named: 'classroomId'),
            today: any(named: 'today'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        bloc.add(const ParentHomeRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.attendance.updatedAt, t2);
        expect(bloc.state.tuition.updatedAt, t1);
        expect(bloc.state.menu.updatedAt, t1);
        expect(bloc.state.lastUpdated, t1);
        expect(bloc.state.refreshFailure, isNotNull);

        // Retry tuition thành công ở t3 (menu vẫn lỗi) -> chưa xóa refreshFailure, chưa tăng lastUpdated!
        currentTime = t3;
        when(
          () => repo.getTuitionDue(
            studentId: 'stu-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_tuition));
        bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.tuition.updatedAt, t3);
        expect(bloc.state.tuition.failure, isNull);
        expect(bloc.state.menu.failure, const NetworkFailure());
        expect(bloc.state.refreshFailure, const NetworkFailure());
        expect(bloc.state.lastUpdated, t1);

        // Retry menu thành công ở t4 -> mọi section đều sạch lỗi -> xóa refreshFailure và tăng lastUpdated = t4!
        currentTime = t4;
        when(
          () => repo.getTodayMenu(
            classroomId: any(named: 'classroomId'),
            today: any(named: 'today'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_menu));
        bloc.add(const ParentHomeSectionRetried(ParentHomeSection.menu));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.menu.updatedAt, t4);
        expect(bloc.state.refreshFailure, isNull);
        expect(bloc.state.lastUpdated, t4);
        await bloc.close();
      },
    );
  });
}
