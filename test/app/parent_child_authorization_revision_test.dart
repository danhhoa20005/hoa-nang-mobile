import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/data/mappers/auth_mapper.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _PushBloc extends MockBloc<PushNotificationEvent, PushNotificationState> implements PushNotificationBloc {}

class _StudentRepository extends Mock implements StudentRepository {}

class _ClassroomRepository extends Mock implements ClassroomRepository {}

const _a = StudentSummary(id: 'child-a', fullName: 'Fixture child A', className: 'Fixture class');
const _b = StudentSummary(id: 'child-b', fullName: 'Fixture child B', className: 'Fixture class');
const _tenant = Tenant(id: 'fixture-school', code: 'FIXTURE', name: 'Fixture school', status: 'active');

AuthSession _session(Object? studentIds, {bool omitIds = false}) => AuthSession(
  user: AuthMapper.user({
    '_id': 'fixture-parent',
    'username': 'fixture-parent',
    'role': 'parent',
    'parentInfo': <String, Object?>{if (!omitIds) 'studentIds': studentIds},
  }),
  tenant: _tenant,
);

void main() {
  late _AuthBloc auth;
  late _PushBloc push;
  late _StudentRepository students;
  late StreamController<AuthState> authEvents;
  late AuthState authState;
  late List<PushSessionContext> pushContexts;
  late ChildSelectorBloc child;

  setUp(() async {
    await sl.reset();
    auth = _AuthBloc();
    push = _PushBloc();
    students = _StudentRepository();
    authEvents = StreamController<AuthState>.broadcast();
    authState = AuthState(status: AuthStatus.authenticated, session: _session(['child-a', 'child-b']));
    when(() => auth.state).thenAnswer((_) => authState);
    when(() => auth.stream).thenAnswer((_) => authEvents.stream);
    when(() => push.state).thenReturn(const PushNotificationState());
    when(() => push.stream).thenAnswer((_) => const Stream<PushNotificationState>.empty());
    pushContexts = [];
    when(() => push.add(any())).thenAnswer((invocation) {
      final event = invocation.positionalArguments.single as PushNotificationEvent;
      if (event is PushNotificationSessionUpdated && event.session != null) pushContexts.add(event.session!);
    });
    sl
      ..registerFactory<ChildSelectorBloc>(() => ChildSelectorBloc(GetMyChildren(students)))
      ..registerFactory<ClassSelectorBloc>(() => ClassSelectorBloc(GetMyClassrooms(_ClassroomRepository())));
  });

  setUpAll(() {
    registerFallbackValue(const PushNotificationSessionUpdated(null));
  });

  tearDown(() async {
    await authEvents.close();
    await sl.reset();
  });

  Future<void> pumpScope(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<PushNotificationBloc>.value(value: push),
        ],
        child: MaterialApp(
          home: SessionScope(
            child: Builder(
              builder: (context) {
                child = context.watch<ChildSelectorBloc>();
                return Text(child.state.selectedId ?? 'NO_CHILD');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> changeScope(WidgetTester tester, AuthSession next) async {
    authState = AuthState(status: AuthStatus.authenticated, session: next);
    authEvents.add(authState);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('SEC-01: same-parent revocation clears selected child and push scope before reconciliation', (
    tester,
  ) async {
    final reload = Completer<Result<List<StudentSummary>>>();
    var calls = 0;
    when(() => students.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
      calls++;
      return calls == 1 ? const Result.success([_a, _b]) : reload.future;
    });
    await pumpScope(tester);
    expect(find.text('child-a'), findsOneWidget);
    expect(pushContexts.last.allowedStudentIds, {'child-a', 'child-b'});

    await changeScope(tester, _session(['child-b']));
    expect(find.text('NO_CHILD'), findsOneWidget);
    expect(pushContexts.last.isChildScopeVerified, isFalse);
    expect(calls, 2);

    // A stale list result must not widen the explicit authorization from /auth/me.
    reload.complete(const Result.success([_a, _b]));
    await tester.pumpAndSettle();
    expect(find.text('child-b'), findsOneWidget);
    expect(child.state.children.map((student) => student.id), ['child-b']);
    expect(pushContexts.last.allowedStudentIds, {'child-b'});
  });

  testWidgets('SEC-01: known empty scope differs from missing metadata and cannot retain children', (tester) async {
    when(() => students.getMyChildren(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([_a, _b]));
    await pumpScope(tester);
    await changeScope(tester, _session(const <String>[]));
    await tester.pumpAndSettle();
    expect(child.state.children, isEmpty);
    expect(child.state.selectedId, isNull);
    expect(pushContexts.last.allowedStudentIds, isEmpty);
  });

  testWidgets('SEC-01: failed reconciliation cannot restore a known revoked child', (tester) async {
    var calls = 0;
    when(() => students.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
      calls++;
      return calls == 1 ? const Result.success([_a, _b]) : const Result.failure(NetworkFailure());
    });
    await pumpScope(tester);
    await changeScope(tester, _session(['child-b']));
    await tester.pumpAndSettle();
    expect(child.state.children, isEmpty);
    expect(child.state.selectedId, isNull);
    expect(pushContexts.last.isChildScopeVerified, isFalse);
  });

  testWidgets('SEC-01: an in-flight old child list is canceled and its late result cannot repaint', (tester) async {
    final first = Completer<Result<List<StudentSummary>>>();
    final cancellations = <Cancellation>[];
    when(() => students.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((invocation) {
      cancellations.add(invocation.namedArguments[#cancellation] as Cancellation);
      if (cancellations.length == 1) return first.future;
      return Future.value(const Result.success([_b]));
    });
    await pumpScope(tester);
    await changeScope(tester, _session(['child-b']));
    expect(cancellations.first.isCancelled, isTrue);
    first.complete(const Result.success([_a]));
    await tester.pumpAndSettle();
    expect(child.state.selectedId, 'child-b');
    expect(child.state.children, [_b]);
  });

  testWidgets('SEC-01: missing linkage metadata loads authoritative children instead of an empty scope', (
    tester,
  ) async {
    authState = AuthState(status: AuthStatus.authenticated, session: _session(null, omitIds: true));
    when(() => students.getMyChildren(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([_a]));
    await pumpScope(tester);
    expect(child.state.selectedId, 'child-a');
    expect(pushContexts.last.isChildScopeVerified, isTrue);
    expect(pushContexts.last.allowedStudentIds, {'child-a'});
  });
}
