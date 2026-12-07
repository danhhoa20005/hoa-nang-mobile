import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

const _today = '2026-11-30';
final _now = DateTime(2026, 11, 30, 14, 0);

const _detail = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
  authorizedPickers: [AuthorizedPicker(id: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ', phone: '0909')],
);

const _scheduled = PickupRecord(
  id: 'p1',
  studentId: 's1',
  pickupDate: _today,
  expectedPickupTime: '16:30',
  picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ'),
  status: 'scheduled',
);

const _confirmed = PickupRecord(
  id: 'p2',
  studentId: 's1',
  pickupDate: '2026-11-29',
  picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ'),
  status: 'confirmed',
  confirmedByName: 'Cô Mai',
);

void main() {
  late _MockPickupRepo pickupRepo;
  late _MockStudentRepo studentRepo;

  setUp(() {
    pickupRepo = _MockPickupRepo();
    studentRepo = _MockStudentRepo();
  });

  ParentPickupBloc build() => ParentPickupBloc(
    getPickups: GetStudentPickups(pickupRepo),
    getStudentDetail: GetStudentDetail(studentRepo),
    cancelPickup: CancelPickup(pickupRepo),
    today: () => _today,
    now: () => _now,
  );

  group('ParentPickupBloc', () {
    blocTest<ParentPickupBloc, ParentPickupState>(
      'tải danh sách người đón + chia lịch thành Sắp tới và Lịch sử',
      setUp: () {
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_detail));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_scheduled, _confirmed]));
      },
      build: build,
      act: (b) => b.add(const ParentPickupStudentChanged(studentId: 's1')),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.authorizedPickers.single.fullName, 'Chị Ngọc');
        expect(b.state.upcomingRecords.single.id, 'p1');
        expect(b.state.historyRecords.single.id, 'p2');
      },
    );

    blocTest<ParentPickupBloc, ParentPickupState>(
      'hủy lịch thất bại KHÔNG đổi trạng thái scheduled (no optimistic update)',
      setUp: () {
        when(
          () => pickupRepo.cancelPickup(pickupId: 'p1', reason: 'Bận'),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(statusCode: 500)));
      },
      build: build,
      seed: () =>
          const ParentPickupState(studentId: 's1', todayKey: _today, status: LoadStatus.success, records: [_scheduled]),
      act: (b) => b.add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Bận')),
      verify: (b) {
        expect(b.state.cancelStatus, SubmitStatus.failure);
        expect(b.state.records.single.status, 'scheduled');
      },
    );

    blocTest<ParentPickupBloc, ParentPickupState>(
      'double submit hủy lịch bị chặn bởi droppable',
      setUp: () {
        when(() => pickupRepo.cancelPickup(pickupId: 'p1', reason: 'Bận')).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return const Result.success('Đã hủy');
        });
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_detail));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      seed: () =>
          const ParentPickupState(studentId: 's1', todayKey: _today, status: LoadStatus.success, records: [_scheduled]),
      act: (b) {
        b
          ..add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Bận'))
          ..add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Bận'));
      },
      wait: const Duration(milliseconds: 80),
      verify: (_) => verify(() => pickupRepo.cancelPickup(pickupId: 'p1', reason: 'Bận')).called(1),
    );

    blocTest<ParentPickupBloc, ParentPickupState>(
      'đổi con hủy request cũ và không ghi đè dữ liệu con mới',
      setUp: () {
        final slowDetail = Completer<Result<StudentDetail>>();
        final slowPickups = Completer<Result<List<PickupRecord>>>();
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slowDetail.isCompleted) slowDetail.complete(const Result.success(_detail));
          });
          return slowDetail.future;
        });
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slowPickups.isCompleted) slowPickups.complete(const Result.success([_scheduled]));
          });
          return slowPickups.future;
        });
        when(() => studentRepo.getStudentDetail('s2', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            StudentDetail(
              summary: StudentSummary(id: 's2', fullName: 'Bé Khôi'),
            ),
          ),
        );
        when(
          () => pickupRepo.getPickups(
            studentId: 's2',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      act: (b) async {
        b.add(const ParentPickupStudentChanged(studentId: 's1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const ParentPickupStudentChanged(studentId: 's2'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.studentId, 's2');
        expect(b.state.records, isEmpty);
        expect(b.state.authorizedPickers, isEmpty);
      },
    );

    blocTest<ParentPickupBloc, ParentPickupState>(
      'P2-12: tải mặc định truy vấn cả hôm nay và ngày mai nên lịch đón ngày mai luôn hiển thị',
      setUp: () {
        const tomorrowScheduled = PickupRecord(
          id: 'p_tomorrow',
          studentId: 's1',
          pickupDate: '2026-12-01',
          expectedPickupTime: '17:00',
          picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ'),
          status: 'scheduled',
        );
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_detail));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: '2026-11-30',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_scheduled]));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: '2026-12-01',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([tomorrowScheduled]));
        when(
          () => pickupRepo.getPickups(
            studentId: 's1',
            pickupDate: '2026-11-27',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_confirmed]));
      },
      build: build,
      act: (b) => b.add(const ParentPickupStudentChanged(studentId: 's1')),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.upcomingRecords.map((r) => r.id), ['p1', 'p_tomorrow']);
        expect(b.state.historyRecords.map((r) => r.id), ['p2']);
        for (final dateKey in const ['2026-11-30', '2026-12-01', '2026-11-27', '2026-11-26', '2026-11-25']) {
          verify(
            () => pickupRepo.getPickups(
              studentId: 's1',
              pickupDate: dateKey,
              cancellation: any(named: 'cancellation'),
            ),
          ).called(1);
        }
      },
    );

    test('P1-08: đóng ParentPickupBloc giữa lúc hủy lịch không ném StateError', () async {
      final cancelCompleter = Completer<Result<String?>>();
      when(() => pickupRepo.cancelPickup(pickupId: 'p1', reason: 'Bận')).thenAnswer((_) => cancelCompleter.future);
      when(
        () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_scheduled]));

      final bloc = build();
      bloc.add(const ParentPickupStudentChanged(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Bận'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final closeFuture = bloc.close();
      cancelCompleter.complete(const Result.success('Đã hủy'));
      await expectLater(closeFuture, completes);
    });
  });
}
