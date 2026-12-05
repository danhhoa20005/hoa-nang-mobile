import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';

class _MockRepo extends Mock implements StaffTimekeepingRepository {}

final _now = DateTime(2026, 11, 30, 9, 0);

const _correctionInput = CorrectionRequestInput(
  workDate: '2026-11-28',
  adjustmentType: 'MISSING_CHECK_IN',
  requestedTime: '07:30',
  reason: 'Quên quẹt thẻ',
);

const _correction = TimekeepingCorrection(
  id: 'c1',
  adjustmentType: 'MISSING_CHECK_IN',
  requestedTime: '07:30',
  reason: 'Quên quẹt thẻ',
  status: 'pending',
);

const _sheetPending = MonthlyTimesheet(id: 'ts1', period: '2026-10', totalWorkdays: 26, status: 'pending', version: 0);

const _sheetConfirmed = MonthlyTimesheet(
  id: 'ts1',
  period: '2026-10',
  totalWorkdays: 26,
  status: 'confirmed',
  version: 1,
);

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(_correctionInput));
  setUp(() => repo = _MockRepo());

  group('MyTimekeepingBloc', () {
    MyTimekeepingBloc build({StaffTimekeepingRepository? adjRepo}) => MyTimekeepingBloc(
      getMyTimekeeping: GetMyTimekeeping(repo),
      submitCorrection: SubmitTimekeepingCorrection(repo),
      repository: adjRepo,
      clock: () => _now,
    );

    blocTest<MyTimekeepingBloc, MyTimekeepingState>(
      'dữ liệu rỗng → empty',
      setUp: () => when(
        () => repo.getMyTimekeeping(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(MyTimekeepingData())),
      build: build,
      act: (b) => b.add(const MyTimekeepingLoaded()),
      expect: () => [
        const MyTimekeepingState(status: LoadStatus.loading),
        MyTimekeepingState(status: LoadStatus.empty, lastUpdated: _now),
      ],
    );

    blocTest<MyTimekeepingBloc, MyTimekeepingState>(
      'gửi điều chỉnh liên tiếp chỉ gọi API 1 lần (droppable) rồi tải lại',
      setUp: () {
        when(() => repo.submitCorrection(any(), cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return const Result.success(_correction);
        });
        when(
          () => repo.getMyTimekeeping(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(MyTimekeepingData(corrections: [_correction])));
      },
      build: build,
      act: (b) {
        b
          ..add(const TimekeepingCorrectionSubmitted(_correctionInput))
          ..add(const TimekeepingCorrectionSubmitted(_correctionInput));
      },
      wait: const Duration(milliseconds: 70),
      verify: (_) => verify(() => repo.submitCorrection(any(), cancellation: any(named: 'cancellation'))).called(1),
    );

    blocTest<MyTimekeepingBloc, MyTimekeepingState>(
      'STT 78: vòng đời lưu nháp, gửi duyệt và tự tải lại khi gặp 409 ConflictFailure',
      setUp: () {
        when(
          () => repo.createAdjustmentDraft(
            workDate: '2026-11-28',
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            requestedDayOffset: 0,
            reason: 'Quên chấm vào',
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            AttendanceAdjustmentItem(
              id: 'a1',
              adjustmentType: 'MISSING_CHECK_IN',
              requestedTime: '07:30',
              reason: 'Quên chấm vào',
              status: 'DRAFT',
              version: 1,
            ),
          ),
        );
        when(
          () => repo.submitAdjustment('a1', version: 1),
        ).thenAnswer((_) async => const Result.failure(ConflictFailure(code: 'VERSION_CONFLICT')));
        when(
          () => repo.getMyTimekeeping(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(MyTimekeepingData()));
        var getAdjCalls = 0;
        when(
          () => repo.getAdjustments(
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          getAdjCalls++;
          return Result.success([
            AttendanceAdjustmentItem(
              id: 'a1',
              adjustmentType: 'MISSING_CHECK_IN',
              requestedTime: '07:30',
              reason: 'Quên chấm vào',
              status: getAdjCalls == 1 ? 'DRAFT' : 'PENDING',
              version: getAdjCalls == 1 ? 1 : 2,
            ),
          ]);
        });
      },
      build: () => build(adjRepo: repo),
      act: (b) async {
        b.add(
          const TimekeepingAdjustmentDraftSaved(
            workDate: '2026-11-28',
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            reason: 'Quên chấm vào',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b.add(const TimekeepingAdjustmentSubmitted(id: 'a1', version: 1));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        // Sau 409 ConflictFailure, danh sách adjustments đã tự tải lại lên version 2 / PENDING!
        expect(b.state.adjustments.single.version, 2);
        expect(b.state.adjustments.single.status, 'PENDING');
      },
    );

    test('MyTimekeepingBloc._reloadAfterCorrection hủy reload cũ khi có refresh mới hơn', () async {
      final slowReload = Completer<Result<MyTimekeepingData>>();
      Cancellation? reloadCancel;
      var getCalls = 0;
      when(
        () => repo.submitCorrection(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_correction));
      when(() => repo.getMyTimekeeping(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        getCalls++;
        if (getCalls == 1) {
          reloadCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return slowReload.future;
        }
        return Future.value(
          const Result.success(
            MyTimekeepingData(
              corrections: [
                TimekeepingCorrection(
                  id: 'c-fresh',
                  adjustmentType: 'MISSING_CHECK_OUT',
                  requestedTime: '17:00',
                  reason: 'Mới hơn',
                  status: 'approved',
                ),
              ],
            ),
          ),
        );
      });

      final bloc = build();
      bloc.add(const TimekeepingCorrectionSubmitted(_correctionInput));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const MyTimekeepingRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(reloadCancel?.isCancelled, isTrue);
      slowReload.complete(const Result.success(MyTimekeepingData(corrections: [_correction])));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.data.corrections.single.id, 'c-fresh');
      await bloc.close();
    });
  });

  group('MyStaffingBloc', () {
    blocTest<MyStaffingBloc, MyStaffingState>(
      'tải lịch phân công thành công',
      setUp: () =>
          when(
            () => repo.getMyStaffing(
              date: '2026-11-30',
              cancellation: any(named: 'cancellation'),
            ),
          ).thenAnswer(
            (_) async => const Result.success(
              MyStaffingData(
                date: '2026-11-30',
                classrooms: [StaffingClassroom(id: 'c1', name: 'Mầm 1')],
              ),
            ),
          ),
      build: () => MyStaffingBloc(GetMyStaffing(repo), clock: () => _now),
      act: (b) => b.add(MyStaffingLoaded(DateTime(2026, 11, 30))),
      expect: () => [
        MyStaffingState(status: LoadStatus.loading, selectedDate: DateTime(2026, 11, 30)),
        MyStaffingState(
          status: LoadStatus.success,
          selectedDate: DateTime(2026, 11, 30),
          data: const MyStaffingData(
            date: '2026-11-30',
            classrooms: [StaffingClassroom(id: 'c1', name: 'Mầm 1')],
          ),
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<MyStaffingBloc, MyStaffingState>(
      'STT 81.4: tải kèm thông báo nội bộ đã công bố khi có getInternalNotices',
      setUp: () {
        when(
          () => repo.getMyStaffing(
            date: '2026-11-30',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(MyStaffingData(date: '2026-11-30')));
        when(() => repo.getMyInternalNotices(page: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            InternalNoticesPage(
              items: [InternalNotice(id: 'n1', title: 'Lịch trực lễ', message: 'Phân công trực cuối tuần')],
              page: 1,
              hasMore: false,
              total: 1,
            ),
          ),
        );
      },
      build: () =>
          MyStaffingBloc(GetMyStaffing(repo), getInternalNotices: GetMyInternalNotices(repo), clock: () => _now),
      act: (b) => b.add(MyStaffingLoaded(DateTime(2026, 11, 30))),
      verify: (b) {
        expect(b.state.status, LoadStatus.empty);
        expect(b.state.notices.single.title, 'Lịch trực lễ');
      },
    );
  });

  group('MyTimesheetsBloc', () {
    MyTimesheetsBloc build() => MyTimesheetsBloc(
      getMyTimesheets: GetMyTimesheets(repo),
      respondTimesheet: RespondTimesheet(repo),
      clock: () => _now,
    );

    blocTest<MyTimesheetsBloc, MyTimesheetsState>(
      'xác nhận bảng công gửi version và cập nhật item trong danh sách',
      setUp: () => when(
        () => repo.respondTimesheet(
          id: 'ts1',
          status: 'confirmed',
          note: '',
          version: 0,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(_sheetConfirmed)),
      build: build,
      seed: () => const MyTimesheetsState(status: LoadStatus.success, items: [_sheetPending]),
      act: (b) => b.add(const TimesheetResponded(id: 'ts1', status: 'confirmed', note: '', version: 0)),
      expect: () => [
        const MyTimesheetsState(
          status: LoadStatus.success,
          items: [_sheetPending],
          respondStatus: SubmitStatus.submitting,
          respondingId: 'ts1',
        ),
        MyTimesheetsState(
          status: LoadStatus.success,
          items: const [_sheetConfirmed],
          respondStatus: SubmitStatus.success,
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<MyTimesheetsBloc, MyTimesheetsState>(
      'phản hồi disputed với note rỗng → ValidationFailure không gọi server',
      build: build,
      seed: () => const MyTimesheetsState(status: LoadStatus.success, items: [_sheetPending]),
      act: (b) => b.add(const TimesheetResponded(id: 'ts1', status: 'disputed', note: '  ', version: 0)),
      expect: () => [
        const MyTimesheetsState(
          status: LoadStatus.success,
          items: [_sheetPending],
          respondStatus: SubmitStatus.failure,
          respondFailure: ValidationFailure(code: 'NOTE_REQUIRED'),
        ),
      ],
      verify: (_) => verifyNever(
        () => repo.respondTimesheet(
          id: any(named: 'id'),
          status: any(named: 'status'),
          note: any(named: 'note'),
          version: any(named: 'version'),
          cancellation: any(named: 'cancellation'),
        ),
      ),
    );
  });

  group('InternalNoticesBloc', () {
    blocTest<InternalNoticesBloc, InternalNoticesState>(
      'tải trang 1 rồi tải thêm trang 2',
      setUp: () {
        when(() => repo.getMyInternalNotices(page: 1, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            InternalNoticesPage(
              items: [InternalNotice(id: 'n1', title: 'TB 1', message: 'Nội dung 1')],
              page: 1,
              hasMore: true,
              total: 2,
            ),
          ),
        );
        when(() => repo.getMyInternalNotices(page: 2, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            InternalNoticesPage(
              items: [InternalNotice(id: 'n2', title: 'TB 2', message: 'Nội dung 2')],
              page: 2,
              hasMore: false,
              total: 2,
            ),
          ),
        );
      },
      build: () => InternalNoticesBloc(GetMyInternalNotices(repo), clock: () => _now),
      act: (b) async {
        b.add(const InternalNoticesLoaded());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const InternalNoticesLoadMore());
      },
      wait: const Duration(milliseconds: 30),
      expect: () => [
        const InternalNoticesState(status: LoadStatus.loading),
        InternalNoticesState(
          status: LoadStatus.success,
          items: const [InternalNotice(id: 'n1', title: 'TB 1', message: 'Nội dung 1')],
          page: 1,
          hasMore: true,
          lastUpdated: _now,
        ),
        InternalNoticesState(
          status: LoadStatus.success,
          items: const [InternalNotice(id: 'n1', title: 'TB 1', message: 'Nội dung 1')],
          page: 1,
          hasMore: true,
          loadingMore: true,
          lastUpdated: _now,
        ),
        InternalNoticesState(
          status: LoadStatus.success,
          items: const [
            InternalNotice(id: 'n1', title: 'TB 1', message: 'Nội dung 1'),
            InternalNotice(id: 'n2', title: 'TB 2', message: 'Nội dung 2'),
          ],
          page: 2,
          hasMore: false,
          loadingMore: false,
          lastUpdated: _now,
        ),
      ],
    );
  });
}
