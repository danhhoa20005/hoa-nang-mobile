import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';

class _MockRepo extends Mock implements AttendanceRepository {}

final _now = DateTime(2026, 11, 30, 8);
const _r1 = AttendanceRecord(id: '1', studentId: 's1', dateKey: '2026-11-28', rawStatus: 'present');
const _r2 = AttendanceRecord(id: '2', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'late');

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  ParentAttendanceBloc build() => ParentAttendanceBloc(GetStudentAttendance(repo), clock: () => _now);

  blocTest<ParentAttendanceBloc, ParentAttendanceState>(
    'tải thành công sắp xếp mới nhất trước và tính tổng hợp đúng',
    setUp: () => when(
      () => repo.getStudentAttendance(
        's1',
        startDateKey: '2026-11-01',
        endDateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([_r1, _r2])),
    build: build,
    act: (b) => b.add(const ParentAttendanceStarted('s1')),
    expect: () => [
      ParentAttendanceState(studentId: 's1', month: DateTime(2026, 11), status: LoadStatus.loading),
      ParentAttendanceState(
        studentId: 's1',
        month: DateTime(2026, 11),
        status: LoadStatus.success,
        records: const [_r2, _r1],
        lastUpdated: _now,
      ),
    ],
    verify: (b) {
      expect(b.state.tally, const AttendanceTally(present: 1, late: 1));
    },
  );

  blocTest<ParentAttendanceBloc, ParentAttendanceState>(
    'tháng không có dữ liệu trả LoadStatus.empty',
    setUp: () => when(
      () => repo.getStudentAttendance(
        's1',
        startDateKey: '2026-11-01',
        endDateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([])),
    build: build,
    act: (b) => b.add(const ParentAttendanceStarted('s1')),
    expect: () => [
      ParentAttendanceState(studentId: 's1', month: DateTime(2026, 11), status: LoadStatus.loading),
      ParentAttendanceState(studentId: 's1', month: DateTime(2026, 11), status: LoadStatus.empty, lastUpdated: _now),
    ],
  );

  blocTest<ParentAttendanceBloc, ParentAttendanceState>(
    'lỗi khi làm mới giữ nguyên dữ liệu cũ và gắn failure cho SnackBar',
    setUp: () => when(
      () => repo.getStudentAttendance(
        's1',
        startDateKey: '2026-11-01',
        endDateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    seed: () => ParentAttendanceState(
      studentId: 's1',
      month: DateTime(2026, 11),
      status: LoadStatus.success,
      records: const [_r2],
      lastUpdated: _now,
    ),
    act: (b) => b.add(const ParentAttendanceRefreshed()),
    expect: () => [
      ParentAttendanceState(
        studentId: 's1',
        month: DateTime(2026, 11),
        status: LoadStatus.refreshing,
        records: const [_r2],
        lastUpdated: _now,
      ),
      ParentAttendanceState(
        studentId: 's1',
        month: DateTime(2026, 11),
        status: LoadStatus.success,
        records: const [_r2],
        failure: const NetworkFailure(),
        lastUpdated: _now,
      ),
    ],
  );

  test('đổi tháng nhanh hủy request cũ (restartable + Cancellation), bỏ stale response', () async {
    final slowNov = Completer<Result<List<AttendanceRecord>>>();
    Cancellation? novCancel;
    when(
      () => repo.getStudentAttendance(
        's1',
        startDateKey: '2026-11-01',
        endDateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) {
      novCancel = inv.namedArguments[#cancellation] as Cancellation?;
      return slowNov.future;
    });
    when(
      () => repo.getStudentAttendance(
        's1',
        startDateKey: '2026-10-01',
        endDateKey: '2026-10-31',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => const Result.success([
        AttendanceRecord(id: 'oct', studentId: 's1', dateKey: '2026-10-15', rawStatus: 'present'),
      ]),
    );

    final bloc = build();
    bloc.add(const ParentAttendanceStarted('s1'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(ParentAttendanceMonthChanged(DateTime(2026, 10)));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(novCancel?.isCancelled, isTrue);
    slowNov.complete(const Result.success([_r1]));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.month, DateTime(2026, 10));
    expect(bloc.state.records.single.id, 'oct');
    await bloc.close();
  });
}
