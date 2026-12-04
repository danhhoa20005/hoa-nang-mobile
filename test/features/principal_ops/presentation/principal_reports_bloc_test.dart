import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/repositories/principal_ops_repository.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';

class _MockPrincipalOpsRepo extends Mock implements PrincipalOpsRepository {}

void main() {
  late _MockPrincipalOpsRepo repo;

  setUp(() {
    repo = _MockPrincipalOpsRepo();
  });

  group('PrincipalReportsBloc', () {
    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'loads accounting summary (YYYY-MM) and finance report (MM-YYYY) for Principal',
      build: () {
        when(() => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            AccountingSummaryReport(
              month: '2026-11',
              period: '11-2026',
              invoiceCount: 50,
              billed: 200000000,
              paidToDate: 190000000,
              remaining: 10000000,
              overdue: 0,
              payrollCount: 15,
              payrollTotalNet: 120000000,
              tuitionIncome: 190000000,
              payrollOutflow: 120000000,
              operatingOutflow: 15000000,
              purchaseOutflow: 10000000,
              refundOutflow: 0,
              recordedNet: 45000000,
            ),
          ),
        );
        when(() => repo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            FinancePeriodReport(
              period: '11-2026',
              totalInvoices: 50,
              totalAmount: 200000000,
              totalPaid: 190000000,
              totalRemaining: 10000000,
              paidCount: 45,
              partialCount: 3,
              unpaidCount: 2,
            ),
          ),
        );
        return PrincipalReportsBloc(repo);
      },
      act: (bloc) => bloc.add(const ReportsStarted(isVicePrincipal: false, month: '2026-11')),
      expect: () => [
        isA<PrincipalReportsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.accountingSummary?.recordedNet, 'net', 45000000)
            .having((s) => s.financeReport?.paidCount, 'paidCount', 45),
      ],
    );

    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'Vice Principal only loads class quality, absence, and daily servings — never accounting/finance/audit',
      build: () {
        when(
          () => repo.getClassQualityReport(
            startDate: '2026-11-01',
            endDate: '2026-11-30',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.success(ClassQualityReport(startDate: '2026-11-01', endDate: '2026-11-30', classes: [])),
        );
        when(() => repo.getDailyServings(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            DailyServingsReport(
              dateKey: '2026-12-03',
              totalEnrolled: 100,
              totalPresent: 90,
              totalAbsent: 8,
              totalUnmarked: 2,
              totalRecommendedServings: 90,
            ),
          ),
        );
        return PrincipalReportsBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const ReportsStarted(isVicePrincipal: true, month: '2026-11'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const VpReportSegmentChanged(VicePrincipalReportSegment.servings));
      },
      expect: () => [
        isA<PrincipalReportsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalReportsState>().having((s) => s.status, 'quality loaded', LoadStatus.success),
        isA<PrincipalReportsState>().having((s) => s.vpSegment, 'servings seg', VicePrincipalReportSegment.servings),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'servings loaded', LoadStatus.success)
            .having((s) => s.dailyServings?.totalRecommendedServings, 'servings', 90),
      ],
      verify: (_) {
        verifyNever(() => repo.getAccountingSummary(any(), cancellation: any(named: 'cancellation')));
        verifyNever(() => repo.getFinanceReport(any(), cancellation: any(named: 'cancellation')));
        verifyNever(
          () => repo.getHrAudit(
            fromDate: any(named: 'fromDate'),
            toDate: any(named: 'toDate'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'Principal can view Absence and Daily Servings segments with explicit isDailyServingsActive flag',
      build: () {
        when(() => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            AccountingSummaryReport(
              month: '2026-11',
              period: '11-2026',
              invoiceCount: 10,
              billed: 10000000,
              paidToDate: 9000000,
              remaining: 1000000,
              overdue: 0,
              payrollCount: 5,
              payrollTotalNet: 5000000,
              tuitionIncome: 9000000,
              payrollOutflow: 5000000,
              operatingOutflow: 0,
              purchaseOutflow: 0,
              refundOutflow: 0,
              recordedNet: 4000000,
            ),
          ),
        );
        when(() => repo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            FinancePeriodReport(
              period: '11-2026',
              totalInvoices: 10,
              totalAmount: 10000000,
              totalPaid: 9000000,
              totalRemaining: 1000000,
              paidCount: 9,
              partialCount: 1,
              unpaidCount: 0,
            ),
          ),
        );
        when(
          () => repo.getAbsenceReport(
            startDate: '2026-11-01',
            endDate: '2026-11-30',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            AbsenceReport(
              startDate: '2026-11-01',
              endDate: '2026-11-30',
              totalAbsent: 4,
              totalPermitted: 2,
              totalLate: 3,
            ),
          ),
        );
        when(() => repo.getDailyServings(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            DailyServingsReport(
              dateKey: '2026-12-03',
              totalEnrolled: 120,
              totalPresent: 112,
              totalAbsent: 8,
              totalUnmarked: 0,
              totalRecommendedServings: 112,
            ),
          ),
        );
        return PrincipalReportsBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const ReportsStarted(isVicePrincipal: false, month: '2026-11'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExecutiveReportSegmentChanged(ExecutiveReportSegment.absence));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExecutiveReportSegmentChanged(ExecutiveReportSegment.servings));
      },
      expect: () => [
        isA<PrincipalReportsState>().having((s) => s.status, 'loading fin', LoadStatus.loading),
        isA<PrincipalReportsState>().having((s) => s.status, 'fin ok', LoadStatus.success),
        isA<PrincipalReportsState>().having((s) => s.executiveSegment, 'absence seg', ExecutiveReportSegment.absence),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'absence ok', LoadStatus.success)
            .having((s) => s.absenceReport?.totalAbsent, 'absent', 4)
            .having((s) => s.isDailyServingsActive, 'not servings', isFalse),
        isA<PrincipalReportsState>().having((s) => s.executiveSegment, 'servings seg', ExecutiveReportSegment.servings),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'servings ok', LoadStatus.success)
            .having((s) => s.dailyServings?.totalRecommendedServings, 'servings', 112)
            .having((s) => s.isDailyServingsActive, 'servings active', isTrue),
      ],
    );

    blocTest<PrincipalReportsBloc, PrincipalReportsState>(
      'surfaces partialFailure honestly when one sub-call in dual-fetch finance segment fails',
      build: () {
        when(() => repo.getAccountingSummary('2026-11', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            AccountingSummaryReport(
              month: '2026-11',
              period: '11-2026',
              invoiceCount: 10,
              billed: 10000000,
              paidToDate: 9000000,
              remaining: 1000000,
              overdue: 0,
              payrollCount: 5,
              payrollTotalNet: 5000000,
              tuitionIncome: 9000000,
              payrollOutflow: 5000000,
              operatingOutflow: 0,
              purchaseOutflow: 0,
              refundOutflow: 0,
              recordedNet: 4000000,
            ),
          ),
        );
        when(
          () => repo.getFinanceReport('11-2026', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi tải báo cáo học phí')));
        return PrincipalReportsBloc(repo);
      },
      act: (bloc) => bloc.add(const ReportsStarted(isVicePrincipal: false, month: '2026-11')),
      expect: () => [
        isA<PrincipalReportsState>().having((s) => s.status, 'loading', LoadStatus.loading),
        isA<PrincipalReportsState>()
            .having((s) => s.status, 'success', LoadStatus.success)
            .having((s) => s.accountingSummary?.recordedNet, 'accounting ok', 4000000)
            .having((s) => s.partialFailure, 'partial failure', isA<ServerFailure>()),
      ],
    );
  });
}
