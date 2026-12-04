import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late GuardOpsRepositoryImpl repo;

  setUp(() {
    api = _MockApiClient();
    repo = GuardOpsRepositoryImpl(api, clock: () => DateTime.utc(2026, 12, 3, 1, 0), random: Random(42));
  });

  test(
    'recordStudentArrival LUÔN gửi direction="arrival" qua /guard/gate-events (tuyệt đối không departure)',
    () async {
      when(() => api.post(ApiEndpoints.guardGateEvents, body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'ge1',
            'studentId': 's1',
            'studentName': 'Bé An',
            'gateDate': '2026-12-03',
            'direction': 'arrival',
          },
        },
      );

      final res = await repo.recordStudentArrival(studentId: 's1', note: 'Đến cổng sáng');
      expect(res.isSuccess, isTrue);

      final captured =
          verify(() => api.post(ApiEndpoints.guardGateEvents, body: captureAny(named: 'body'))).captured.single
              as Map<String, Object?>;
      expect(captured['direction'], 'arrival');
      expect(captured['studentId'], 's1');
      expect(captured['clientEventId'], isA<String>());
      expect(captured['occurredAt'], '2026-12-03T01:00:00.000Z');
    },
  );

  test(
    'confirmPickup và directHandover gửi đầy đủ cờ đối chiếu identityVerified/photoCompared/vehicleCompared',
    () async {
      when(() => api.patch(ApiEndpoints.pickupConfirm('p1'), body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'p1',
            'studentId': 's1',
            'studentName': 'Bé An',
            'pickupDate': '2026-12-03',
            'status': 'confirmed',
            'picker': {'fullName': 'Anh Tuấn'},
          },
        },
      );
      when(() => api.post(ApiEndpoints.directHandover, body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'p2',
            'studentId': 's2',
            'studentName': 'Bé Bình',
            'pickupDate': '2026-12-03',
            'status': 'confirmed',
            'picker': {'fullName': 'Chị Hoa'},
          },
        },
      );

      await repo.confirmPickup(
        const ConfirmGuardPickupParams(
          pickupId: 'p1',
          identityVerified: true,
          photoCompared: true,
          vehicleCompared: true,
          confirmationNote: 'Đúng người đón',
        ),
      );
      final confirmBody =
          verify(() => api.patch(ApiEndpoints.pickupConfirm('p1'), body: captureAny(named: 'body'))).captured.single
              as Map<String, Object?>;
      expect(confirmBody['identityVerified'], isTrue);
      expect(confirmBody['photoCompared'], isTrue);
      expect(confirmBody['vehicleCompared'], isTrue);

      await repo.directHandover(
        const GuardDirectHandoverParams(
          studentId: 's2',
          pickupDate: '2026-12-03',
          identityVerified: true,
          photoCompared: true,
          vehicleCompared: true,
          pickerFullName: 'Chị Hoa',
          otpId: 'otp-99',
        ),
      );
      final directBody =
          verify(() => api.post(ApiEndpoints.directHandover, body: captureAny(named: 'body'))).captured.single
              as Map<String, Object?>;
      expect(directBody['identityVerified'], isTrue);
      expect(directBody['photoCompared'], isTrue);
      expect(directBody['vehicleCompared'], isTrue);
      expect(directBody['otpId'], 'otp-99');
    },
  );

  test('updateIncidentStatus chỉ cho phép in_progress hoặc handed_over (tuyệt đối không có closed)', () async {
    expect(GuardIncidentUpdateStatus.values.map((s) => s.apiValue).toList(), ['in_progress', 'handed_over']);
    expect(GuardIncidentUpdateStatus.values.map((s) => s.apiValue), isNot(contains('closed')));

    when(() => api.patch(ApiEndpoints.guardIncident('inc1'), body: any(named: 'body'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          '_id': 'inc1',
          'incidentDate': '2026-12-03',
          'category': 'traffic',
          'severity': 'normal',
          'location': 'Cổng chính',
          'description': 'Ùn tắc',
          'status': 'in_progress',
        },
      },
    );

    final resInProgress = await repo.updateIncidentStatus(
      incidentId: 'inc1',
      status: GuardIncidentUpdateStatus.inProgress,
      resolutionNote: 'Đang phân luồng trước cổng',
    );
    expect(resInProgress.isSuccess, isTrue);

    final resHandedOver = await repo.updateIncidentStatus(
      incidentId: 'inc1',
      status: GuardIncidentUpdateStatus.handedOver,
      resolutionNote: 'Đã bàn giao cho thầy phó hiệu trưởng',
    );
    expect(resHandedOver.isSuccess, isTrue);

    final bodies = verify(
      () => api.patch(ApiEndpoints.guardIncident('inc1'), body: captureAny(named: 'body')),
    ).captured.cast<Map<String, Object?>>();
    expect(bodies[0]['status'], 'in_progress');
    expect(bodies[1]['status'], 'handed_over');
    expect(bodies.every((b) => b['status'] != 'closed'), isTrue);
  });

  test('createHandover và acceptHandover gọi đúng endpoint và giữ DTO không cần childrenSnapshot', () async {
    when(() => api.post(ApiEndpoints.guardHandovers, body: any(named: 'body'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          '_id': 'ho-1',
          'handoverDate': '2026-12-03',
          'shiftName': 'morning',
          'receiverId': 'u2',
          'receiverName': 'Anh Hùng',
          'handedOverBy': 'u1',
          'handedOverByName': 'Anh Nam',
          'status': 'pending',
          'visitorsRemaining': 1,
          'openIncidents': 0,
        },
      },
    );
    when(() => api.patch(ApiEndpoints.guardHandoverAccept('ho-1'), body: any(named: 'body'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          '_id': 'ho-1',
          'handoverDate': '2026-12-03',
          'shiftName': 'morning',
          'receiverId': 'u2',
          'receiverName': 'Anh Hùng',
          'status': 'accepted',
          'acceptanceNote': 'Đã kiểm đếm đủ chìa khóa',
        },
      },
    );

    final created = await repo.createHandover(
      const CreateGuardHandoverParams(
        shiftName: GuardShiftName.morning,
        receiverId: 'u2',
        keysAndEquipment: '2 bộ đàm',
        notes: 'Ca trực ổn định',
      ),
    );
    expect(created.valueOrNull?.childrenRemaining, isNull);
    expect(created.valueOrNull?.isPending, isTrue);

    final accepted = await repo.acceptHandover(handoverId: 'ho-1', acceptanceNote: 'Đã kiểm đếm đủ chìa khóa');
    expect(accepted.valueOrNull?.isAccepted, isTrue);
    expect(accepted.valueOrNull?.acceptanceNote, 'Đã kiểm đếm đủ chìa khóa');
  });

  test(
    'getPickupClassrooms và searchGuardStudents dùng route cho guard (không gọi /classrooms hay /students)',
    () async {
      when(() => api.get(ApiEndpoints.pickupClassrooms, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'c1', 'name': 'Lớp Mầm 1'},
          ],
        },
      );
      when(
        () => api.get(
          ApiEndpoints.guardStudents,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'success': true, 'data': <Object?>[]});

      final classesRes = await repo.getPickupClassrooms();
      final studentsRes = await repo.searchGuardStudents(search: 'Minh');

      expect(classesRes.valueOrNull, hasLength(1));
      expect(studentsRes.isSuccess, isTrue);
      verifyNever(() => api.get(ApiEndpoints.classrooms, query: any(named: 'query')));
      verifyNever(() => api.get(ApiEndpoints.students, query: any(named: 'query')));
    },
  );

  test('activateEmergencyMode gửi POST /guard/emergency-mode và getEmergencyMode xử lý data:null an toàn', () async {
    when(
      () => api.get(ApiEndpoints.guardEmergencyMode, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => {'success': true, 'data': null});
    when(() => api.post(ApiEndpoints.guardEmergencyMode, body: any(named: 'body'))).thenAnswer(
      (_) async => {
        'success': true,
        'data': {
          '_id': 'em1',
          'level': 'fire',
          'title': 'Cảnh báo cháy khu bếp',
          'instructions': 'Sơ tán trẻ ra sân trước',
          'status': 'active',
        },
      },
    );

    final emptyRes = await repo.getEmergencyMode();
    expect(emptyRes.isSuccess, isTrue);
    expect(emptyRes.valueOrNull, isNull);

    final activeRes = await repo.activateEmergencyMode(
      const ActivateGuardEmergencyParams(
        level: GuardEmergencyLevel.fire,
        title: 'Cảnh báo cháy khu bếp',
        instructions: 'Sơ tán trẻ ra sân trước',
      ),
    );
    expect(activeRes.valueOrNull?.isActive, isTrue);
    expect(activeRes.valueOrNull?.level, GuardEmergencyLevel.fire);
  });

  test('F-27 P0-2: readList trả MalformedResponseFailure khi API trả data sai kiểu thay vì danh sách rỗng', () async {
    when(
      () => api.get(ApiEndpoints.pickupClassrooms, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => {'success': true, 'data': null});
    when(
      () => api.get(
        ApiEndpoints.guardVisitors,
        query: any(named: 'query'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => {
        'success': true,
        'data': {'unexpected': 'map'},
      },
    );

    final classesRes = await repo.getPickupClassrooms();
    final visitorsRes = await repo.getVisitors(dateKey: '2026-12-03');

    expect(classesRes.failureOrNull, isA<MalformedResponseFailure>());
    expect(visitorsRes.failureOrNull, isA<MalformedResponseFailure>());
  });
}
