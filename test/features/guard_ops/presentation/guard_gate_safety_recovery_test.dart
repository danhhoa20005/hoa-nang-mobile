import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';

class _Repository extends Mock implements GuardOpsRepository {}

const _confirm = GuardGatePickupConfirmed(
  pickupId: 'pickup-a',
  identityVerified: true,
  requiresPhoto: false,
  requiresVehicle: false,
);
const _direct = GuardGateDirectHandoverSubmitted(
  studentId: 'student-a',
  studentName: 'Synthetic student',
  identityVerified: true,
  requiresPhoto: false,
  requiresVehicle: false,
);
const _undo = GuardGateUndoHandoverSubmitted(pickupId: 'pickup-a', reason: 'Synthetic correction');

GuardPickupRoster _roster(String classroomId, String dateKey, {bool departed = true}) => GuardPickupRoster(
  classroomId: classroomId,
  classroomName: 'Synthetic class',
  pickupDate: dateKey,
  items: [
    GuardPickupRosterItem(
      studentId: 'student-a',
      fullName: 'Synthetic student',
      confirmedPickupId: departed ? 'pickup-a' : null,
      departed: departed,
    ),
  ],
);

Future<void> _flush() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Repository repository;
  late GuardGatePickupBloc bloc;
  late DateTime now;
  Failure? rosterFailure;
  bool wrongScope = false;
  bool rosterDeparted = true;

  setUpAll(() {
    registerFallbackValue(const ConfirmGuardPickupParams(pickupId: 'pickup-a', identityVerified: true));
    registerFallbackValue(
      const GuardDirectHandoverParams(studentId: 'student-a', pickupDate: '2026-12-09', identityVerified: true),
    );
    registerFallbackValue(
      const GuardRequestOtpParams(studentId: 'student-b', fullName: 'Synthetic adult', phone: '0900000000'),
    );
  });

  setUp(() {
    repository = _Repository();
    now = DateTime.utc(2026, 12, 9, 8);
    rosterFailure = null;
    wrongScope = false;
    rosterDeparted = true;
    when(() => repository.getPickupClassrooms(cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => const Result.success([
        GuardClassroom(id: 'class-a', name: 'Synthetic class A'),
        GuardClassroom(id: 'class-b', name: 'Synthetic class B'),
      ]),
    );
    when(
      () => repository.getGateEvents(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repository.searchGuardStudents(
        search: any(named: 'search'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repository.getPickupRoster(
        classroomId: any(named: 'classroomId'),
        pickupDate: any(named: 'pickupDate'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) async {
      if (rosterFailure != null) return Result.failure(rosterFailure!);
      return Result.success(
        _roster(
          wrongScope ? 'class-other' : invocation.namedArguments[#classroomId] as String,
          invocation.namedArguments[#pickupDate] as String,
          departed: rosterDeparted,
        ),
      );
    });
    when(
      () => repository.getScheduledPickups(
        pickupDate: any(named: 'pickupDate'),
        classroomId: any(named: 'classroomId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    when(() => repository.confirmPickup(any()))
        .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    when(() => repository.directHandover(any()))
        .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    when(
      () => repository.undoHandover(
        pickupId: any(named: 'pickupId'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    bloc = GuardGatePickupBloc(repository, clock: () => now);
  });

  tearDown(() async => bloc.close());

  Future<void> start({String? dateKey}) async {
    bloc.add(GuardGateStarted(dateKey: dateKey));
    await _flush();
  }

  test('failed roster refresh cannot clear an unknown handover', () async {
    await start();
    bloc.add(_confirm);
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    rosterFailure = const NetworkFailure();
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    bloc.add(_confirm);
    await _flush();
    verify(() => repository.confirmPickup(any())).called(1);
  });

  test('undo timeout cannot be followed by another undo', () async {
    await start();
    bloc.add(_undo);
    await _flush();
    bloc.add(_undo);
    await _flush();
    verify(() => repository.undoHandover(pickupId: 'pickup-a', reason: 'Synthetic correction')).called(1);
    expect(bloc.state.unknownOutcome, isTrue);
  });

  test('reconciliation replaces stale visible roster with the verified result before unlocking', () async {
    await start();
    bloc.add(_undo);
    await _flush();
    expect(bloc.state.roster!.items.single.departed, isTrue);
    rosterDeparted = false;
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isFalse);
    expect(bloc.state.pendingWrite, isNull);
    expect(bloc.state.roster!.items.single.departed, isFalse);
  });

  test('a target row without the handover outcome is insufficient to unlock an unknown confirm', () async {
    await start();
    bloc.add(_confirm);
    await _flush();
    rosterDeparted = false;
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    expect(bloc.state.pendingWrite?.kind, GuardPendingWriteKind.handover);
    bloc.add(_confirm);
    await _flush();
    verify(() => repository.confirmPickup(any())).called(1);
  });

  test('a departed row cannot prove that an unknown undo was applied', () async {
    await start();
    bloc.add(_undo);
    await _flush();
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    expect(bloc.state.pendingWrite?.kind, GuardPendingWriteKind.undo);
    bloc.add(_undo);
    await _flush();
    verify(() => repository.undoHandover(pickupId: 'pickup-a', reason: 'Synthetic correction')).called(1);
  });

  test('changing classroom cannot use another class to reconcile the original write', () async {
    await start();
    bloc.add(_confirm);
    await _flush();
    when(
      () => repository.getPickupRoster(
        classroomId: 'class-a',
        pickupDate: any(named: 'pickupDate'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    bloc.add(const GuardGateClassroomSelected('class-b'));
    await _flush();
    expect(bloc.state.roster?.classroomId, 'class-b');
    expect(bloc.state.unknownOutcome, isTrue);
    expect(bloc.state.pendingWrite?.classroomId, 'class-a');
    expect(bloc.state.pendingWrite?.studentId, 'student-a');
  });

  test('a concurrent arrival cannot replace the ownership of an in-flight handover', () async {
    final response = Completer<Result<GuardPickupRecord>>();
    when(() => repository.confirmPickup(any())).thenAnswer((_) => response.future);
    when(
      () => repository.recordStudentArrival(
        studentId: any(named: 'studentId'),
        method: any(named: 'method'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    await start();
    bloc.add(_confirm);
    await _flush();
    bloc.add(const GuardGateArrivalRecorded(studentId: 'student-b', studentName: 'Synthetic B'));
    await _flush();
    verifyNever(
      () => repository.recordStudentArrival(
        studentId: any(named: 'studentId'),
        method: any(named: 'method'),
        note: any(named: 'note'),
      ),
    );
    response.complete(const Result.failure(TimeoutFailure(isMutation: true)));
    await _flush();
    expect(bloc.state.pendingWrite?.pickupId, 'pickup-a');
  });

  test('unknown confirm blocks unrelated OTP and arrival instead of clearing pending state', () async {
    when(() => repository.requestPickupOtp(any()))
        .thenAnswer((_) async => const Result.success(GuardPickupOtpChallenge(challengeId: 'challenge-b')));
    when(
      () => repository.recordStudentArrival(
        studentId: any(named: 'studentId'),
        method: any(named: 'method'),
        note: any(named: 'note'),
      ),
    ).thenAnswer(
      (_) async => const Result.success(
        GuardGateEvent(
          id: 'arrival-b',
          studentId: 'student-b',
          studentName: 'Synthetic B',
          gateDate: '2026-12-09',
          direction: 'arrival',
        ),
      ),
    );
    await start();
    bloc.add(_confirm);
    await _flush();
    bloc.add(
      const GuardGateOtpRequested(
        GuardRequestOtpParams(studentId: 'student-b', fullName: 'Synthetic adult', phone: '0900000000'),
      ),
    );
    await _flush();
    bloc.add(const GuardGateArrivalRecorded(studentId: 'student-b', studentName: 'Synthetic B'));
    await _flush();
    verifyNever(() => repository.requestPickupOtp(any()));
    verifyNever(
      () => repository.recordStudentArrival(
        studentId: any(named: 'studentId'),
        method: any(named: 'method'),
        note: any(named: 'note'),
      ),
    );
    expect(bloc.state.unknownOutcome, isTrue);
  });

  test('malformed post-write response locks until a successful scoped reconciliation', () async {
    when(() => repository.confirmPickup(any()))
        .thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));
    await start();
    bloc.add(_confirm);
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    wrongScope = true;
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    wrongScope = false;
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isFalse);
  });

  test('wrong roster scope never becomes writable state', () async {
    wrongScope = true;
    await start();
    expect(bloc.state.roster, isNull);
    expect(bloc.state.rosterFailure, isA<MalformedResponseFailure>());
    bloc.add(_direct);
    await _flush();
    verifyNever(() => repository.directHandover(any()));
  });

  test('historical roster rejects handover and undo writes', () async {
    await start(dateKey: '2026-12-08');
    for (final event in <GuardGatePickupEvent>[_confirm, _direct, _undo]) {
      bloc.add(event);
      await _flush();
    }
    verifyNever(() => repository.confirmPickup(any()));
    verifyNever(() => repository.directHandover(any()));
    verifyNever(
      () => repository.undoHandover(
        pickupId: any(named: 'pickupId'),
        reason: any(named: 'reason'),
      ),
    );
  });

  test('rollover blocks writes before refresh and today refresh requests the new school date', () async {
    now = DateTime.utc(2026, 12, 9, 16, 59, 59);
    await start();
    expect(bloc.state.todayKey, '2026-12-09');
    expect(bloc.state.canMutate(), isTrue);
    now = DateTime.utc(2026, 12, 9, 17, 0, 1);
    bloc.add(_direct);
    await _flush();
    verifyNever(() => repository.directHandover(any()));
    expect(bloc.state.todayKey, '2026-12-10');
    expect(bloc.state.canMutate(), isFalse);
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-10');
    expect(bloc.state.todayKey, '2026-12-10');
    expect(bloc.state.roster?.pickupDate, '2026-12-10');
    verify(
      () => repository.getPickupRoster(
        classroomId: 'class-a',
        pickupDate: '2026-12-10',
        cancellation: any(named: 'cancellation'),
      ),
    ).called(1);
    bloc.add(
      const GuardGateDirectHandoverSubmitted(
        studentId: 'student-a',
        studentName: 'Synthetic student',
        identityVerified: true,
        requiresPhoto: false,
        requiresVehicle: false,
        expectedDateKey: '2026-12-09',
      ),
    );
    await _flush();
    verifyNever(() => repository.directHandover(any()));
  });

  test('clock check refreshes today mode but preserves an explicitly viewed historical date', () async {
    await start();
    now = DateTime.utc(2026, 12, 9, 17, 0, 1);
    bloc.add(const GuardGateClockChecked());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-10');
    expect(bloc.state.todayKey, '2026-12-10');
    await start(dateKey: '2026-12-08');
    expect(bloc.state.todayKey, '2026-12-10');
    now = DateTime.utc(2026, 12, 10, 17, 0, 1);
    bloc.add(const GuardGateClockChecked());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-08');
    expect(bloc.state.todayKey, '2026-12-11');
    expect(bloc.state.canMutate(), isFalse);
    expect(bloc.state.canMutate('2026-12-10'), isFalse);
  });

  test('a roster completing after midnight exposes the new school day without enabling old-day writes', () async {
    now = DateTime.utc(2026, 12, 9, 16, 59, 59);
    final response = Completer<Result<GuardPickupRoster>>();
    when(
      () => repository.getPickupRoster(
        classroomId: 'class-a',
        pickupDate: '2026-12-09',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) => response.future);
    await start();
    now = DateTime.utc(2026, 12, 9, 17, 0, 1);
    response.complete(Result.success(_roster('class-a', '2026-12-09')));
    await _flush();
    expect(bloc.state.dateKey, '2026-12-09');
    expect(bloc.state.todayKey, '2026-12-10');
    expect(bloc.state.canMutate(), isFalse);
    bloc.add(_direct);
    await _flush();
    verifyNever(() => repository.directHandover(any()));
  });

  test('rollover never labels old arrival events as the new day when the new-day GET fails', () async {
    when(
      () => repository.getGateEvents(
        dateKey: '2026-12-09',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => const Result.success([
        GuardGateEvent(
          id: 'arrival-a',
          studentId: 'student-a',
          studentName: 'Synthetic student',
          gateDate: '2026-12-09',
          direction: 'arrival',
        ),
      ]),
    );
    await start();
    expect(bloc.state.gateEvents, hasLength(1));
    when(
      () => repository.getGateEvents(
        dateKey: '2026-12-10',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    now = DateTime.utc(2026, 12, 9, 17, 0, 1);
    bloc.add(const GuardGateClockChecked());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-10');
    expect(bloc.state.gateEvents, isEmpty);
  });

  test('an arrival completing after midnight cannot restore old-day gate events', () async {
    const event = GuardGateEvent(
      id: 'arrival-a',
      studentId: 'student-a',
      studentName: 'Synthetic student',
      gateDate: '2026-12-09',
      direction: 'arrival',
    );
    final response = Completer<Result<GuardGateEvent>>();
    when(() => repository.recordStudentArrival(studentId: 'student-a', method: 'manual', note: ''))
        .thenAnswer((_) => response.future);
    await start();
    bloc.add(const GuardGateArrivalRecorded(studentId: 'student-a', studentName: 'Synthetic student'));
    await _flush();
    now = DateTime.utc(2026, 12, 9, 17, 0, 1);
    bloc.add(const GuardGateClockChecked());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-10');
    when(
      () => repository.getGateEvents(
        dateKey: '2026-12-09',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([event]));
    response.complete(const Result.success(event));
    await _flush();
    expect(bloc.state.gateEvents, isEmpty);
  });

  test('OTP timeout stays unresolved because a roster GET is not an OTP receipt', () async {
    when(() => repository.requestPickupOtp(any()))
        .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    await start();
    bloc.add(
      const GuardGateOtpRequested(
        GuardRequestOtpParams(studentId: 'student-a', fullName: 'Synthetic adult', phone: '0900000000'),
      ),
    );
    await _flush();
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.unknownOutcome, isTrue);
    expect(bloc.state.pendingWrite?.kind, GuardPendingWriteKind.otp);
  });

  test('refresh of an explicitly selected historical day stays historical', () async {
    await start(dateKey: '2026-12-08');
    bloc.add(const GuardGateRefreshed());
    await _flush();
    expect(bloc.state.dateKey, '2026-12-08');
    bloc.add(_direct);
    await _flush();
    verifyNever(() => repository.directHandover(any()));
  });
}
