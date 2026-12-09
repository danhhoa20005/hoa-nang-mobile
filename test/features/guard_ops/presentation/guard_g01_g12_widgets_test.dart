import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_log_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_quick_search_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_home_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_arrival_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_deliveries_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_direct_handover_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_gate_log_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_incident_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_picker_photo_card.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_pickup_roster_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_quick_search_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_visitors_tab.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGuardDashboardBloc extends MockBloc<GuardDashboardEvent, GuardDashboardState>
    implements GuardDashboardBloc {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockGuardLogsBloc extends MockBloc<GuardLogsEvent, GuardLogsState> implements GuardLogsBloc {}

class _MockGuardSafetyBloc extends MockBloc<GuardSafetyEvent, GuardSafetyState> implements GuardSafetyBloc {}

class _MockGuardGateLogBloc extends MockBloc<GuardGateLogEvent, GuardGateLogState> implements GuardGateLogBloc {}

class _MockGuardQuickSearchBloc extends MockBloc<GuardQuickSearchEvent, GuardQuickSearchState>
    implements GuardQuickSearchBloc {}

const _securityUser = AuthUser(
  id: 'u-sec',
  username: 'baove01',
  role: UserRole.guard,
  rawRole: 'guard',
  fullName: 'Trần Văn Hùng',
  position: 'security',
  campus: 'Cơ sở 1',
);

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const GuardDashboardRefreshed());
    registerFallbackValue(const GuardGateRefreshed());
    registerFallbackValue(const GuardSafetyRefreshed());
    registerFallbackValue(const GuardGateLogRefreshed());
    registerFallbackValue(const GuardQuickSearchNextPageRequested());
  });

  testWidgets('G02 -> G03 -> G04: chạm thẻ học sinh mở G03 Chi tiết đón trẻ trước khi sang G04 xác nhận', (
    tester,
  ) async {
    final gateBloc = _MockGuardGatePickupBloc();
    const scheduled = GuardPickupRecord(
      id: 'rec1',
      studentId: 's1',
      studentName: 'Bé Minh Khôi',
      className: 'Mầm 1',
      pickupDate: '2026-12-03',
      expectedPickupTime: '16:30',
      authorizationMethod: 'otp',
      status: 'scheduled',
      note: 'Ông ngoại đón giúp',
      picker: GuardPickupPicker(
        pickerId: 'p1',
        fullName: 'Ông Hùng',
        relationship: 'Ông ngoại',
        phone: '0901234567',
        identityCardLast4: '4321',
        photoUrl: 'https://cdn.kindexa.vn/hung.jpg',
        vehicleType: 'Xe máy',
        vehiclePlate: '51G-88888',
      ),
    );
    const state = GuardGatePickupState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      todayKey: '2026-12-03',
      classrooms: [GuardClassroom(id: 'c1', name: 'Mầm 1')],
      selectedClassroomId: 'c1',
      roster: GuardPickupRoster(
        classroomId: 'c1',
        classroomName: 'Mầm 1',
        pickupDate: '2026-12-03',
        totalStudents: 2,
        presentCount: 1,
        departedCount: 0,
        waitingCount: 1,
        items: [
          GuardPickupRosterItem(
            studentId: 's1',
            studentCode: 'HS001',
            fullName: 'Bé Minh Khôi',
            className: 'Mầm 1',
            attendanceStatus: 'present',
            isPresentToday: true,
            scheduledPickup: scheduled,
            pickerOptions: [
              GuardPickerOption(
                key: 'opt1',
                fullName: 'Mẹ Lan',
                relationship: 'Mẹ',
                phone: '0909998888',
                photoUrl: 'https://cdn.kindexa.vn/lan.jpg',
                vehicleType: 'Ô tô',
                vehiclePlate: '51A-12345',
              ),
            ],
          ),
          GuardPickupRosterItem(
            studentId: 's2',
            studentCode: 'HS002',
            fullName: 'Bé Gia Bảo',
            className: 'Mầm 1',
            attendanceStatus: 'absent',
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

    // Lọc chip Vắng mặt trong G02
    await tester.ensureVisible(find.text('Vắng mặt (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vắng mặt (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Bé Gia Bảo'), findsOneWidget);
    expect(find.text('Bé Minh Khôi'), findsNothing);

    await tester.ensureVisible(find.text('Đã đăng ký (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã đăng ký (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Bé Minh Khôi'), findsOneWidget);

    // Chạm thẻ học sinh mở G03 Chi tiết đón trẻ
    await tester.ensureVisible(find.text('Bé Minh Khôi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bé Minh Khôi'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Đăng ký người đón chưa phải xác minh — vui lòng đối chiếu giấy tờ, ảnh và biển số tại cổng trước khi bàn giao.',
      ),
      findsOneWidget,
    );
    expect(find.text('OTP đón hộ'), findsOneWidget);
    expect(find.textContaining('16:30'), findsOneWidget);
    expect(find.textContaining('****4321'), findsOneWidget);
    expect(find.textContaining('Ông ngoại đón giúp'), findsOneWidget);
    expect(find.text('Mẹ Lan'), findsOneWidget);
    expect(find.byType(GuardPickerPhotoCard), findsAtLeastNWidgets(1));

    // Nhấn nút chính mở G04 xác nhận (không bỏ qua đối chiếu)
    await tester.ensureVisible(find.text('Tiến hành đối chiếu & bàn giao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiến hành đối chiếu & bàn giao'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận đối chiếu & giao trẻ'), findsOneWidget);
    verifyNever(() => gateBloc.add(any()));
  });

  testWidgets('G04 DirectHandoverSheet hiện cảnh báo chính sách khi chọn người đón chưa đăng ký', (tester) async {
    final gateBloc = _MockGuardGatePickupBloc();
    when(() => gateBloc.state).thenReturn(const GuardGatePickupState());
    const item = GuardPickupRosterItem(
      studentId: 's1',
      fullName: 'Bé An',
      className: 'Mầm 1',
      pickerOptions: [GuardPickerOption(key: 'opt1', fullName: 'Mẹ Lan', relationship: 'Mẹ')],
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showGuardDirectHandoverSheet(ctx, bloc: gateBloc, item: item),
              child: const Text('Mở G04'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở G04'));
    await tester.pumpAndSettle();

    expect(find.text('Quy định người đón chưa đăng ký'), findsNothing);
    await tester.tap(find.text('Nhập người đón khác'));
    await tester.pumpAndSettle();

    expect(find.text('Quy định người đón chưa đăng ký'), findsOneWidget);
    expect(find.textContaining('OTP xác thực từ phụ huynh'), findsOneWidget);
  });

  testWidgets('G01 Home + G11 Hàng đợi xác minh + G09 Báo cáo sự cố từ Home + G06/G08 khi chạm dòng', (tester) async {
    final dashBloc = _MockGuardDashboardBloc();
    when(() => dashBloc.state).thenReturn(
      const GuardDashboardState(
        status: LoadStatus.success,
        dateKey: '2026-12-03',
        summary: GuardDashboardSummary(dateKey: '2026-12-03', visitorsInsideCount: 1, openIncidentsCount: 1),
        handovers: [
          GuardShiftHandover(
            id: 'ho1',
            handoverDate: '2026-12-03',
            shiftName: GuardShiftName.morning,
            receiverName: 'Trần Văn Hùng',
            status: 'accepted',
          ),
        ],
        scheduledPickups: [
          GuardPickupRecord(
            id: 'p-otp',
            studentId: 's1',
            studentName: 'Bé An',
            className: 'Mầm 1',
            pickupDate: '2026-12-03',
            expectedPickupTime: '16:15',
            authorizationMethod: 'otp',
            status: 'scheduled',
            isStudentAbsent: true,
            picker: GuardPickupPicker(
              fullName: 'Cô Hoa',
              photoUrl: 'https://cdn.kindexa.vn/hoa.jpg',
              vehiclePlate: '51G-12345',
            ),
          ),
        ],
        visitorsInside: [
          GuardVisitor(
            id: 'v1',
            fullName: 'Ông Đức',
            purpose: 'Sửa điều hòa',
            hostName: 'Văn phòng',
            visitDate: '2026-12-03',
            status: 'inside',
            organization: 'Điện lạnh ABC',
            badgeNumber: 'K-09',
          ),
        ],
        openIncidents: [
          GuardIncident(
            id: 'inc1',
            incidentDate: '2026-12-03',
            category: 'invalid_picker',
            severity: 'serious',
            location: 'Cổng chính',
            description: 'Người đón không khớp ảnh hồ sơ',
            status: 'open',
            studentName: 'Bé An',
            reportedByName: 'Bảo vệ Hùng',
          ),
        ],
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

    expect(find.text('Ca sáng · Đang trực'), findsOneWidget);
    expect(find.text('Cơ sở 1'), findsOneWidget);
    expect(find.text('Chờ đón hôm nay'), findsOneWidget);
    expect(find.text('Cần xác minh'), findsOneWidget);
    expect(find.text('Xác nhận giao trẻ'), findsNothing);

    // Mở G11 Trường hợp cần xác minh
    await tester.tap(find.text('Cần xác minh'));
    await tester.pumpAndSettle();
    expect(find.text('Trường hợp cần xác minh'), findsOneWidget);
    expect(find.text('Đón hộ qua mã OTP'), findsOneWidget);
    expect(find.text('Cần đối chiếu ảnh chân dung'), findsOneWidget);
    expect(find.text('Bé đang điểm danh vắng mặt'), findsOneWidget);
    expect(find.text('Xác nhận giao trẻ'), findsNothing);
    Navigator.of(tester.element(find.text('Trường hợp cần xác minh'))).pop();
    await tester.pumpAndSettle();

    // Mở G09 Báo cáo sự cố trực tiếp từ Home & kiểm tra cảnh báo ứng cứu tại chỗ
    await tester.tap(find.text('Báo cáo sự cố'));
    await tester.pumpAndSettle();
    expect(find.text(kGuardOnSiteEmergencyNotice), findsOneWidget);
    Navigator.of(tester.element(find.text('Báo cáo sự cố an ninh'))).pop();
    await tester.pumpAndSettle();

    // Chạm khách đang trong trường mở G06
    await tester.scrollUntilVisible(find.text('Ông Đức'), 250);
    await tester.tap(find.text('Ông Đức'));
    await tester.pumpAndSettle();
    expect(find.text('Điện lạnh ABC'), findsOneWidget);
    expect(find.text('K-09'), findsOneWidget);
    Navigator.of(tester.element(find.text('Điện lạnh ABC'))).pop();
    await tester.pumpAndSettle();

    // Chạm sự cố đang theo dõi mở G08
    await tester.scrollUntilVisible(find.text('Người đón không khớp ảnh hồ sơ'), 250);
    await tester.tap(find.text('Người đón không khớp ảnh hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('Dòng thời gian xử lý'), findsOneWidget);
    expect(find.text('Liên quan: Bé An'), findsOneWidget);
    expect(find.text('Đóng sự cố'), findsNothing);
  });

  testWidgets('G10 QuickSearchSheet & GuardArrivalTab hiển thị dữ liệu che và nút Tải thêm phân trang', (tester) async {
    final quickBloc = _MockGuardQuickSearchBloc();
    when(() => quickBloc.state).thenReturn(
      const GuardQuickSearchState(
        status: LoadStatus.success,
        hasMore: true,
        students: [
          GuardStudentSummary(
            id: 's1',
            fullName: 'Bé Minh Anh',
            studentCode: 'HS001',
            className: 'Lá 1',
            emergencyContactName: 'Mẹ Hoa',
            emergencyPhoneLast4: '6789',
            authorizedPickers: [
              GuardMaskedPicker(id: 'p1', fullName: 'Bố Nam', phoneLast4: '1122', identityCardLast4: '9988'),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showGuardQuickSearchSheet(ctx, bloc: quickBloc, onOpenGate: () {}),
              child: const Text('Mở G10'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở G10'));
    await tester.pumpAndSettle();

    expect(find.text('Bé Minh Anh'), findsOneWidget);
    expect(find.textContaining('***6789'), findsOneWidget);
    expect(find.textContaining('CCCD ***9988'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tải thêm'), 180, scrollable: find.byType(Scrollable).last);
    expect(find.text('Tải thêm'), findsOneWidget);
    await tester.tap(find.text('Tải thêm'));
    verify(() => quickBloc.add(const GuardQuickSearchNextPageRequested())).called(1);
    Navigator.of(tester.element(find.text('Tải thêm'))).pop();
    await tester.pumpAndSettle();

    // GuardArrivalTab có nút Tải thêm và lối mở Nhật ký cổng
    final gateBloc = _MockGuardGatePickupBloc();
    const arrivalState = GuardGatePickupState(
      status: LoadStatus.success,
      studentsHasMore: true,
      students: [GuardStudentSummary(id: 's1', fullName: 'Bé An', studentCode: 'HS01', className: 'Mầm 1')],
    );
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

    await tester.scrollUntilVisible(find.text('Tải thêm'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Tải thêm'));
    verify(() => gateBloc.add(const GuardGateStudentSearchChanged('', loadMore: true))).called(1);
    await tester.scrollUntilVisible(find.text('Nhật ký cổng'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Nhật ký cổng'), findsOneWidget);
  });

  testWidgets('G05 + G06: tìm kiếm/lọc khách & giao hàng và mở chi tiết G06 đầy đủ', (tester) async {
    final logsBloc = _MockGuardLogsBloc();
    const logsState = GuardLogsState(
      status: LoadStatus.success,
      visitors: [
        GuardVisitor(
          id: 'v1',
          fullName: 'Anh Khánh',
          phone: '0905111222',
          organization: 'VNPT',
          purpose: 'Bảo trì internet',
          hostName: 'Kế toán',
          allowedArea: 'Phòng kỹ thuật',
          identityLast4: '7766',
          vehiclePlate: '59X1-12345',
          badgeNumber: 'THE-05',
          note: 'Có giấy giới thiệu',
          recordedByName: 'Bảo vệ Hùng',
          visitDate: '2026-12-03',
          status: 'inside',
        ),
      ],
      deliveries: [
        GuardSupplierDelivery(
          id: 'd1',
          deliveryDate: '2026-12-03',
          orderCode: 'PO-2026-09',
          supplierName: 'Thực phẩm Sạch Việt',
          driverName: 'Anh Tùng',
          phone: '0912333444',
          vehiclePlate: '51C-55555',
          itemsDescription: 'Rau củ hữu cơ 20kg',
          recipientName: 'Bếp trưởng Mai',
          allowedArea: 'Cổng bếp',
          note: 'Kiểm đủ phiếu giao',
          recordedByName: 'Bảo vệ Hùng',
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

    await tester.enterText(find.byType(AppSearchBar), 'VNPT');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anh Khánh'));
    await tester.pumpAndSettle();
    // SĐT mặc định được che PII, bấm biểu tượng hiện để đối chiếu đầy đủ.
    expect(find.text('0905111222'), findsNothing);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.text('0905111222'), findsOneWidget);
    expect(find.text('Phòng kỹ thuật'), findsOneWidget);
    expect(find.text('****7766'), findsOneWidget);
    expect(find.text('Có giấy giới thiệu'), findsOneWidget);
    expect(find.text('Xác nhận khách rời trường'), findsOneWidget);
    Navigator.of(tester.element(find.text('0905111222'))).pop();
    await tester.pumpAndSettle();

    // Chuyển sang GuardDeliveriesTab
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: BlocProvider<GuardLogsBloc>.value(
            value: logsBloc,
            child: const GuardDeliveriesTab(state: logsState, isToday: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đã rời cổng (0)'));
    await tester.pumpAndSettle();
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Thực phẩm Sạch Việt'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Thực phẩm Sạch Việt'));
    await tester.pumpAndSettle();
    expect(find.text('PO-2026-09'), findsOneWidget);
    expect(find.text('Bếp trưởng Mai'), findsOneWidget);
    expect(find.text('Kiểm đủ phiếu giao'), findsOneWidget);
    expect(find.text('Xác nhận xe giao hàng ra'), findsOneWidget);
  });

  testWidgets('G07 + G08 + G09: sắp xếp mức độ ưu tiên, dòng thời gian G08 không có nút đóng và cảnh báo tại chỗ', (
    tester,
  ) async {
    final safetyBloc = _MockGuardSafetyBloc();
    final state = GuardSafetyState(
      status: LoadStatus.success,
      dateKey: '2026-12-03',
      incidents: [
        GuardIncident(
          id: 'inc-norm',
          incidentDate: '2026-12-03',
          category: 'traffic',
          severity: 'normal',
          location: 'Cổng phụ',
          description: 'Kẹt xe nhẹ giờ đón',
          status: 'open',
          occurredAt: DateTime.utc(2026, 12, 3, 9, 0),
        ),
        GuardIncident(
          id: 'inc-emg',
          incidentDate: '2026-12-03',
          category: 'fire',
          severity: 'emergency',
          location: 'Khu bếp',
          description: 'Phát hiện mùi khét',
          actionTaken: 'Ngắt cầu dao điện bếp',
          studentName: 'Bé An',
          status: 'open',
          reportedAt: DateTime.utc(2026, 12, 3, 8, 30),
          reportedByName: 'Bảo vệ Hùng',
          acknowledgedAt: DateTime.utc(2026, 12, 3, 8, 35),
          acknowledgedByName: 'Hiệu trưởng Lan',
          managementNotes: [
            GuardManagementNote(
              authorName: 'Hiệu trưởng Lan',
              authorRole: 'principal',
              note: 'Sơ tán lớp gần bếp ra sân trước ngay',
              createdAt: DateTime.utc(2026, 12, 3, 8, 36),
            ),
          ],
        ),
      ],
    );
    when(() => safetyBloc.state).thenReturn(state);

    // Kiểm tra cảnh báo ứng cứu tại chỗ trên _EmergencyPanicCard
    await tester.pumpWidget(
      _wrap(
        BlocProvider<GuardSafetyBloc>.value(
          value: safetyBloc,
          child: const GuardIncidentsHandoverView(currentUserId: 'u-sec'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(kGuardOnSiteEmergencyNotice), findsOneWidget);

    // Kiểm tra thứ tự ưu tiên emergency lên đầu trong GuardIncidentsTab
    final emgY = tester.getTopLeft(find.text('Phát hiện mùi khét')).dy;
    final normY = tester.getTopLeft(find.text('Kẹt xe nhẹ giờ đón')).dy;
    expect(emgY, lessThan(normY));

    // Lọc chip Khẩn cấp -> mở chi tiết G08
    await tester.ensureVisible(find.text('Khẩn cấp (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khẩn cấp (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Kẹt xe nhẹ giờ đón'), findsNothing);

    await tester.ensureVisible(find.text('Phát hiện mùi khét'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phát hiện mùi khét'));
    await tester.pumpAndSettle();
    expect(find.text('Dòng thời gian xử lý'), findsOneWidget);
    expect(find.text('Ngắt cầu dao điện bếp'), findsOneWidget);
    expect(find.text('Liên quan: Bé An'), findsOneWidget);
    expect(find.text('Ban Giám hiệu tiếp nhận'), findsOneWidget);
    expect(find.text('Sơ tán lớp gần bếp ra sân trước ngay'), findsOneWidget);
    expect(find.text('Đang xử lý'), findsAtLeastNWidgets(1));
    expect(find.text('Bàn giao quản lý'), findsAtLeastNWidgets(1));
    expect(find.text('Đóng sự cố'), findsNothing);
    expect(find.text('closed'), findsNothing);
  });

  testWidgets('G12 Nhật ký cổng chỉ đọc hiển thị đủ >20 lượt không cắt và không có nút xóa/sửa', (tester) async {
    final logBloc = _MockGuardGateLogBloc();
    final events = List<GuardGateEvent>.generate(
      24,
      (i) => GuardGateEvent(
        id: 'e$i',
        studentId: 's$i',
        studentName: 'Bé Số $i',
        studentCode: 'HS${100 + i}',
        className: 'Mầm 1',
        gateDate: '2026-12-03',
        direction: i.isEven ? 'arrival' : 'departure',
        method: i.isEven ? 'manual' : 'qr',
        recordedByName: 'Bảo vệ Hùng',
        note: i == 23 ? 'Ghi chú cuối cùng' : '',
        occurredAt: DateTime.utc(2026, 12, 3, 7, i),
      ),
    );
    when(() => logBloc.state)
        .thenReturn(GuardGateLogState(status: LoadStatus.success, dateKey: '2026-12-03', events: events));

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showGuardGateLogSheet(ctx, bloc: logBloc),
              child: const Text('Mở G12'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở G12'));
    await tester.pumpAndSettle();

    expect(find.text('Nhật ký cổng'), findsOneWidget);
    expect(find.text('Chỉ đọc'), findsOneWidget);
    expect(find.text('Tất cả (24)'), findsOneWidget);
    expect(find.text('Đến cổng (12)'), findsOneWidget);
    expect(find.text('Ra cổng (12)'), findsOneWidget);
    expect(find.text('Xóa'), findsNothing);
    expect(find.text('Chỉnh sửa'), findsNothing);

    await tester.scrollUntilVisible(find.text('Bé Số 23'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Bé Số 23'), findsOneWidget);
    expect(find.textContaining('Ghi chú cuối cùng'), findsOneWidget);
  });
}
