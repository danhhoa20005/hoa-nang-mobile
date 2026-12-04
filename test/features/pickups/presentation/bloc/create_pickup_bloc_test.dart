import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

const _today = '2026-11-30';
const _picker = AuthorizedPicker(id: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ');
const _detail = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé A'),
  authorizedPickers: [_picker],
);
const _created = PickupRecord(
  id: 'p99',
  studentId: 's1',
  pickupDate: _today,
  expectedPickupTime: '16:30',
  picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Ngọc'),
  status: 'scheduled',
);

void main() {
  late _MockPickupRepo pickupRepo;
  late _MockStudentRepo studentRepo;

  setUpAll(() {
    registerFallbackValue(const CreatePickupParams(studentId: 's1', pickerId: 'pk1', pickupDate: _today));
  });

  setUp(() {
    pickupRepo = _MockPickupRepo();
    studentRepo = _MockStudentRepo();
  });

  CreatePickupBloc build() => CreatePickupBloc(
    getStudentDetail: GetStudentDetail(studentRepo),
    createPickup: CreatePickup(pickupRepo, today: () => _today),
    today: () => _today,
  );

  group('CreatePickupBloc', () {
    blocTest<CreatePickupBloc, CreatePickupState>(
      'tải danh sách người đón và đăng ký thành công',
      setUp: () {
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_detail));
        when(() => pickupRepo.createPickup(any())).thenAnswer((_) async => const Result.success(_created));
      },
      build: build,
      act: (b) async {
        b.add(const CreatePickupStarted(studentId: 's1'));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        b
          ..add(const CreatePickupTimeChanged('16:30'))
          ..add(const CreatePickupNoteChanged('Cổng chính'))
          ..add(const CreatePickupSubmitted());
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.success);
        expect(b.state.createdRecord?.id, 'p99');
      },
    );

    blocTest<CreatePickupBloc, CreatePickupState>(
      'không cho chọn ngày quá khứ và chặn gửi khi thiếu picker',
      build: build,
      seed: () => const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [_picker],
        pickupDate: _today,
      ),
      act: (b) {
        b
          ..add(const CreatePickupDateChanged('2026-11-29'))
          ..add(const CreatePickupSubmitted());
      },
      verify: (b) {
        expect(b.state.pickupDate, _today);
        expect(b.state.submitFailure, const ValidationFailure(code: 'PICKUP_PICKER_REQUIRED'));
        verifyNever(() => pickupRepo.createPickup(any()));
      },
    );

    blocTest<CreatePickupBloc, CreatePickupState>(
      'double submit bị chặn bởi droppable (chỉ gọi createPickup 1 lần)',
      setUp: () {
        when(() => pickupRepo.createPickup(any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return const Result.success(_created);
        });
      },
      build: build,
      seed: () => const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [_picker],
        selectedPickerId: 'pk1',
        pickupDate: _today,
      ),
      act: (b) {
        b
          ..add(const CreatePickupSubmitted())
          ..add(const CreatePickupSubmitted());
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(() => pickupRepo.createPickup(any())).called(1),
    );

    test('P1-08 & P2-18: isDirty đổi chính xác và đóng CreatePickupBloc giữa lúc gửi không ném StateError', () async {
      final submitCompleter = Completer<Result<PickupRecord>>();
      when(
        () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(() => pickupRepo.createPickup(any())).thenAnswer((_) => submitCompleter.future);

      final bloc = build();
      bloc.add(const CreatePickupStarted(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.isDirty, isFalse);

      bloc.add(const CreatePickupNoteChanged('Đón sớm 15 phút'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.isDirty, isTrue);

      bloc.add(const CreatePickupSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final closeFuture = bloc.close();
      submitCompleter.complete(const Result.success(_created));
      await expectLater(closeFuture, completes);
    });

    test(
      'STATE-03: khóa thay đổi người đón/ngày/giờ/ghi chú khi đang submitting và chặn gửi lại sau success',
      () async {
        final submitCompleter = Completer<Result<PickupRecord>>();
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_detail));
        when(() => pickupRepo.createPickup(any())).thenAnswer((_) => submitCompleter.future);

        final bloc = build();
        bloc.add(const CreatePickupStarted(studentId: 's1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CreatePickupNoteChanged('Ghi chú gốc'));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const CreatePickupSubmitted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.submitStatus, SubmitStatus.submitting);

        // Sửa trong lúc đang gửi phải bị bỏ qua.
        bloc
          ..add(const CreatePickupNoteChanged('Sửa lúc gửi'))
          ..add(const CreatePickupTimeChanged('17:00'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.note, 'Ghi chú gốc');
        expect(bloc.state.expectedPickupTime, isNull);

        submitCompleter.complete(const Result.success(_created));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.submitStatus, SubmitStatus.success);

        // Bấm gửi lại sau success (trước khi pop) không gọi API lần 2.
        bloc.add(const CreatePickupSubmitted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verify(() => pickupRepo.createPickup(any())).called(1);
        await bloc.close();
      },
    );
  });
}
