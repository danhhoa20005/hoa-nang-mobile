import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_log_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_quick_search_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_gate_log_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_quick_search_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

class _MockGuardGateLogBloc extends MockBloc<GuardGateLogEvent, GuardGateLogState> implements GuardGateLogBloc {}

class _MockGuardQuickSearchBloc extends MockBloc<GuardQuickSearchEvent, GuardQuickSearchState>
    implements GuardQuickSearchBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

Future<void> _expectZeroZoneErrors(Future<void> Function() body) async {
  final errors = <Object>[];
  await runZonedGuarded(() async {
    await body();
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }, (error, _) => errors.add(error));
  expect(errors, isEmpty);
}

void main() {
  late _MockGuardOpsRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const CreateGuardIncidentParams(
        category: 'other',
        severity: 'normal',
        location: 'Cổng chính',
        description: 'Kiểm tra an toàn',
      ),
    );
  });

  setUp(() {
    repo = _MockGuardOpsRepository();
  });

  group('GuardOps mid-flight close safety (100X-01)', () {
    test('GuardDashboardBloc: đóng khi tải tổng quan hoặc tạo sự cố đang chờ không ném StateError', () async {
      final dashCompleter = Completer<Result<GuardDashboardSummary>>();
      final incidentCompleter = Completer<Result<GuardIncident>>();
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getDashboard(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => dashCompleter.future);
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
      when(() => repo.createIncident(any())).thenAnswer((_) => incidentCompleter.future);

      await _expectZeroZoneErrors(() async {
        final loadBloc = GuardDashboardBloc(repo)..add(const GuardDashboardLoaded(dateKey: '2026-12-03'));
        await Future<void>.delayed(Duration.zero);
        await loadBloc.close();
        dashCompleter.complete(const Result.success(GuardDashboardSummary(dateKey: '2026-12-03')));

        final writeBloc = GuardDashboardBloc(repo)
          ..add(
            const GuardDashboardIncidentCreated(
              CreateGuardIncidentParams(
                category: 'other',
                severity: 'normal',
                location: 'Cổng chính',
                description: 'Kiểm tra an toàn',
              ),
            ),
          );
        await Future<void>.delayed(Duration.zero);
        final closing = writeBloc.close();
        incidentCompleter.complete(
          const Result.success(
            GuardIncident(
              id: 'inc-1',
              incidentDate: '2026-12-03',
              category: 'other',
              severity: 'normal',
              location: 'Cổng chính',
              description: 'Kiểm tra an toàn',
              status: 'open',
            ),
          ),
        );
        await closing;
      });
    });

    test('GuardGateLogBloc & GuardQuickSearchBloc: đóng khi future đang chờ không ném StateError', () async {
      final logCompleter = Completer<Result<List<GuardGateEvent>>>();
      final searchCompleter = Completer<Result<List<GuardStudentSummary>>>();
      when(
        () => repo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => logCompleter.future);
      when(
        () => repo.searchGuardStudents(
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => searchCompleter.future);

      await _expectZeroZoneErrors(() async {
        final logBloc = GuardGateLogBloc(repo)..add(const GuardGateLogLoaded(dateKey: '2026-12-03'));
        final searchBloc = GuardQuickSearchBloc(repo)..add(const GuardQuickSearchStarted());
        await Future<void>.delayed(Duration.zero);
        await logBloc.close();
        await searchBloc.close();

        logCompleter.complete(const Result.success([]));
        searchCompleter.complete(const Result.success([]));
      });
    });

    test('GuardGatePickupBloc, GuardLogsBloc & GuardSafetyBloc: đóng giữa load và ghi an toàn', () async {
      final classroomsCompleter = Completer<Result<List<GuardClassroom>>>();
      final visitorsCompleter = Completer<Result<List<GuardVisitor>>>();
      final incidentsCompleter = Completer<Result<List<GuardIncident>>>();
      final qrCompleter = Completer<Result<GuardQrResolveResult>>();
      final checkoutCompleter = Completer<Result<GuardVisitor>>();
      final acceptCompleter = Completer<Result<GuardShiftHandover>>();

      when(
        () => repo.getPickupClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => classroomsCompleter.future);
      when(
        () => repo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.searchGuardStudents(
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => visitorsCompleter.future);
      when(
        () => repo.getExpectedOrders(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getEmergencyMode(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getIncidents(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) => incidentsCompleter.future);
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getReceivers(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.resolveQrCode(any())).thenAnswer((_) => qrCompleter.future);
      when(() => repo.checkoutVisitor(any())).thenAnswer((_) => checkoutCompleter.future);
      when(
        () => repo.acceptHandover(
          handoverId: any(named: 'handoverId'),
          acceptanceNote: any(named: 'acceptanceNote'),
        ),
      ).thenAnswer((_) => acceptCompleter.future);

      await _expectZeroZoneErrors(() async {
        // 1. Restartable loads closed mid-flight
        final loadGate = GuardGatePickupBloc(repo)..add(const GuardGateStarted(dateKey: '2026-12-03'));
        final loadLogs = GuardLogsBloc(repo)..add(const GuardLogsLoaded(dateKey: '2026-12-03'));
        final loadSafety = GuardSafetyBloc(repo)..add(const GuardSafetyLoaded(dateKey: '2026-12-03'));
        await Future<void>.delayed(Duration.zero);
        await Future.wait([loadGate.close(), loadLogs.close(), loadSafety.close()]);
        classroomsCompleter.complete(const Result.success([]));
        visitorsCompleter.complete(const Result.success([]));
        incidentsCompleter.complete(const Result.success([]));

        // 2. Droppable writes completing while closing
        final gateBloc = GuardGatePickupBloc(repo)..add(const GuardGateQrResolved('QR-12345'));
        final logsBloc = GuardLogsBloc(repo)..add(const GuardVisitorCheckedOut('v-1'));
        final safetyBloc = GuardSafetyBloc(repo)..add(const GuardHandoverAccepted(handoverId: 'h-1'));
        await Future<void>.delayed(Duration.zero);

        final closings = [gateBloc.close(), logsBloc.close(), safetyBloc.close()];
        qrCompleter.complete(const Result.success(GuardQrResolveResult(type: 'student', studentName: 'Bé An')));
        checkoutCompleter.complete(
          const Result.success(
            GuardVisitor(
              id: 'v-1',
              fullName: 'Khách A',
              purpose: 'Họp',
              hostName: 'BGH',
              visitDate: '2026-12-03',
              status: 'checked_out',
            ),
          ),
        );
        acceptCompleter.complete(
          const Result.success(
            GuardShiftHandover(
              id: 'h-1',
              handoverDate: '2026-12-03',
              shiftName: GuardShiftName.morning,
              receiverName: 'Bảo vệ Minh',
              status: 'accepted',
            ),
          ),
        );
        await Future.wait(closings);
      });
    });
  });

  group('GuardOps sheet scroll virtualization safety (100X-02)', () {
    testWidgets('GuardGateLogSheet & GuardQuickSearchSheet dùng ListView ảo hóa (shrinkWrap == false)', (tester) async {
      final logBloc = _MockGuardGateLogBloc();
      final quickBloc = _MockGuardQuickSearchBloc();

      final events = List<GuardGateEvent>.generate(
        30,
        (i) => GuardGateEvent(
          id: 'ev-$i',
          studentId: 's-$i',
          studentName: 'Bé Cổng $i',
          studentCode: 'HS$i',
          className: 'Mầm 1',
          gateDate: '2026-12-03',
          direction: 'arrival',
          method: 'qr',
        ),
      );
      final students = List<GuardStudentSummary>.generate(
        20,
        (i) => GuardStudentSummary(id: 'st-$i', fullName: 'Học Sinh $i', studentCode: 'M$i', className: 'Lá 1'),
      );
      when(() => logBloc.state).thenReturn(GuardGateLogState(status: LoadStatus.success, events: events));
      when(() => quickBloc.state).thenReturn(GuardQuickSearchState(status: LoadStatus.success, students: students));

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showGuardGateLogSheet(ctx, bloc: logBloc),
                    child: const Text('GateLog'),
                  ),
                  ElevatedButton(
                    onPressed: () => showGuardQuickSearchSheet(ctx, bloc: quickBloc, onOpenGate: () {}),
                    child: const Text('QuickSearch'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('GateLog'));
      await tester.pumpAndSettle();
      expect(tester.widget<ListView>(find.byType(ListView).last).shrinkWrap, isFalse);
      await tester.scrollUntilVisible(find.text('Bé Cổng 29'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Bé Cổng 29'), findsOneWidget);
      Navigator.of(tester.element(find.text('Bé Cổng 29'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('QuickSearch'));
      await tester.pumpAndSettle();
      expect(tester.widget<ListView>(find.byType(ListView).last).shrinkWrap, isFalse);
      await tester.scrollUntilVisible(find.text('Học Sinh 19'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Học Sinh 19'), findsOneWidget);
    });
  });
}
