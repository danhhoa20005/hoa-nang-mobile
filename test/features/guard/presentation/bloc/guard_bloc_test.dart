import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/guard/domain/entities/guard_dashboard.dart';
import 'package:hoa_nang_mobile/features/guard/domain/entities/guard_visitor.dart';
import 'package:hoa_nang_mobile/features/guard/domain/entities/security_incident.dart';
import 'package:hoa_nang_mobile/features/guard/domain/repositories/guard_repository.dart';
import 'package:hoa_nang_mobile/features/guard/domain/usecases/checkout_guard_visitor_usecase.dart';
import 'package:hoa_nang_mobile/features/guard/domain/usecases/create_guard_visitor_usecase.dart';
import 'package:hoa_nang_mobile/features/guard/domain/usecases/create_security_incident_usecase.dart';
import 'package:hoa_nang_mobile/features/guard/domain/usecases/get_guard_dashboard_usecase.dart';
import 'package:hoa_nang_mobile/features/guard/presentation/bloc/guard_bloc.dart';
import 'package:hoa_nang_mobile/features/guard/presentation/bloc/guard_event.dart';
import 'package:hoa_nang_mobile/features/guard/presentation/bloc/guard_state.dart';

class _FakeGuardRepository implements GuardRepository {
  @override
  Future<GuardDashboardData> getDashboard({String? date}) async {
    return const GuardDashboardData(
      date: '2026-10-30',
      visitorsInsideCount: 1,
      openIncidentsCount: 1,
      visitorsInside: [
        GuardVisitor(
          id: 'v-1',
          fullName: 'Trần Văn Khách',
          purpose: 'Giao thực phẩm bếp ăn',
          hostName: 'Cô Bếp trưởng',
          status: 'inside',
          visitDate: '2026-10-30',
        ),
      ],
      incidents: [
        SecurityIncidentItem(
          id: 'inc-1',
          category: 'gate_access',
          severity: 'medium',
          location: 'Cổng chính',
          description: 'Xe tải đỗ chắn lối vào cổng trường.',
          status: 'open',
          incidentDate: '2026-10-30',
        ),
      ],
    );
  }

  @override
  Future<List<GuardVisitor>> getVisitors({String? date}) async => const [];

  @override
  Future<GuardVisitor> createVisitor({
    required String fullName,
    required String purpose,
    required String hostName,
    String phone = '',
    String organization = '',
    String vehiclePlate = '',
    String note = '',
  }) async {
    return GuardVisitor(
      id: 'v-2',
      fullName: fullName,
      purpose: purpose,
      hostName: hostName,
      phone: phone,
      organization: organization,
      vehiclePlate: vehiclePlate,
      status: 'inside',
      visitDate: '2026-10-30',
    );
  }

  @override
  Future<GuardVisitor> checkoutVisitor(String visitorId) async {
    return GuardVisitor(
      id: visitorId,
      fullName: 'Trần Văn Khách',
      purpose: 'Giao thực phẩm bếp ăn',
      hostName: 'Cô Bếp trưởng',
      status: 'checked_out',
      visitDate: '2026-10-30',
    );
  }

  @override
  Future<List<SecurityIncidentItem>> getIncidents({String? status}) async =>
      const [];

  @override
  Future<SecurityIncidentItem> createIncident({
    required String category,
    required String severity,
    required String location,
    required String description,
    String actionTaken = '',
  }) async {
    return SecurityIncidentItem(
      id: 'inc-2',
      category: category,
      severity: severity,
      location: location,
      description: description,
      actionTaken: actionTaken,
      status: 'open',
      incidentDate: '2026-10-30',
    );
  }
}

void main() {
  late _FakeGuardRepository repository;

  setUp(() {
    repository = _FakeGuardRepository();
  });

  GuardBloc buildBloc() => GuardBloc(
    getDashboardUseCase: GetGuardDashboardUseCase(repository),
    createVisitorUseCase: CreateGuardVisitorUseCase(repository),
    checkoutVisitorUseCase: CheckoutGuardVisitorUseCase(repository),
    createIncidentUseCase: CreateSecurityIncidentUseCase(repository),
  );

  group('GuardBloc', () {
    blocTest<GuardBloc, GuardState>(
      'tải tổng quan trực cổng Bảo vệ thành công khi phát GuardDashboardRequested',
      build: buildBloc,
      act: (bloc) => bloc.add(const GuardDashboardRequested()),
      expect: () => [
        isA<GuardState>()
            .having((s) => s.status, 'status', GuardStatus.loading)
            .having((s) => s.requestGeneration, 'requestGeneration', 1),
        isA<GuardState>()
            .having((s) => s.status, 'status', GuardStatus.success)
            .having((s) => s.visitorsInsideCount, 'visitorsInsideCount', 1)
            .having((s) => s.openIncidentsCount, 'openIncidentsCount', 1)
            .having((s) => s.visitors.length, 'visitors.length', 1)
            .having((s) => s.incidents.length, 'incidents.length', 1),
      ],
    );

    blocTest<GuardBloc, GuardState>(
      'ghi nhận khách mới vào cổng và tăng số khách đang ở trong trường',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const GuardVisitorCreated(
          fullName: 'Nguyễn Minh Quân',
          purpose: 'Liên hệ tuyển sinh',
          hostName: 'Văn phòng nhà trường',
          phone: '0901234567',
        ),
      ),
      expect: () => [
        isA<GuardState>().having((s) => s.isSubmitting, 'isSubmitting', isTrue),
        isA<GuardState>()
            .having((s) => s.isSubmitting, 'isSubmitting', isFalse)
            .having((s) => s.visitorsInsideCount, 'visitorsInsideCount', 1)
            .having(
              (s) => s.actionMessage,
              'actionMessage',
              contains('ghi nhận khách vào trường'),
            ),
      ],
    );

    blocTest<GuardBloc, GuardState>(
      'ghi nhận sự cố an ninh mới và tăng bộ đếm sự cố đang mở',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const GuardIncidentCreated(
          category: 'unauthorized_person',
          severity: 'high',
          location: 'Cổng phụ khu B',
          description: 'Người lạ không xuất trình giấy tờ yêu cầu vào trường.',
          actionTaken: 'Đã từ chối cho vào và báo Ban giám hiệu.',
        ),
      ),
      expect: () => [
        isA<GuardState>().having((s) => s.isSubmitting, 'isSubmitting', isTrue),
        isA<GuardState>()
            .having((s) => s.isSubmitting, 'isSubmitting', isFalse)
            .having((s) => s.openIncidentsCount, 'openIncidentsCount', 1)
            .having(
              (s) => s.actionMessage,
              'actionMessage',
              contains('ghi nhận sự cố an ninh'),
            ),
      ],
    );
  });
}
