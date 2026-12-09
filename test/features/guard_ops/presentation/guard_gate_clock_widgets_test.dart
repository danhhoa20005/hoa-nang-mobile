import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_gate_pickup_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_direct_handover_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _GateBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState> implements GuardGatePickupBloc {}

class _Repository extends Mock implements GuardOpsRepository {}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

const _ready = GuardGatePickupState(
  status: LoadStatus.success,
  dateKey: '2026-12-09',
  todayKey: '2026-12-09',
  segment: GuardGateSegment.gateArrival,
  students: [GuardStudentSummary(id: 'student-a', fullName: 'Synthetic student')],
);

void main() {
  setUpAll(() => registerFallbackValue(const GuardGateClockChecked()));

  group('school-day lifecycle', () {
    late DateTime now;
    late _Repository repository;
    late Completer<Result<List<GuardGateEvent>>> nextDayEvents;
    late GuardGatePickupBloc bloc;

    setUp(() async {
      now = DateTime.utc(2026, 12, 9, 16, 59, 59);
      repository = _Repository();
      nextDayEvents = Completer<Result<List<GuardGateEvent>>>();
      when(() => repository.getPickupClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(
        () => repository.getGateEvents(
          dateKey: '2026-12-09',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repository.getGateEvents(
          dateKey: '2026-12-10',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => nextDayEvents.future);
      when(
        () => repository.searchGuardStudents(
          search: '',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => Result.success(_ready.students));
      bloc = GuardGatePickupBloc(repository, clock: () => now)
        ..add(const GuardGateStarted())
        ..add(const GuardGateSegmentChanged(GuardGateSegment.gateArrival));
      await Future<void>.delayed(Duration.zero);
    });

    tearDown(() async {
      if (!nextDayEvents.isCompleted) {
        nextDayEvents.complete(const Result.success([]));
      }
      await bloc.close().timeout(const Duration(seconds: 2));
    });

    for (final resumed in [false, true]) {
      testWidgets('${resumed ? 'resume' : 'midnight timer'} disables arrival before the new-day response', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            BlocProvider<GuardGatePickupBloc>.value(
              value: bloc,
              child: GuardGatePickupView(clock: () => now),
            ),
          ),
        );
        await tester.pump();
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.students, hasLength(1));
        expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNotNull);

        if (resumed) {
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        }
        now = DateTime.utc(2026, 12, 9, 17, 0, 1);
        if (resumed) {
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          await tester.pump();
        } else {
          await tester.pump(const Duration(seconds: 2));
        }
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNull);
        expect(bloc.state.todayKey, '2026-12-10');
        expect(nextDayEvents.isCompleted, isFalse);
        verify(
          () => repository.getGateEvents(
            dateKey: '2026-12-10',
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
        nextDayEvents.complete(const Result.success([]));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  testWidgets('OTP unknown shows honest recovery guidance without a misleading reload action', (tester) async {
    final bloc = _GateBloc();
    when(() => bloc.state).thenReturn(
      _ready.copyWith(
        unknownOutcome: true,
        pendingWrite: const GuardPendingWrite(
          kind: GuardPendingWriteKind.otp,
          dateKey: '2026-12-09',
          classroomId: 'class-a',
          studentId: 'student-a',
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        BlocProvider<GuardGatePickupBloc>.value(
          value: bloc,
          child: GuardGatePickupView(clock: () => DateTime.utc(2026, 12, 9, 8)),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Tải lại danh sách không xác nhận được thao tác này'), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsNothing);
    expect(tester.widget<LucianMorphActionButton>(find.byType(LucianMorphActionButton)).onPressed, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a direct handover modal opened on the old day stays disabled after a new-day reload', (tester) async {
    final bloc = _GateBloc();
    final states = StreamController<GuardGatePickupState>();
    whenListen(bloc, states.stream, initialState: _ready);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showGuardDirectHandoverSheet(
                context,
                bloc: bloc,
                item: const GuardPickupRosterItem(
                  studentId: 'student-a',
                  fullName: 'Synthetic student',
                  pickerOptions: [GuardPickerOption(key: 'picker-a', fullName: 'Synthetic adult')],
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    final submit = find.byWidgetPredicate(
      (widget) => widget is AppButton && widget.label == 'Xác nhận bàn giao trực tiếp',
    );
    expect(tester.widget<AppButton>(submit).onPressed, isNotNull);

    states.add(_ready.copyWith(dateKey: '2026-12-10', todayKey: '2026-12-10'));
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    verifyNever(() => bloc.add(any()));
    await tester.pumpWidget(const SizedBox.shrink());
    await states.close();
  });
}
