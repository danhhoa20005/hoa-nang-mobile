import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_requests_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockProfileRequestsBloc extends MockBloc<ProfileRequestsEvent, ProfileRequestsState>
    implements ProfileRequestsBloc {}

void main() {
  testWidgets('ProfileRequestsView hiển thị lịch sử yêu cầu, trạng thái và reviewNote', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final reqBloc = _MockProfileRequestsBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Mẫu', className: 'Mầm 1')],
        selectedId: 's1',
      ),
    );
    when(() => reqBloc.state).thenReturn(
      const ProfileRequestsState(
        status: LoadStatus.success,
        studentId: 's1',
        requests: [
          ProfileChangeRequest(
            id: 'r1',
            studentId: 's1',
            studentName: 'Bé Mẫu',
            changes: [ProfileChangeEntry(field: 'allergies', displayValue: 'Tôm')],
            status: 'pending',
            reviewNote: 'Đang kiểm tra hồ sơ',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ProfileRequestsBloc>.value(value: reqBloc),
          ],
          child: const ProfileRequestsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dị ứng'), findsOneWidget);
    expect(find.text('Chưa cập nhật → Tôm'), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
    expect(find.text('Đang kiểm tra hồ sơ'), findsOneWidget);
  });

  testWidgets('STT 19.2: ProfileRequestsView đối chiếu giá trị cũ từ currentStudent và giá trị đề nghị mới', (
    tester,
  ) async {
    final childBloc = _MockChildSelectorBloc();
    final reqBloc = _MockProfileRequestsBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Mẫu', className: 'Mầm 1')],
        selectedId: 's1',
      ),
    );
    when(() => reqBloc.state).thenReturn(
      const ProfileRequestsState(
        status: LoadStatus.success,
        studentId: 's1',
        currentStudent: StudentDetail(
          summary: StudentSummary(id: 's1', fullName: 'Bé Mẫu', gender: 'female'),
          address: 'Số 10 Cũ',
          ethnicity: 'Kinh',
        ),
        requests: [
          ProfileChangeRequest(
            id: 'r2',
            studentId: 's1',
            studentName: 'Bé Mẫu',
            changes: [
              ProfileChangeEntry(field: 'address', displayValue: 'Số 20 Mới'),
              ProfileChangeEntry(field: 'ethnicity', displayValue: 'Tày'),
              ProfileChangeEntry(field: 'gender', displayValue: 'male'),
            ],
            status: 'pending',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ProfileRequestsBloc>.value(value: reqBloc),
          ],
          child: const ProfileRequestsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Số 10 Cũ → Số 20 Mới'), findsOneWidget);
    expect(find.text('Kinh → Tày'), findsOneWidget);
    expect(find.text('Nữ → Nam'), findsOneWidget);
  });

  testWidgets('P1-09: kéo làm mới an toàn qua awaitBlocIdle khi BLoC đóng giữa chừng', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final reqBloc = _MockProfileRequestsBloc();
    final controller = StreamController<ProfileRequestsState>.broadcast();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Mẫu', className: 'Mầm 1')],
        selectedId: 's1',
      ),
    );
    const loadedState = ProfileRequestsState(
      status: LoadStatus.success,
      studentId: 's1',
      requests: [
        ProfileChangeRequest(
          id: 'r1',
          studentId: 's1',
          studentName: 'Bé Mẫu',
          changes: [ProfileChangeEntry(field: 'address', displayValue: 'Mới')],
          status: 'pending',
        ),
      ],
    );
    whenListen(reqBloc, controller.stream, initialState: loadedState);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ProfileRequestsBloc>.value(value: reqBloc),
          ],
          child: const ProfileRequestsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final refreshIndicator = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
    final future = refreshIndicator.onRefresh();
    // Đóng stream ngay lập tức mô phỏng BLoC bị đóng khi rời màn hình -> không được ném StateError.
    await controller.close();
    await expectLater(future, completes);
  });
}
