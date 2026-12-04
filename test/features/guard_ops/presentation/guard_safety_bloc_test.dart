import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

void main() {
  late _MockGuardOpsRepository repo;

  setUpAll(() {
    registerFallbackValue(GuardIncidentUpdateStatus.inProgress);
    registerFallbackValue(
      const ActivateGuardEmergencyParams(
        level: GuardEmergencyLevel.security,
        title: 'Test',
        instructions: 'Test instructions',
      ),
    );
  });

  setUp(() {
    repo = _MockGuardOpsRepository();
    when(
      () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(null));
    when(
      () => repo.getIncidents(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repo.getHandovers(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repo.getReceivers(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([]));
  });

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'chặn cập nhật sự cố đã handed_over (409 guard — không gọi API)',
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 3, 0)),
    act: (bloc) => bloc.add(
      const GuardIncidentStatusUpdated(
        incidentId: 'inc1',
        currentStatus: 'handed_over',
        nextStatus: GuardIncidentUpdateStatus.inProgress,
      ),
    ),
    expect: () => [
      isA<GuardSafetyState>()
          .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
          .having((s) => s.submitFailure, 'submitFailure', isA<ConflictFailure>()),
      isA<GuardSafetyState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
    ],
    verify: (_) => verifyNever(
      () => repo.updateIncidentStatus(
        incidentId: any(named: 'incidentId'),
        status: any(named: 'status'),
        resolutionNote: any(named: 'resolutionNote'),
      ),
    ),
  );

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'cho phép bảo vệ chuyển sự cố open sang handed_over và tải lại danh sách',
    setUp: () {
      when(
        () => repo.updateIncidentStatus(
          incidentId: 'inc2',
          status: GuardIncidentUpdateStatus.handedOver,
          resolutionNote: 'Bàn giao BGH',
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardIncident(
            id: 'inc2',
            incidentDate: '2026-12-03',
            category: 'unauthorized_person',
            severity: 'serious',
            location: 'Cổng chính',
            description: 'Người lạ',
            status: 'handed_over',
          ),
        ),
      );
    },
    seed: () => const GuardSafetyState(status: LoadStatus.success, dateKey: '2026-12-03'),
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 3, 0)),
    act: (bloc) => bloc.add(
      const GuardIncidentStatusUpdated(
        incidentId: 'inc2',
        currentStatus: 'open',
        nextStatus: GuardIncidentUpdateStatus.handedOver,
        resolutionNote: 'Bàn giao BGH',
      ),
    ),
    verify: (_) {
      verify(
        () => repo.updateIncidentStatus(
          incidentId: 'inc2',
          status: GuardIncidentUpdateStatus.handedOver,
          resolutionNote: 'Bàn giao BGH',
        ),
      ).called(1);
    },
  );

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'chặn cập nhật sự cố đã closed (không gọi API)',
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 3, 0)),
    act: (bloc) => bloc.add(
      const GuardIncidentStatusUpdated(
        incidentId: 'inc3',
        currentStatus: 'closed',
        nextStatus: GuardIncidentUpdateStatus.handedOver,
      ),
    ),
    expect: () => [
      isA<GuardSafetyState>()
          .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
          .having((s) => s.submitFailure, 'submitFailure', isA<ConflictFailure>()),
      isA<GuardSafetyState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
    ],
    verify: (_) => verifyNever(
      () => repo.updateIncidentStatus(
        incidentId: any(named: 'incidentId'),
        status: any(named: 'status'),
        resolutionNote: any(named: 'resolutionNote'),
      ),
    ),
  );

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'kích hoạt chế độ khẩn cấp gọi activateEmergencyMode và cập nhật activeEmergency',
    setUp: () {
      const activated = GuardEmergencyMode(
        id: 'em-live',
        level: GuardEmergencyLevel.fire,
        title: 'Báo khói khu bếp',
        instructions: 'Sơ tán ra sân trước ngay lập tức',
        status: 'active',
      );
      when(() => repo.activateEmergencyMode(any())).thenAnswer((_) async => const Result.success(activated));
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(activated));
    },
    seed: () => const GuardSafetyState(status: LoadStatus.success, dateKey: '2026-12-03'),
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 3, 0)),
    act: (bloc) => bloc.add(
      const GuardEmergencyActivated(
        ActivateGuardEmergencyParams(
          level: GuardEmergencyLevel.fire,
          title: 'Báo khói khu bếp',
          instructions: 'Sơ tán ra sân trước ngay lập tức',
        ),
      ),
    ),
    verify: (bloc) {
      verify(() => repo.activateEmergencyMode(any())).called(1);
      expect(bloc.state.activeEmergency?.isActive, isTrue);
      expect(bloc.state.activeEmergency?.level, GuardEmergencyLevel.fire);
    },
  );

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'F-27 P0-2 & P1-5: giữ nguyên activeEmergency khi getEmergencyMode lỗi tạm thời và xóa handovers cũ khi đổi ngày lỗi',
    setUp: () {
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng tạm thời')));
      when(
        () => repo.getIncidents(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getHandovers(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Lỗi tải bàn giao')));
    },
    seed: () => const GuardSafetyState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      activeEmergency: GuardEmergencyMode(
        id: 'em-active',
        level: GuardEmergencyLevel.lockdown,
        title: 'Phong tỏa cổng',
        instructions: 'Đóng cổng ngay',
        status: 'active',
      ),
      handovers: [
        GuardShiftHandover(
          id: 'ho-old',
          handoverDate: '2026-12-03',
          shiftName: GuardShiftName.morning,
          receiverName: 'Anh Hùng',
          status: 'pending',
        ),
      ],
    ),
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 4, 3, 0)),
    act: (bloc) => bloc.add(const GuardSafetyLoaded(dateKey: '2026-12-04')),
    wait: const Duration(milliseconds: 30),
    verify: (bloc) {
      expect(bloc.state.activeEmergency?.id, 'em-active');
      expect(bloc.state.activeEmergency?.isActive, isTrue);
      expect(bloc.state.emergencyFailure, isA<NetworkFailure>());
      expect(bloc.state.dateKey, '2026-12-04');
      expect(bloc.state.handovers, isEmpty);
    },
  );

  blocTest<GuardSafetyBloc, GuardSafetyState>(
    'F-27 P0-2: GuardSafetyBloc bật unknownOutcome=true khi kích hoạt khẩn cấp gặp TimeoutFailure và xóa khi tải lại',
    setUp: () {
      when(
        () => repo.activateEmergencyMode(any()),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    },
    seed: () => const GuardSafetyState(status: LoadStatus.success, dateKey: '2026-12-03'),
    build: () => GuardSafetyBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 3, 0)),
    act: (bloc) async {
      bloc.add(
        const GuardEmergencyActivated(
          ActivateGuardEmergencyParams(level: GuardEmergencyLevel.fire, title: 'Báo khói', instructions: 'Sơ tán'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unknownOutcome, isTrue);
      bloc.add(const GuardSafetyRefreshed());
    },
    wait: const Duration(milliseconds: 40),
    verify: (bloc) {
      expect(bloc.state.unknownOutcome, isFalse);
    },
  );
}
