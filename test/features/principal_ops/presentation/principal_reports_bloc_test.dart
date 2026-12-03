import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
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
        when(() => repo.getAccountingSummary('2026-11')).thenAnswer(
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
        when(() => repo.getFinanceReport('11-2026')).thenAnswer(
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
        when(() => repo.getClassQualityReport(startDate: '2026-11-01', endDate: '2026-11-30')).thenAnswer(
          (_) async =>
              const Result.success(ClassQualityReport(startDate: '2026-11-01', endDate: '2026-11-30', classes: [])),
        );
        when(() => repo.getDailyServings(any())).thenAnswer(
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
        verifyNever(() => repo.getAccountingSummary(any()));
        verifyNever(() => repo.getFinanceReport(any()));
        verifyNever(
          () => repo.getHrAudit(
            fromDate: any(named: 'fromDate'),
            toDate: any(named: 'toDate'),
          ),
        );
      },
    );
  });
}
