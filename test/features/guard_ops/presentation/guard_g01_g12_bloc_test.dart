import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_log_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_quick_search_bloc.dart';

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

void main() {
  late _MockGuardOpsRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const CreateGuardIncidentParams(
        category: 'invalid_picker',
        severity: 'serious',
        location: 'Cổng chính',
        description: 'Người đón không khớp giấy tờ',
      ),
    );
    registerFallbackValue(GuardIncidentUpdateStatus.inProgress);
  });

  setUp(() {
    repo = _MockGuardOpsRepository();
  });

  group('GuardDashboardBloc (G01 + G11)', () {
    void stubFullDashboard({
      Result<List<GuardPickupRecord>>? pickupsResult,
      Result<List<GuardShiftHandover>>? handoversResult,
    }) {
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getDashboard(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardDashboardSummary(dateKey: '2026-12-03', visitorsInsideCount: 1, openIncidentsCount: 2),
        ),
      );
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getIncidents(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          GuardIncident(
            id: 'inc-ver',
            incidentDate: '2026-12-03',
            category: 'invalid_picker',
            severity: 'serious',
            location: 'Cổng chính',
            description: 'Người đón không có trong danh sách',
            status: 'open',
          ),
          GuardIncident(
            id: 'inc-closed',
            incidentDate: '2026-12-03',
            category: 'unauthorized_person',
            severity: 'emergency',
            location: 'Cổng sau',
            description: 'Đã xử lý xong',
            status: 'closed',
          ),
        ]),
      );
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getLiveScanEvents(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            pickupsResult ??
            const Result.success([
              GuardPickupRecord(
                id: 'p-otp',
                studentId: 's1',
                studentName: 'Bé An',
                className: 'Mầm 1',
                pickupDate: '2026-12-03',
                authorizationMethod: 'otp',
                status: 'scheduled',
                picker: GuardPickupPicker(fullName: 'Cô Lan', photoUrl: 'https://cdn.hoanang.edu.vn/lan.jpg'),
              ),
              GuardPickupRecord(
                id: 'p-norm',
                studentId: 's2',
                studentName: 'Bé Bình',
                className: 'Mầm 2',
                pickupDate: '2026-12-03',
                status: 'scheduled',
                picker: GuardPickupPicker(fullName: 'Mẹ Hoa'),
              ),
              GuardPickupRecord(
                id: 'p-done',
                studentId: 's3',
                studentName: 'Bé Chi',
                className: 'Mầm 1',
                pickupDate: '2026-12-03',
                status: 'confirmed',
                picker: GuardPickupPicker(fullName: 'Bố Hùng', vehiclePlate: '51G-11111'),
              ),
            ]),
      );
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            handoversResult ??
            const Result.success([
              GuardShiftHandover(
                id: 'ho1',
                handoverDate: '2026-12-03',
                shiftName: GuardShiftName.afternoon,
                receiverId: 'u-sec',
                receiverName: 'Trần Văn Hùng',
                status: 'pending',
              ),
            ]),
      );
    }

    blocTest<GuardDashboardBloc, GuardDashboardState>(
      'tải song song lịch đón, sự cố và bàn giao ca; tính đúng chờ đón & hàng đợi xác minh G11',
      setUp: stubFullDashboard,
      build: () => GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
      act: (bloc) => bloc.add(const GuardDashboardLoaded(dateKey: '2026-12-03')),
      wait: const Duration(milliseconds: 30),
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.waitingPickupsCount, 2);
        expect(bloc.state.verificationPickups.length, 1);
        expect(bloc.state.verificationIncidents.length, 1);
        expect(bloc.state.verificationQueueCount, 2);
        expect(bloc.state.latestHandover?.shiftName, GuardShiftName.afternoon);
        expect(bloc.state.pendingHandoversCount, 1);
      },
    );

    blocTest<GuardDashboardBloc, GuardDashboardState>(
      'vẫn hiển thị thành công khi getScheduledPickups hoặc getHandovers lỗi cục bộ',
      setUp: () => stubFullDashboard(
        pickupsResult: const Result.failure(NetworkFailure()),
        handoversResult: const Result.failure(ServerFailure(message: 'Tạm gián đoạn')),
      ),
      build: () => GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
      act: (bloc) => bloc.add(const GuardDashboardLoaded(dateKey: '2026-12-03')),
      wait: const Duration(milliseconds: 30),
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.waitingPickupsCount, 0);
        expect(bloc.state.verificationIncidents.length, 1);
      },
    );

    blocTest<GuardDashboardBloc, GuardDashboardState>(
      'tạo sự cố G09 từ G01 gọi createIncident và tải lại dashboard',
      setUp: () {
        stubFullDashboard();
        when(() => repo.createIncident(any())).thenAnswer(
          (_) async => const Result.success(
            GuardIncident(
              id: 'inc-new',
              incidentDate: '2026-12-03',
              category: 'invalid_picker',
              severity: 'serious',
              location: 'Cổng chính',
              description: 'Người lạ tự nhận đón bé',
              status: 'open',
            ),
          ),
        );
      },
      seed: () => const GuardDashboardState(status: LoadStatus.success, dateKey: '2026-12-03'),
      build: () => GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
      act: (bloc) => bloc.add(
        const GuardDashboardIncidentCreated(
          CreateGuardIncidentParams(
            category: 'invalid_picker',
            severity: 'serious',
            location: 'Cổng chính',
            description: 'Người lạ tự nhận đón bé',
          ),
        ),
      ),
      wait: const Duration(milliseconds: 30),
      verify: (_) {
        verify(() => repo.createIncident(any())).called(1);
        verify(
          () => repo.getDashboard(
            dateKey: '2026-12-03',
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );

    blocTest<GuardDashboardBloc, GuardDashboardState>(
      'chặn cập nhật sự cố đã handed_over ngay từ G01/G08 (không gọi API)',
      build: () => GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0)),
      act: (bloc) => bloc.add(
        const GuardDashboardIncidentStatusUpdated(
          incidentId: 'inc1',
          currentStatus: 'handed_over',
          nextStatus: GuardIncidentUpdateStatus.inProgress,
        ),
      ),
      expect: () => [
        isA<GuardDashboardState>()
            .having((s) => s.submitStatus, 'submitStatus', SubmitStatus.failure)
            .having((s) => s.submitFailure, 'submitFailure', isA<ConflictFailure>()),
        isA<GuardDashboardState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
      ],
      verify: (_) => verifyNever(
        () => repo.updateIncidentStatus(
          incidentId: any(named: 'incidentId'),
          status: any(named: 'status'),
          resolutionNote: any(named: 'resolutionNote'),
        ),
      ),
    );
  });

  group('GuardGateLogBloc (G12 Chỉ đọc)', () {
    blocTest<GuardGateLogBloc, GuardGateLogState>(
      'tải toàn bộ >20 lượt qua cổng không cắt giới hạn và lọc đến cổng / ra cổng',
      setUp: () {
        final events = List<GuardGateEvent>.generate(
          25,
          (i) => GuardGateEvent(
            id: 'ev$i',
            studentId: 's$i',
            studentName: 'Bé $i',
            studentCode: 'HS$i',
            className: 'Mầm 1',
            gateDate: '2026-12-02',
            direction: i.isEven ? 'arrival' : 'departure',
            method: i.isEven ? 'manual' : 'qr',
            recordedByName: 'Bảo vệ Hùng',
          ),
        );
        when(
          () => repo.getGateEvents(
            dateKey: '2026-12-02',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(events));
      },
      build: () => GuardGateLogBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 2, 0)),
      act: (bloc) async {
        bloc.add(const GuardGateLogLoaded(dateKey: '2026-12-02'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        bloc.add(const GuardGateLogFilterChanged(GuardGateLogFilter.departure));
      },
      wait: const Duration(milliseconds: 30),
      verify: (bloc) {
        expect(bloc.state.events.length, 25);
        expect(bloc.state.arrivalCount, 13);
        expect(bloc.state.departureCount, 12);
        expect(bloc.state.filteredEvents.length, 12);
        expect(bloc.state.filteredEvents.every((e) => e.isDeparture), isTrue);
      },
    );
  });

  group('GuardQuickSearchBloc (G10 Tra cứu nhanh toàn trường)', () {
    blocTest<GuardQuickSearchBloc, GuardQuickSearchState>(
      'tải trang 1 (10 bé -> hasMore=true), tải thêm trang 2 và ghi nhận đến cổng arrival-only',
      setUp: () {
        final p1 = List<GuardStudentSummary>.generate(
          10,
          (i) => GuardStudentSummary(id: 's$i', fullName: 'Bé $i', studentCode: 'HS$i', className: 'Lá 1'),
        );
        const p2 = [GuardStudentSummary(id: 's10', fullName: 'Bé 10', studentCode: 'HS10', className: 'Lá 2')];
        when(
          () => repo.searchGuardStudents(
            search: '',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(p1));
        when(
          () => repo.searchGuardStudents(
            search: '',
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(p2));
        when(() => repo.recordStudentArrival(studentId: 's10')).thenAnswer(
          (_) async => const Result.success(
            GuardGateEvent(
              id: 'ge10',
              studentId: 's10',
              studentName: 'Bé 10',
              gateDate: '2026-12-03',
              direction: 'arrival',
            ),
          ),
        );
      },
      build: () => GuardQuickSearchBloc(repo),
      act: (bloc) async {
        bloc.add(const GuardQuickSearchStarted());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(bloc.state.hasMore, isTrue);
        bloc.add(const GuardQuickSearchNextPageRequested());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        bloc.add(const GuardQuickSearchArrivalRecorded(studentId: 's10', studentName: 'Bé 10'));
      },
      wait: const Duration(milliseconds: 40),
      verify: (bloc) {
        expect(bloc.state.students.length, 11);
        expect(bloc.state.hasMore, isFalse);
        verify(() => repo.recordStudentArrival(studentId: 's10')).called(1);
      },
    );

    test('F-27 P1-9: debounce 280ms khi gõ liên tiếp chỉ gọi repo 1 lần với từ khóa cuối', () async {
      when(
        () => repo.searchGuardStudents(
          search: any(named: 'search'),
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final bloc = GuardQuickSearchBloc(repo);
      bloc.add(const GuardQuickSearchQueryChanged('b'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const GuardQuickSearchQueryChanged('bé'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const GuardQuickSearchQueryChanged('bé an'));
      await Future<void>.delayed(const Duration(milliseconds: 350));

      verify(
        () => repo.searchGuardStudents(
          search: 'bé an',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
      verifyNever(
        () => repo.searchGuardStudents(
          search: 'b',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(
        () => repo.searchGuardStudents(
          search: 'bé',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      );
      await bloc.close();
    });
  });

  group('F-27 P0-2 & P1-5: Emergency retention & GuardLogsBloc stale date clear', () {
    test('GuardDashboardBloc giữ nguyên activeEmergency khi getEmergencyMode lỗi tạm thời', () async {
      const liveEm = GuardEmergencyMode(
        id: 'em-1',
        level: GuardEmergencyLevel.fire,
        title: 'Cháy khu bếp',
        instructions: 'Sơ tán',
        status: 'active',
      );
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(
        () => repo.getDashboard(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(GuardDashboardSummary(dateKey: '2026-12-03')));
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getIncidents(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getLiveScanEvents(
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final bloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0));
      bloc.emit(const GuardDashboardState(status: LoadStatus.success, dateKey: '2026-12-03', activeEmergency: liveEm));
      bloc.add(const GuardDashboardRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.activeEmergency?.id, 'em-1');
      expect(bloc.state.emergencyFailure, isA<NetworkFailure>());
      await bloc.close();

      final supportBloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0));
      supportBloc.emit(
        const GuardDashboardState(
          status: LoadStatus.success,
          dateKey: '2026-12-03',
          supportStaffOnly: true,
          activeEmergency: liveEm,
        ),
      );
      supportBloc.add(const GuardDashboardRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(supportBloc.state.activeEmergency?.id, 'em-1');
      expect(supportBloc.state.emergencyFailure, isA<NetworkFailure>());
      await supportBloc.close();
    });

    test('F-27 P1-1: supportStaffOnly với guardModuleEnabled=false bỏ qua gọi getEmergencyMode (tránh 403)', () async {
      final supportBloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 9, 0));
      supportBloc.add(const GuardDashboardLoaded(supportStaffOnly: true, guardModuleEnabled: false));
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(supportBloc.state.status, LoadStatus.success);
      expect(supportBloc.state.guardModuleEnabled, isFalse);
      verifyNever(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation')));
      await supportBloc.close();
    });

    test('GuardLogsBloc xóa visitors cũ khi đổi sang ngày mới mà getVisitors lỗi cục bộ', () async {
      when(
        () => repo.getVisitors(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng')));
      when(
        () => repo.getExpectedOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDeliveries(
          dateKey: '2026-12-04',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final bloc = GuardLogsBloc(repo, clock: () => DateTime.utc(2026, 12, 4, 2, 0));
      bloc.emit(
        const GuardLogsState(
          status: LoadStatus.success,
          dateKey: '2026-12-03',
          visitors: [
            GuardVisitor(
              id: 'v-old',
              fullName: 'Khách hôm qua',
              purpose: 'Họp',
              hostName: 'BGH',
              visitDate: '2026-12-03',
              status: 'inside',
            ),
          ],
        ),
      );
      bloc.add(const GuardLogsLoaded(dateKey: '2026-12-04'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.dateKey, '2026-12-04');
      expect(bloc.state.visitors, isEmpty);
      await bloc.close();
    });
  });
}
