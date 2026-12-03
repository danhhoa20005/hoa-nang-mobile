import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_module_drilldown_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_drilldown_repository.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_decision_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_directives_history_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_incident_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_menu_detail_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_module_drilldown_bloc.dart';

class _MockOpsRepo extends Mock implements PrincipalOpsRepository {}

class _MockDrilldownRepo extends Mock implements PrincipalDrilldownRepository {}

const _sampleIncident = SecurityIncidentItem(
  id: 'inc-1',
  incidentDate: '2026-12-03',
  category: 'unauthorized_person',
  severity: 'serious',
  location: 'Cổng chính',
  description: 'Người lạ hỏi đón trẻ',
  status: 'open',
  reportedByName: 'Bảo vệ Sơn',
);

void main() {
  late _MockOpsRepo opsRepo;
  late _MockDrilldownRepo drilldownRepo;

  setUp(() {
    opsRepo = _MockOpsRepo();
    drilldownRepo = _MockDrilldownRepo();
  });

  group('PrincipalDecisionHistoryBloc (PR12)', () {
    blocTest<PrincipalDecisionHistoryBloc, PrincipalDecisionHistoryState>(
      'loads read-only decision records and handles empty state',
      build: () {
        when(() => drilldownRepo.getPrincipalDecisions(limit: 50)).thenAnswer(
          (_) async => const Result.success([
            PrincipalDecisionRecord(
              id: 'd1',
              type: 'leave',
              title: 'Duyệt nghỉ phép',
              subject: 'Cô Mai',
              actor: 'Cô Thảo',
              status: 'approved',
            ),
          ]),
        );
        return PrincipalDecisionHistoryBloc(drilldownRepo);
      },
      act: (bloc) => bloc.add(const DecisionHistoryLoaded()),
      expect: () => [
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalDecisionHistoryState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.records.single.subject, 'subject', 'Cô Mai'),
      ],
    );

    blocTest<PrincipalDecisionHistoryBloc, PrincipalDecisionHistoryState>(
      'emits LoadStatus.empty when no history records exist',
      build: () {
        when(() => drilldownRepo.getPrincipalDecisions(limit: 50)).thenAnswer((_) async => const Result.success([]));
        return PrincipalDecisionHistoryBloc(drilldownRepo);
      },
      act: (bloc) => bloc.add(const DecisionHistoryLoaded()),
      expect: () => [
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalDecisionHistoryState>().having((s) => s.status, 'empty', LoadStatus.empty),
      ],
    );
  });

  group('PrincipalMenuDetailBloc (PR03)', () {
    blocTest<PrincipalMenuDetailBloc, PrincipalMenuDetailState>(
      'loads full menu detail on demand',
      build: () {
        when(() => drilldownRepo.getMenuDetail('m-1')).thenAnswer(
          (_) async => const Result.success(
            WeeklyMenuDetail(
              id: 'm-1',
              className: 'Khối Mầm',
              schoolYear: '2026-2027',
              weekNumber: 49,
              status: 'pending_approval',
              dietaryType: 'standard',
              createdByName: 'Bếp trưởng Hùng',
              medicalNotes: 'Giảm muối',
            ),
          ),
        );
        return PrincipalMenuDetailBloc(drilldownRepo);
      },
      act: (bloc) => bloc.add(const MenuDetailLoaded('m-1')),
      expect: () => [
        isA<PrincipalMenuDetailState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalMenuDetailState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.detail?.medicalNotes, 'notes', 'Giảm muối'),
      ],
    );
  });

  group('PrincipalIncidentDetailBloc (PR07)', () {
    blocTest<PrincipalIncidentDetailBloc, PrincipalIncidentDetailState>(
      'adds management instruction and updates incident from server response without optimistic mutation',
      build: () {
        const updated = SecurityIncidentItem(
          id: 'inc-1',
          incidentDate: '2026-12-03',
          category: 'unauthorized_person',
          severity: 'serious',
          location: 'Cổng chính',
          description: 'Người lạ hỏi đón trẻ',
          status: 'open',
          reportedByName: 'Bảo vệ Sơn',
          managementNotes: [
            IncidentManagementNote(authorName: 'Cô Thảo', authorRole: 'principal', note: 'Tăng cường trực cổng'),
          ],
        );
        when(
          () => drilldownRepo.addIncidentInstruction(id: 'inc-1', note: 'Tăng cường trực cổng'),
        ).thenAnswer((_) async => const Result.success(updated));
        return PrincipalIncidentDetailBloc(
          initialIncident: _sampleIncident,
          opsRepository: opsRepo,
          drilldownRepository: drilldownRepo,
        );
      },
      act: (bloc) => bloc.add(const IncidentInstructionAdded('Tăng cường trực cổng')),
      expect: () => [
        isA<PrincipalIncidentDetailState>()
            .having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting)
            .having((s) => s.incident.managementNotes, 'not mutated optimistically', isEmpty),
        isA<PrincipalIncidentDetailState>()
            .having((s) => s.submitStatus, 'success', SubmitStatus.success)
            .having((s) => s.didMutate, 'didMutate', isTrue)
            .having((s) => s.incident.managementNotes.single.note, 'note', 'Tăng cường trực cổng'),
      ],
    );

    blocTest<PrincipalIncidentDetailBloc, PrincipalIncidentDetailState>(
      'acknowledges incident and reloads refreshed item from security incidents list',
      build: () {
        when(
          () => opsRepo.acknowledgeIncident('inc-1'),
        ).thenAnswer((_) async => const Result.success('Đã tiếp nhận sự cố'));
        when(() => opsRepo.getSecurityIncidents()).thenAnswer(
          (_) async => Result.success([
            SecurityIncidentItem(
              id: 'inc-1',
              incidentDate: '2026-12-03',
              category: 'unauthorized_person',
              severity: 'serious',
              location: 'Cổng chính',
              description: 'Người lạ hỏi đón trẻ',
              status: 'in_progress',
              reportedByName: 'Bảo vệ Sơn',
              acknowledgedAt: DateTime.utc(2026, 12, 3, 8),
              acknowledgedByName: 'Cô Thảo',
            ),
          ]),
        );
        return PrincipalIncidentDetailBloc(
          initialIncident: _sampleIncident,
          opsRepository: opsRepo,
          drilldownRepository: drilldownRepo,
        );
      },
      act: (bloc) => bloc.add(const IncidentDetailAcknowledged()),
      expect: () => [
        isA<PrincipalIncidentDetailState>().having((s) => s.submitStatus, 'submitting', SubmitStatus.submitting),
        isA<PrincipalIncidentDetailState>()
            .having((s) => s.submitStatus, 'success', SubmitStatus.success)
            .having((s) => s.didMutate, 'didMutate', isTrue)
            .having((s) => s.incident.acknowledgedByName, 'ack', 'Cô Thảo'),
      ],
    );
  });

  group('PrincipalModuleDrilldownBloc (PR08–PR11, PR13)', () {
    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR10 blocks Vice Principal from finance drill-down and never calls accounting/debts APIs',
      build: () => PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo),
      act: (bloc) => bloc.add(const FinanceDrilldownLoaded(month: '2026-12', isVicePrincipal: true)),
      expect: () => [
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'failure', LoadStatus.failure)
            .having((s) => s.failure, 'forbidden', isA<ForbiddenFailure>()),
      ],
      verify: (_) {
        verifyNever(() => opsRepo.getAccountingSummary(any()));
        verifyNever(() => drilldownRepo.getFinanceDebts(period: any(named: 'period')));
      },
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR10 loads accounting summary + finance debts for Principal and surfaces partial failure honestly',
      build: () {
        when(() => opsRepo.getAccountingSummary('2026-12')).thenAnswer(
          (_) async => const Result.success(
            AccountingSummaryReport(
              month: '2026-12',
              period: '12-2026',
              invoiceCount: 40,
              billed: 200000000,
              paidToDate: 180000000,
              remaining: 20000000,
              overdue: 5000000,
              payrollCount: 0,
              payrollTotalNet: 0,
              tuitionIncome: 180000000,
              payrollOutflow: 0,
              operatingOutflow: 0,
              purchaseOutflow: 0,
              refundOutflow: 0,
              recordedNet: 180000000,
            ),
          ),
        );
        when(
          () => drilldownRepo.getFinanceDebts(period: '12-2026'),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi công nợ')));
        return PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
      },
      act: (bloc) => bloc.add(const FinanceDrilldownLoaded(month: '2026-12', isVicePrincipal: false)),
      expect: () => [
        isA<PrincipalModuleDrilldownState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.accountingSummary?.paidToDate, 'paid', 180000000)
            .having((s) => s.financeDebts, 'debts null', isNull)
            .having((s) => s.partialFailure, 'partial failure', isA<ServerFailure>()),
      ],
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR08 loads class attendance exceptions on tap',
      build: () {
        when(() => drilldownRepo.getClassAttendanceReport(classroomId: 'c1', date: '2026-12-03')).thenAnswer(
          (_) async => const Result.success(
            ClassAttendanceReport(
              classroomId: 'c1',
              className: 'Mầm 1',
              totalStudents: 20,
              present: 18,
              absent: 1,
              late: 1,
              absentPermission: 0,
              details: [ClassAttendanceStudentRow(studentId: 's1', studentName: 'Bé An', status: 'late')],
            ),
          ),
        );
        return PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
      },
      act: (bloc) => bloc.add(const ClassAttendanceDetailLoaded(classroomId: 'c1', date: '2026-12-03')),
      expect: () => [
        isA<PrincipalModuleDrilldownState>().having((s) => s.detailStatus, 'loading', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.detailStatus, 'success', LoadStatus.success)
            .having((s) => s.classAttendance?.details.single.studentName, 'student', 'Bé An'),
      ],
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR09 loads HR staffing + daily timekeeping with partial failure tolerance',
      build: () {
        when(() => drilldownRepo.getHrStaffingSnapshot(date: '2026-12-03')).thenAnswer(
          (_) async => const Result.success(
            HrStaffingSnapshot(
              date: '2026-12-03',
              totalClassrooms: 6,
              missingTeacherTotal: 1,
              uncoveredShiftsCount: 0,
              activeReplacementsCount: 1,
            ),
          ),
        );
        when(
          () => drilldownRepo.getDailyTimekeeping(date: '2026-12-03'),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure(message: 'Mất mạng chấm công')));
        return PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
      },
      act: (bloc) => bloc.add(const HrDrilldownLoaded(date: '2026-12-03')),
      expect: () => [
        isA<PrincipalModuleDrilldownState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.hrStaffing?.missingTeacherTotal, 'missing', 1)
            .having((s) => s.partialFailure, 'partial', isA<NetworkFailure>()),
      ],
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR11 loads kitchen servings, operations, reconciliation, and inventory alerts read-only',
      build: () {
        when(() => opsRepo.getDailyServings('2026-12-03')).thenAnswer(
          (_) async => const Result.success(
            DailyServingsReport(
              dateKey: '2026-12-03',
              totalEnrolled: 100,
              totalPresent: 92,
              totalAbsent: 8,
              totalUnmarked: 0,
              totalRecommendedServings: 92,
            ),
          ),
        );
        when(
          () => drilldownRepo.getMealServingOperations(date: '2026-12-03'),
        ).thenAnswer((_) async => const Result.success([]));
        when(() => drilldownRepo.getKitchenReconciliation(date: '2026-12-03')).thenAnswer(
          (_) async => const Result.success(
            KitchenReconciliationReport(
              dateKey: '2026-12-03',
              plannedTotal: 92,
              cookedTotal: 92,
              deliveredTotal: 92,
              receivedTotal: 92,
              hasVariance: false,
              isClosed: false,
            ),
          ),
        );
        when(
          () => drilldownRepo.getInventoryAlerts(),
        ).thenAnswer((_) async => const Result.success(InventoryAlertsReport()));
        return PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
      },
      act: (bloc) => bloc.add(const KitchenDrilldownLoaded(date: '2026-12-03')),
      expect: () => [
        isA<PrincipalModuleDrilldownState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.kitchenReconciliation?.cookedTotal, 'cooked', 92)
            .having((s) => s.partialFailure, 'no partial error', isNull),
      ],
    );

    blocTest<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      'PR13 loads saved reports and saved report detail',
      build: () {
        when(() => drilldownRepo.getSavedReports()).thenAnswer(
          (_) async => const Result.success([
            SavedReportSummary(
              id: 'rep-1',
              reportType: 'academic',
              period: 'monthly',
              periodValue: '2026-11',
              generatedByName: 'Cô Thảo',
              status: 'published',
            ),
          ]),
        );
        when(() => drilldownRepo.getSavedReportDetail('rep-1')).thenAnswer(
          (_) async => const Result.success(
            SavedReportDetail(
              summary: SavedReportSummary(
                id: 'rep-1',
                reportType: 'academic',
                period: 'monthly',
                periodValue: '2026-11',
                generatedByName: 'Cô Thảo',
                status: 'published',
              ),
              metrics: {'attendanceRate': '94%'},
            ),
          ),
        );
        return PrincipalModuleDrilldownBloc(opsRepository: opsRepo, drilldownRepository: drilldownRepo);
      },
      act: (bloc) async {
        bloc.add(const SavedReportsLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SavedReportDetailLoaded('rep-1'));
      },
      expect: () => [
        isA<PrincipalModuleDrilldownState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.savedReports.single.id, 'id', 'rep-1'),
        isA<PrincipalModuleDrilldownState>().having((s) => s.detailStatus, 'loading detail', LoadStatus.loading),
        isA<PrincipalModuleDrilldownState>()
            .having((s) => s.detailStatus, 'detail success', LoadStatus.success)
            .having((s) => s.savedReportDetail?.metrics['attendanceRate'], 'metric', '94%'),
      ],
    );
  });

  group('PrincipalDirectivesHistoryBloc (PR15)', () {
    blocTest<PrincipalDirectivesHistoryBloc, PrincipalDirectivesHistoryState>(
      'loads sent internal directives and recipient read receipts',
      build: () {
        when(() => drilldownRepo.getInternalAnnouncements()).thenAnswer(
          (_) async => const Result.success([
            SentInternalDirective(
              id: 'ann-1',
              category: 'directive',
              priority: 'urgent',
              title: 'Kiểm tra an toàn cổng',
              message: 'Rà soát ngay sáng nay',
              targetRoles: ['guard'],
              recipientCount: 4,
            ),
          ]),
        );
        when(() => drilldownRepo.getAnnouncementReceipts('ann-1')).thenAnswer(
          (_) async => const Result.success(
            DirectiveReceiptsReport(
              announcementId: 'ann-1',
              title: 'Kiểm tra an toàn cổng',
              total: 4,
              readCount: 3,
              unreadCount: 1,
              readPercent: 75,
              recipients: [
                DirectiveRecipientReceipt(userId: 'u1', fullName: 'Bảo vệ Sơn', role: 'guard', isRead: true),
              ],
            ),
          ),
        );
        return PrincipalDirectivesHistoryBloc(drilldownRepo);
      },
      act: (bloc) async {
        bloc.add(const SentDirectivesLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const DirectiveReceiptsLoaded('ann-1'));
      },
      expect: () => [
        isA<PrincipalDirectivesHistoryState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalDirectivesHistoryState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.directives.single.title, 'title', 'Kiểm tra an toàn cổng'),
        isA<PrincipalDirectivesHistoryState>().having((s) => s.receiptsStatus, 'loading receipts', LoadStatus.loading),
        isA<PrincipalDirectivesHistoryState>()
            .having((s) => s.receiptsStatus, 'receipts success', LoadStatus.success)
            .having((s) => s.receipts?.readPercent, 'readPercent', 75),
      ],
    );
  });
}
