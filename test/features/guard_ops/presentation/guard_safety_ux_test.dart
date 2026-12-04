import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/lucian_bell_button.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_gate_pickup_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_home_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_visitors_deliveries_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_arrival_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_confirm_pickup_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_direct_handover_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_picker_photo_card.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_pickup_roster_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_support_home_view.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_visitors_tab.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockGuardDashboardBloc extends MockBloc<GuardDashboardEvent, GuardDashboardState>
    implements GuardDashboardBloc {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockGuardLogsBloc extends MockBloc<GuardLogsEvent, GuardLogsState> implements GuardLogsBloc {}

const _nurseUser = AuthUser(
  id: 'u-nurse',
  username: 'yte01',
  role: UserRole.guard,
  rawRole: 'guard',
  fullName: 'Nguyễn Thị Mai',
  position: 'nurse',
);

const _securityUser = AuthUser(
  id: 'u-sec',
  username: 'baove01',
  role: UserRole.guard,
  rawRole: 'guard',
  fullName: 'Trần Văn Hùng',
  position: 'security',
);

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  testWidgets('ConfirmPickupSheet và DirectHandoverSheet hiển thị GuardPickerPhotoCard khi người đón có photoUrl', (
    tester,
  ) async {
    final gateBloc = _MockGuardGatePickupBloc();
    when(() => gateBloc.state).thenReturn(const GuardGatePickupState());
    const rec = GuardPickupRecord(
      id: 'rec1',
      studentId: 's1',
      studentName: 'Bé An',
      className: 'Mầm 1',
      pickupDate: '2026-12-03',
      status: 'scheduled',
      picker: GuardPickupPicker(pickerId: 'p1', fullName: 'Anh Tuấn', photoUrl: 'https://cdn.hoanang.edu.vn/tuan.jpg'),
    );
    const rosterItem = GuardPickupRosterItem(
      studentId: 's1',
      fullName: 'Bé An',
      className: 'Mầm 1',
      pickerOptions: [
        GuardPickerOption(
          key: 'opt1',
          fullName: 'Chị Hương',
          relationship: 'Mẹ',
          photoUrl: 'https://cdn.hoanang.edu.vn/huong.jpg',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  onPressed: () => showGuardConfirmPickupSheet(ctx, bloc: gateBloc, record: rec),
                  child: const Text('Mở xác nhận'),
                ),
                ElevatedButton(
                  onPressed: () => showGuardDirectHandoverSheet(ctx, bloc: gateBloc, item: rosterItem),
                  child: const Text('Mở trực tiếp'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở xác nhận'));
    await tester.pumpAndSettle();
    expect(find.byType(GuardPickerPhotoCard), findsOneWidget);
    expect(find.textContaining('Ảnh chân dung người đón'), findsOneWidget);
    Navigator.of(tester.element(find.byType(GuardPickerPhotoCard))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở trực tiếp'));
    await tester.pumpAndSettle();
    expect(find.byType(GuardPickerPhotoCard), findsOneWidget);
    expect(find.text('Đã đối chiếu ảnh chân dung người đón (Bắt buộc)'), findsOneWidget);
  });

  testWidgets('GuardGatePickupView hiển thị AppNoticeBanner cố định khi unknownOutcome=true và nút tải lại', (
    tester,
  ) async {
    final gateBloc = _MockGuardGatePickupBloc();
    when(() => gateBloc.state).thenReturn(
      const GuardGatePickupState(
        status: LoadStatus.success,
        unknownOutcome: true,
        unknownOutcomeMessage: 'Chưa rõ kết quả bàn giao trẻ do quá thời gian chờ.',
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<GuardGatePickupBloc>.value(value: gateBloc, child: const GuardGatePickupView())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppNoticeBanner), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => gateBloc.add(const GuardGateRefreshed())).called(1);
  });

  testWidgets('Nhân viên hỗ trợ (nurse) bị khóa ở 3 trang an ninh và không dựng BLoC an ninh hay nút khẩn cấp', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: _nurseUser,
          tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );

    for (final page in const <Widget>[
      GuardGatePickupPage(),
      GuardVisitorsDeliveriesPage(),
      GuardIncidentsHandoverPage(),
    ]) {
      await tester.pumpWidget(_wrap(BlocProvider<AuthBloc>.value(value: authBloc, child: page)));
      await tester.pumpAndSettle();

      expect(find.byType(AppNoticeBanner), findsOneWidget);
      expect(find.text('Về không gian nhân viên hỗ trợ'), findsOneWidget);
      expect(find.text('Kích hoạt chế độ khẩn cấp'), findsNothing);
    }
  });

  testWidgets('GuardSupportHomeView ẩn các lối tắt thuộc module bị tắt theo TenantModules', (tester) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: _nurseUser,
          tenant: Tenant(
            id: 't1',
            code: 'HN',
            name: 'Hoa Nắng',
            status: 'active',
            moduleGateConfigured: true,
            enabledModules: [TenantModules.timekeeping],
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const GuardSupportHomeView(user: _nurseUser),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chấm công cá nhân'), findsOneWidget);
    expect(find.text('Bảng lương'), findsNothing);
    expect(find.text('Nhiệm vụ Ban Giám hiệu'), findsNothing);
  });

  testWidgets('GuardHomeView hiển thị 2 nút thao tác nhanh 1 chạm và không gắn số sự cố vào chuông thông báo', (
    tester,
  ) async {
    final dashBloc = _MockGuardDashboardBloc();
    when(() => dashBloc.state).thenReturn(
      const GuardDashboardState(
        status: LoadStatus.success,
        dateKey: '2026-12-03',
        summary: GuardDashboardSummary(
          dateKey: '2026-12-03',
          visitorsInsideCount: 2,
          openIncidentsCount: 4,
          handovers: [
            GuardShiftHandover(
              id: 'h1',
              handoverDate: '2026-12-03',
              shiftName: GuardShiftName.morning,
              receiverId: 'u-sec',
              receiverName: 'Trần Văn Hùng',
              status: 'pending',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<GuardDashboardBloc>.value(
          value: dashBloc,
          child: const GuardHomeView(user: _securityUser),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tìm trẻ / người đón'), findsOneWidget);
    expect(find.text('Báo cáo sự cố'), findsOneWidget);
    final bell = tester.widget<LucianBellButton>(find.byType(LucianBellButton));
    expect(bell.unreadCount, 0);
  });

  testWidgets('GuardPickupRosterTab dùng thuật ngữ Đã bàn giao / Đã đăng ký và hiện AppFilterEmptyState khi lọc rỗng', (
    tester,
  ) async {
    final gateBloc = _MockGuardGatePickupBloc();
    const state = GuardGatePickupState(
      status: LoadStatus.success,
      classrooms: [GuardClassroom(id: 'c1', name: 'Mầm 1')],
      selectedClassroomId: 'c1',
      roster: GuardPickupRoster(
        classroomId: 'c1',
        classroomName: 'Mầm 1',
        pickupDate: '2026-12-03',
        totalStudents: 2,
        presentCount: 2,
        departedCount: 1,
        waitingCount: 1,
        items: [
          GuardPickupRosterItem(studentId: 's1', fullName: 'Bé Gia Hân', className: 'Mầm 1', departed: true),
          GuardPickupRosterItem(
            studentId: 's2',
            fullName: 'Bé Minh Khôi',
            className: 'Mầm 1',
            scheduledPickup: GuardPickupRecord(
              id: 'p2',
              studentId: 's2',
              studentName: 'Bé Minh Khôi',
              pickupDate: '2026-12-03',
              status: 'scheduled',
              picker: GuardPickupPicker(fullName: 'Mẹ Lan'),
            ),
          ),
        ],
      ),
    );
    when(() => gateBloc.state).thenReturn(state);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<GuardGatePickupBloc>.value(
            value: gateBloc,
            child: const GuardPickupRosterTab(state: state),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã bàn giao'), findsAtLeastNWidgets(2));
    expect(find.text('Đã đăng ký'), findsOneWidget);
    expect(find.text('Đã đón về'), findsNothing);
    expect(find.text('Có lịch đón'), findsNothing);

    await tester.enterText(find.byType(AppSearchBar), 'Không tồn tại');
    await tester.pumpAndSettle();

    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    expect(find.text('Xóa bộ lọc'), findsOneWidget);
    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Bé Gia Hân'), findsOneWidget);
  });

  testWidgets('GuardVisitorsTab và GuardArrivalTab hiển thị AppFilterEmptyState với nút Xóa bộ lọc khi lọc rỗng', (
    tester,
  ) async {
    final logsBloc = _MockGuardLogsBloc();
    const logsState = GuardLogsState(
      status: LoadStatus.success,
      visitors: [
        GuardVisitor(
          id: 'v1',
          fullName: 'Ông Nam',
          purpose: 'Giao văn phòng phẩm',
          hostName: 'Văn phòng',
          visitDate: '2026-12-03',
          status: 'inside',
        ),
      ],
    );
    when(() => logsBloc.state).thenReturn(logsState);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<GuardLogsBloc>.value(
            value: logsBloc,
            child: const GuardVisitorsTab(state: logsState, isToday: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đã rời trường (0)'));
    await tester.pumpAndSettle();
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Ông Nam'), findsOneWidget);

    final gateBloc = _MockGuardGatePickupBloc();
    const arrivalState = GuardGatePickupState(status: LoadStatus.success, searchQuery: 'XYZ', students: []);
    when(() => gateBloc.state).thenReturn(arrivalState);
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<GuardGatePickupBloc>.value(
            value: gateBloc,
            child: const GuardArrivalTab(state: arrivalState),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    verify(() => gateBloc.add(const GuardGateStudentSearchChanged(''))).called(1);
  });
}
