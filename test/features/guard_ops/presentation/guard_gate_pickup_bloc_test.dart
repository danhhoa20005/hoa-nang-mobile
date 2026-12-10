import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

const _pickupRecord = GuardPickupRecord(
  id: 'rec1',
  studentId: 's1',
  studentName: 'Bé Minh Anh',
  className: 'Lớp Mầm 1',
  pickupDate: '2026-12-03',
  status: 'confirmed',
  picker: GuardPickupPicker(
    pickerId: 'p1',
    fullName: 'Anh Tuấn',
    photoUrl: 'https://cdn.kindexa.vn/p1.jpg',
    vehiclePlate: '51G-99999',
  ),
);

const _roster = GuardPickupRoster(
  classroomId: 'c1',
  classroomName: 'Lớp Mầm 1',
  pickupDate: '2026-12-03',
  totalStudents: 1,
  presentCount: 1,
  departedCount: 1,
  waitingCount: 0,
  items: [GuardPickupRosterItem(studentId: 's1', fullName: 'Bé Minh Anh', confirmedPickupId: 'rec1', departed: true)],
);

void main() {
  late _MockGuardOpsRepository repo;

  setUpAll(() {
    registerFallbackValue(const ConfirmGuardPickupParams(pickupId: 'rec1', identityVerified: true));
    registerFallbackValue(
      const GuardDirectHandoverParams(studentId: 's1', pickupDate: '2026-12-03', identityVerified: true),
    );
    registerFallbackValue(const GuardRequestOtpParams(studentId: 's1', fullName: 'Cô Lan', phone: '0901234567'));
  });

  setUp(() {
    repo = _MockGuardOpsRepository();
    when(
      () => repo.getPickupRoster(
        classroomId: any(named: 'classroomId'),
        pickupDate: any(named: 'pickupDate'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_roster));
    when(
      () => repo.getScheduledPickups(
        pickupDate: any(named: 'pickupDate'),
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
  });

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'chặn confirmPickup khi thiếu identityVerified (không gọi API)',
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) => bloc.add(
      const GuardGatePickupConfirmed(
        pickupId: 'rec1',
        identityVerified: false,
        requiresPhoto: false,
        requiresVehicle: false,
      ),
    ),
    expect: () => [
      isA<GuardGatePickupState>()
          .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
          .having((s) => s.submitFailure, 'submitFailure', isA<ValidationFailure>()),
      isA<GuardGatePickupState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
    ],
    verify: (_) => verifyNever(() => repo.confirmPickup(any())),
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'chặn confirmPickup khi có photoURL nhưng photoCompared=false',
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) => bloc.add(
      const GuardGatePickupConfirmed(
        pickupId: 'rec1',
        identityVerified: true,
        requiresPhoto: true,
        photoCompared: false,
        requiresVehicle: false,
      ),
    ),
    expect: () => [
      isA<GuardGatePickupState>()
          .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
          .having((s) => s.submitFailure?.message, 'message', contains('ảnh')),
      isA<GuardGatePickupState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
    ],
    verify: (_) => verifyNever(() => repo.confirmPickup(any())),
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'chặn directHandover khi có vehiclePlate nhưng vehicleCompared=false',
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) => bloc.add(
      const GuardGateDirectHandoverSubmitted(
        studentId: 's1',
        studentName: 'Bé Minh Anh',
        identityVerified: true,
        requiresPhoto: true,
        photoCompared: true,
        requiresVehicle: true,
        vehicleCompared: false,
      ),
    ),
    expect: () => [
      isA<GuardGatePickupState>()
          .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
          .having((s) => s.submitFailure?.message, 'message', contains('biển số')),
      isA<GuardGatePickupState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
    ],
    verify: (_) => verifyNever(() => repo.directHandover(any())),
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'confirmPickup đủ cả 3 xác nhận gọi API và tải lại roster (không cập nhật lạc quan)',
    setUp: () {
      when(() => repo.confirmPickup(any())).thenAnswer((_) async => const Result.success(_pickupRecord));
    },
    seed: () => const GuardGatePickupState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      todayKey: '2026-12-03',
      selectedClassroomId: 'c1',
    ),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) => bloc.add(
      const GuardGatePickupConfirmed(
        pickupId: 'rec1',
        identityVerified: true,
        requiresPhoto: true,
        photoCompared: true,
        requiresVehicle: true,
        vehicleCompared: true,
      ),
    ),
    verify: (_) {
      verify(() => repo.confirmPickup(any())).called(1);
      verify(
        () => repo.getPickupRoster(
          classroomId: 'c1',
          pickupDate: '2026-12-03',
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'GuardGateArrivalRecorded chỉ gọi recordStudentArrival (arrival-only) và tải lại nhật ký cổng',
    setUp: () {
      when(() => repo.recordStudentArrival(studentId: 's1', method: 'manual', note: '')).thenAnswer(
        (_) async => const Result.success(
          GuardGateEvent(
            id: 'ge1',
            studentId: 's1',
            studentName: 'Bé Minh Anh',
            gateDate: '2026-12-03',
            direction: 'arrival',
          ),
        ),
      );
      when(() => repo.getGateEvents(dateKey: '2026-12-03')).thenAnswer(
        (_) async => const Result.success([
          GuardGateEvent(
            id: 'ge1',
            studentId: 's1',
            studentName: 'Bé Minh Anh',
            gateDate: '2026-12-03',
            direction: 'arrival',
          ),
        ]),
      );
    },
    seed: () => const GuardGatePickupState(status: LoadStatus.success, dateKey: '2026-12-03', todayKey: '2026-12-03'),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 1, 0)),
    act: (bloc) => bloc.add(const GuardGateArrivalRecorded(studentId: 's1', studentName: 'Bé Minh Anh')),
    verify: (bloc) {
      verify(() => repo.recordStudentArrival(studentId: 's1', method: 'manual', note: '')).called(1);
      expect(bloc.state.gateEvents.single.isArrival, isTrue);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'chặn undoHandover khi lý do rỗng và gọi API + tải lại roster khi có lý do hợp lệ',
    setUp: () {
      when(() => repo.undoHandover(pickupId: 'rec1', reason: 'Nhầm người đón')).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRecord(
            id: 'rec1',
            studentId: 's1',
            studentName: 'Bé Minh Anh',
            className: 'Lớp Mầm 1',
            pickupDate: '2026-12-03',
            status: 'cancelled',
            picker: GuardPickupPicker(pickerId: 'p1', fullName: 'Anh Tuấn'),
          ),
        ),
      );
    },
    seed: () => const GuardGatePickupState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      todayKey: '2026-12-03',
      selectedClassroomId: 'c1',
    ),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'rec1', reason: '   '));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'rec1', reason: 'Nhầm người đón'));
    },
    wait: const Duration(milliseconds: 40),
    verify: (_) {
      verifyNever(() => repo.undoHandover(pickupId: 'rec1', reason: '   '));
      verify(() => repo.undoHandover(pickupId: 'rec1', reason: 'Nhầm người đón')).called(1);
      verify(
        () => repo.getPickupRoster(
          classroomId: 'c1',
          pickupDate: '2026-12-03',
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'chặn mã OTP không đủ 6 chữ số và xác thực OTP 6 chữ số hợp lệ',
    setUp: () {
      when(() => repo.verifyPickupOtp(challengeId: 'ch1', otp: '123456'))
          .thenAnswer((_) async => const Result.success(_pickupRecord));
    },
    seed: () => const GuardGatePickupState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      todayKey: '2026-12-03',
      selectedClassroomId: 'c1',
      otpChallenge: GuardPickupOtpChallenge(challengeId: 'ch1', phoneLast4: '6789'),
    ),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(const GuardGateOtpVerified(challengeId: 'ch1', otp: '123'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const GuardGateOtpVerified(challengeId: 'ch1', otp: '123456'));
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      verifyNever(() => repo.verifyPickupOtp(challengeId: 'ch1', otp: '123'));
      verify(() => repo.verifyPickupOtp(challengeId: 'ch1', otp: '123456')).called(1);
      expect(bloc.state.verifiedOtpPickup?.id, 'rec1');
      expect(bloc.state.otpChallenge, isNull);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'giải mã QR hợp lệ lưu qrResult và bỏ qua khi mã rỗng',
    setUp: () {
      when(() => repo.resolveQrCode('PICKUP:ABC123'))
          .thenAnswer((_) async => const Result.success(GuardQrResolveResult(type: 'pickup', pickup: _pickupRecord)));
    },
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(const GuardGateQrResolved('   '));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const GuardGateQrResolved('PICKUP:ABC123'));
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      verify(() => repo.resolveQrCode('PICKUP:ABC123')).called(1);
      expect(bloc.state.qrResult?.isPickup, isTrue);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'confirmPickup gặp TimeoutFailure bật unknownOutcome=true và GuardGateRefreshed xóa cờ khi tải lại xong',
    setUp: () {
      when(() => repo.confirmPickup(any()))
          .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      when(() => repo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([GuardClassroom(id: 'c1', name: 'Lớp Mầm 1')]));
      when(
        () => repo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.searchGuardStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
    },
    seed: () => const GuardGatePickupState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      todayKey: '2026-12-03',
      selectedClassroomId: 'c1',
    ),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'rec1',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isTrue);
      expect(bloc.state.unknownOutcomeMessage, isNotNull);
      bloc.add(const GuardGateRefreshed());
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      expect(bloc.state.unknownOutcome, isFalse);
      expect(bloc.state.unknownOutcomeMessage, isNull);
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'arrival chưa rõ kết quả giữ pending gốc và chặn undo không liên quan',
    setUp: () {
      when(() => repo.recordStudentArrival(studentId: 's1', method: 'manual', note: ''))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => repo.undoHandover(pickupId: 'rec1', reason: 'Nhầm'))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
    },
    seed: () => const GuardGatePickupState(status: LoadStatus.success, dateKey: '2026-12-03', todayKey: '2026-12-03'),
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(const GuardGateArrivalRecorded(studentId: 's1', studentName: 'Bé Minh Anh'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isTrue);
      bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'rec1', reason: 'Nhầm'));
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      expect(bloc.state.unknownOutcome, isTrue);
      expect(bloc.state.unknownOutcomeMessage, contains('đến cổng'));
      expect(bloc.state.pendingWrite?.kind, GuardPendingWriteKind.arrival);
      expect(bloc.state.pendingWrite?.studentId, 's1');
      verifyNever(() => repo.undoHandover(pickupId: 'rec1', reason: 'Nhầm'));
    },
  );

  blocTest<GuardGatePickupBloc, GuardGatePickupState>(
    'G10 GuardGateStudentSearchChanged hỗ trợ phân trang Tải thêm (page 1 -> page 2) và chống trùng lặp',
    setUp: () {
      final page1 = List<GuardStudentSummary>.generate(
        10,
        (i) => GuardStudentSummary(id: 's$i', fullName: 'Bé $i', studentCode: 'HS0$i', className: 'Mầm 1'),
      );
      const page2 = [
        GuardStudentSummary(id: 's9', fullName: 'Bé 9', studentCode: 'HS09', className: 'Mầm 1'),
        GuardStudentSummary(id: 's10', fullName: 'Bé 10', studentCode: 'HS10', className: 'Mầm 2'),
      ];
      when(
        () => repo.searchGuardStudents(
          search: 'Bé',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(page1));
      when(
        () => repo.searchGuardStudents(
          search: 'Bé',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(page2));
    },
    build: () => GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
    act: (bloc) async {
      bloc.add(const GuardGateStudentSearchChanged('Bé'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.students.length, 10);
      expect(bloc.state.studentsHasMore, isTrue);
      bloc.add(const GuardGateStudentSearchChanged('Bé', loadMore: true));
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      expect(bloc.state.students.length, 11);
      expect(bloc.state.studentsPage, 2);
      expect(bloc.state.studentsHasMore, isFalse);
      verify(
        () => repo.searchGuardStudents(
          search: 'Bé',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
      verify(
        () => repo.searchGuardStudents(
          search: 'Bé',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
    },
  );

  test(
    'F-27 P0-2: đổi lớp xóa roster/pickups lớp A ngay khi lớp B lỗi và bỏ qua phản hồi trễ (lỗi && CancelledFailure)',
    () async {
      final slowRosterA = Completer<Result<GuardPickupRoster>>();
      final slowPickupsA = Completer<Result<List<GuardPickupRecord>>>();
      const rosterB = GuardPickupRoster(
        classroomId: 'c2',
        classroomName: 'Lớp Chồi 2',
        pickupDate: '2026-12-03',
        totalStudents: 2,
        presentCount: 2,
        departedCount: 0,
        waitingCount: 2,
      );

      when(
        () => repo.getPickupRoster(
          classroomId: 'c1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => slowRosterA.future);
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: 'c1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => slowPickupsA.future);
      when(
        () => repo.getPickupRoster(
          classroomId: 'c2',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(rosterB));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: 'c2',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final bloc = GuardGatePickupBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0));
      bloc.emit(
        const GuardGatePickupState(
          status: LoadStatus.success,
          dateKey: '2026-12-03',
          todayKey: '2026-12-03',
          selectedClassroomId: 'c1',
          roster: _roster,
          scheduledPickups: [_pickupRecord],
        ),
      );

      // Chuyển sang c2 khi c2 lỗi -> KHÔNG được giữ lại trẻ của c1 dưới tiêu đề c2
      when(
        () => repo.getPickupRoster(
          classroomId: 'c3',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải lớp c3')));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: 'c3',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải lịch đón c3')));

      bloc.add(const GuardGateClassroomSelected('c3'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.selectedClassroomId, 'c3');
      expect(bloc.state.roster, isNull);
      expect(bloc.state.scheduledPickups, isEmpty);
      expect(bloc.state.rosterFailure, isA<NetworkFailure>());

      // Lỗi tìm kiếm được hiển thị ra state.searchFailure thay vì nuốt im lặng
      when(
        () => repo.searchGuardStudents(
          search: 'err',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tìm kiếm')));
      bloc.add(const GuardGateStudentSearchChanged('err'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.searchFailure, isA<NetworkFailure>());

      // Race: chọn c1 (chậm) -> chọn ngay c2 (nhanh) -> c1 trả về 1 success + 1 CancelledFailure
      bloc.add(const GuardGateClassroomSelected('c1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const GuardGateClassroomSelected('c2'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.roster?.classroomId, 'c2');

      slowRosterA.complete(const Result.success(_roster));
      slowPickupsA.complete(const Result.failure(CancelledFailure()));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.selectedClassroomId, 'c2');
      expect(bloc.state.roster?.classroomId, 'c2');
      await bloc.close();
    },
  );
}
