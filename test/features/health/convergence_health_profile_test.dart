import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_profile_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockStudentHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const StudentHealthCleared());
  });

  testWidgets('B-05: StudentProfileView ưu tiên hiển thị đầy đủ detail.parents thay vì bị che bởi AuthUser', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final childBloc = _MockChildBloc();
    final healthBloc = _MockStudentHealthBloc();

    const summary = StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1');
    const detailWithBothParents = StudentDetail(
      summary: summary,
      parents: [
        StudentParentContact(fullName: 'Anh Nguyễn Hùng', phone: '0901111111', relationship: 'Bố', isPrimary: true),
        StudentParentContact(fullName: 'Chị Trần Mai', phone: '0902222222', relationship: 'Mẹ'),
      ],
    );

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 'u1',
            username: 'parent01',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Tài Khoản Đăng Nhập',
            phone: '0999999999',
          ),
          tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    when(
      () => healthBloc.state,
    ).thenReturn(const StudentHealthState(status: LoadStatus.success, studentId: 's1', detail: detailWithBothParents));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<StudentHealthBloc>.value(value: healthBloc),
          ],
          child: const StudentProfileView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Chị Trần Mai'), 200, scrollable: listScrollable);

    expect(find.text('Anh Nguyễn Hùng'), findsOneWidget);
    expect(find.text('0901111111'), findsOneWidget);
    expect(find.text('Chị Trần Mai'), findsOneWidget);
    expect(find.text('0902222222'), findsOneWidget);
    expect(find.text('Tài Khoản Đăng Nhập'), findsNothing);
  });

  testWidgets('B-09: StudentProfileView dùng ChildScope hiển thị loading/failure và reset khi selectedId == null', (
    tester,
  ) async {
    final childController = StreamController<ChildSelectorState>.broadcast();
    addTearDown(childController.close);
    final childBloc = _MockChildBloc();
    final healthBloc = _MockStudentHealthBloc();

    const loadingState = ChildSelectorState(status: LoadStatus.loading);
    whenListen(childBloc, childController.stream, initialState: loadingState);
    when(() => healthBloc.state).thenReturn(const StudentHealthState());

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<StudentHealthBloc>.value(value: healthBloc),
          ],
          child: const StudentProfileView(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(AppSkeleton), findsOneWidget);

    const failureState = ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure());
    when(() => childBloc.state).thenReturn(failureState);
    childController.add(failureState);
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorState), findsOneWidget);

    const summary = StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1');
    const selectedState = ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1');
    when(() => childBloc.state).thenReturn(selectedState);
    when(() => healthBloc.state).thenReturn(
      const StudentHealthState(
        status: LoadStatus.success,
        studentId: 's1',
        detail: StudentDetail(summary: summary),
      ),
    );
    childController.add(selectedState);
    await tester.pumpAndSettle();

    const clearedState = ChildSelectorState(status: LoadStatus.empty);
    when(() => childBloc.state).thenReturn(clearedState);
    childController.add(clearedState);
    await tester.pumpAndSettle();
    verify(() => healthBloc.add(const StudentHealthCleared())).called(1);
  });
}
