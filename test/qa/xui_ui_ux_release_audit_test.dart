import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/constants/preschool_enums.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';
import 'package:school_mobile/core/widgets/app_offline_banner.dart';
import 'package:school_mobile/core/widgets/domain_cards.dart';
import 'package:school_mobile/core/widgets/lucian_checklist_card.dart';
import 'package:school_mobile/core/widgets/lucian_morph_action_button.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_metric.dart';
import 'package:school_mobile/core/widgets/lucian_send_button.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/core/widgets/lucian_unsaved_bar.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_draft_memory.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_thread_page.dart';
import 'package:school_mobile/features/chat/presentation/widgets/conversation_tile.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_allergy_callout.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_reports_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_reports_page.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_requests_page.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_tasks/presentation/pages/staff_tasks_page.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/schedule_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/students/presentation/widgets/child_switcher.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStaffingBloc extends MockBloc<MyStaffingEvent, MyStaffingState> implements MyStaffingBloc {}

class _MockProfileRequestsBloc extends MockBloc<ProfileRequestsEvent, ProfileRequestsState>
    implements ProfileRequestsBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockStaffTasksBloc extends MockBloc<StaffTasksEvent, StaffTasksState> implements StaffTasksBloc {}

class _MockPrincipalReportsBloc extends MockBloc<PrincipalReportsEvent, PrincipalReportsState>
    implements PrincipalReportsBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

class _FakeOfflineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => false;

  @override
  Stream<bool> get onStatusChanged => Stream<bool>.value(false);
}

const _testTenant = Tenant(id: 'tn1', code: 'HN01', name: 'Mầm non Hoa Nắng', status: 'active');

double _srgbChannel(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) => 0.2126 * _srgbChannel(c.r) + 0.7152 * _srgbChannel(c.g) + 0.0722 * _srgbChannel(c.b);

double _contrastRatio(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

Widget _testApp({
  required Widget child,
  RoleTheme role = RoleTheme.parent,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('vi'),
  Size viewport = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
  bool disableAnimations = false,
  double keyboardInset = 0,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: viewport,
      textScaler: textScaler,
      disableAnimations: disableAnimations,
      viewInsets: EdgeInsets.only(bottom: keyboardInset),
    ),
    child: MaterialApp(
      theme: AppTheme.build(role, brightness),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: viewport,
          textScaler: textScaler,
          disableAnimations: disableAnimations,
          viewInsets: EdgeInsets.only(bottom: keyboardInset),
        ),
        child: inner!,
      ),
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(MyStaffingLoaded(DateTime(2026, 12, 1)));
    registerFallbackValue(const MyStaffingRefreshed());
    registerFallbackValue(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
    registerFallbackValue(const StaffTasksRefreshed());
    registerFallbackValue(
      const StaffTaskCreated(
        title: 't',
        description: 'd',
        department: 'teacher',
        priority: PrincipalTaskPriority.normal,
      ),
    );
    registerFallbackValue(const NotificationsStarted());
    registerFallbackValue(const TeacherPickupOtpSearchChanged(''));
  });

  group('XUI-01 & XUI-17: Design Tokens, Motion Parity & Lucian Duration Hygiene', () {
    test(
      'tokens.json v7.1.0 đồng bộ 1:1 với AppDurations và 0 literal Duration(milliseconds:) trong lucian_*.dart',
      () {
        final tokensFile = File('design-system/tokens.json');
        expect(tokensFile.existsSync(), isTrue);
        final jsonMap = jsonDecode(tokensFile.readAsStringSync()) as Map<String, dynamic>;
        expect(jsonMap['version'], '7.1.0');

        final motion = jsonMap['motion'] as Map<String, dynamic>;
        expect(motion['pressMs'], AppDurations.press.inMilliseconds);
        expect(motion['releaseMs'], AppDurations.release.inMilliseconds);
        expect(motion['selectionMs'], AppDurations.selection.inMilliseconds);
        expect(motion['microMs'], AppDurations.micro.inMilliseconds);
        expect(motion['standardMs'], AppDurations.standard.inMilliseconds);
        expect(motion['settledMs'], AppDurations.settled.inMilliseconds);
        expect(motion['mediumMs'], AppDurations.medium.inMilliseconds);
        expect(motion['dialogMs'], AppDurations.dialog.inMilliseconds);
        expect(motion['navigationMs'], AppDurations.navigation.inMilliseconds);
        expect(motion['sheetMs'], AppDurations.sheet.inMilliseconds);
        expect(motion['progressMs'], AppDurations.progress.inMilliseconds);
        expect(motion['emphasisMs'], AppDurations.emphasis.inMilliseconds);
        expect(motion['springMs'], AppDurations.spring.inMilliseconds);
        expect(motion['springSlowMs'], AppDurations.springSlow.inMilliseconds);
        expect(motion['morphMs'], AppDurations.morph.inMilliseconds);
        expect(motion['successMs'], AppDurations.success.inMilliseconds);
        expect(motion['waveMs'], AppDurations.wave.inMilliseconds);
        expect(motion['celebrationMs'], AppDurations.celebration.inMilliseconds);
        expect(motion['pulseHoldMs'], AppDurations.pulseHold.inMilliseconds);
        expect(motion['copyResetMs'], AppDurations.copyReset.inMilliseconds);
        expect(motion['bannerAutoAdvanceMs'], AppDurations.bannerAutoAdvance.inMilliseconds);
        expect(motion['toastHoldMs'], AppDurations.toastHold.inMilliseconds);
        expect(motion['reducedMotionMs'], AppDurations.reducedMotion.inMilliseconds);

        final widgetDir = Directory('lib/core/widgets');
        final lucianFiles = widgetDir
            .listSync()
            .whereType<File>()
            .where((f) => f.uri.pathSegments.last.startsWith('lucian_') && f.path.endsWith('.dart'))
            .toList();
        expect(lucianFiles, isNotEmpty);

        final rawMsPattern = RegExp(r'Duration\s*\(\s*milliseconds\s*:\s*\d+');
        for (final file in lucianFiles) {
          final src = file.readAsStringSync();
          expect(
            rawMsPattern.hasMatch(src),
            isFalse,
            reason: '${file.path} không được chứa Duration(milliseconds:) cứng — phải dùng AppDurations.*',
          );
        }
      },
    );
  });

  group('XUI-08: WCAG 2.2 AA Contrast & Critical Warning Readability', () {
    test('Độ tương phản độc lập Light & Dark >= 4.5:1 cho chữ và >= 3.0:1 cho thành phần UI tương tác', () {
      for (final brightness in Brightness.values) {
        final theme = AppTheme.build(RoleTheme.parent, brightness);
        final scheme = theme.colorScheme;
        final tactile = theme.extension<TactileTheme>()!;
        final sem = theme.extension<SemanticColors>()!;

        // 1. ConversationTile draft preview (scheme.secondary trên surface)
        expect(
          _contrastRatio(scheme.secondary, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'Draft label contrast ($brightness)',
        );

        // 2. MessageBubble sent timestamp (onPrimary trên primary) & received timestamp (onSurfaceVariant trên surface)
        expect(
          _contrastRatio(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
          reason: 'Sent MessageBubble timestamp contrast ($brightness)',
        );
        expect(
          _contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'Received MessageBubble timestamp contrast ($brightness)',
        );

        // 3. LucianSendButton active fill (actionStrong vs Colors.white / darkBackground)
        final sendFg = brightness == Brightness.dark ? AppPalette.darkBackground : Colors.white;
        expect(
          _contrastRatio(sendFg, tactile.actionStrong),
          greaterThanOrEqualTo(4.5),
          reason: 'LucianSendButton active icon contrast ($brightness)',
        );

        // 4. AttendanceCalendar future day text & unrecorded interactive border
        final futureBg = Color.alphaBlend(scheme.surfaceContainerHighest.withValues(alpha: 0.45), scheme.surface);
        expect(
          _contrastRatio(scheme.onSurfaceVariant, futureBg),
          greaterThanOrEqualTo(4.5),
          reason: 'AttendanceCalendar future day text contrast ($brightness)',
        );
        expect(
          _contrastRatio(tactile.outlineInteractive, scheme.surface),
          greaterThanOrEqualTo(3.0),
          reason: 'Interactive cell border contrast ($brightness)',
        );

        // 5. Semantic warning/danger trên container tương ứng >= 4.5:1
        expect(_contrastRatio(sem.warning, sem.warningContainer), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(sem.danger, sem.dangerContainer), greaterThanOrEqualTo(4.5));
      }
    });

    testWidgets('CareAllergyCallout, AppOfflineBanner, ConversationTile & LucianSendButton đạt chuẩn hiển thị', (
      tester,
    ) async {
      ChatDraftMemory.write('c1', 'Nháp đang gõ dở');
      addTearDown(ChatDraftMemory.clearAll);

      await tester.pumpWidget(
        _testApp(
          child: Scaffold(
            body: ListView(
              children: [
                AppOfflineBanner(networkInfo: _FakeOfflineNetworkInfo()),
                CareAllergyCallout(
                  alerts: const ClassroomDietaryAlerts(
                    classroomName: 'Lớp Mầm 1',
                    count: 1,
                    blockedAllergens: ['Sữa bò'],
                    alerts: [
                      StudentDietaryAlert(
                        studentId: 's1',
                        studentName: 'Bé An',
                        allergies: [StudentAllergyItem(allergen: 'Sữa bò', severity: 'severe')],
                      ),
                    ],
                  ),
                  onRetry: () {},
                ),
                ConversationTile(
                  conversation: const Conversation(
                    id: 'c1',
                    otherUserId: 't1',
                    otherName: 'Cô Lan',
                    studentId: 's1',
                    studentName: 'Bé An',
                    className: 'Mầm 1',
                    lastMessageText: 'Chào mẹ',
                  ),
                  onTap: () {},
                ),
                LucianSendButton(tooltip: 'Gửi tin nhắn', enabled: true, sending: false, onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cảnh báo offline dùng cỡ chữ >= 14sp (bodyMedium)
      final offlineText = tester.widget<Text>(find.textContaining('Mất kết nối mạng'));
      expect(offlineText.style?.fontSize ?? 14, greaterThanOrEqualTo(14));

      // Bản nháp hội thoại hiển thị rõ ràng
      expect(find.textContaining('Nháp đang gõ dở'), findsOneWidget);

      // LucianSendButton trước khi server xác nhận hiển thị máy bay gửi, KHÔNG hiện tích xanh giả tạo
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });
  });

  group('XUI-02, XUI-04 & XUI-10: Adaptive Layout, 320x568 @ 200% & Bottom Sheet Safety', () {
    testWidgets('ScheduleView co giãn không tràn ở 320x568 @ 200% và tách biệt lỗi tải Thông báo nội bộ', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final bloc = _MockStaffingBloc();
      when(() => bloc.state).thenReturn(
        MyStaffingState(
          status: LoadStatus.success,
          selectedDate: DateTime(2026, 12, 7),
          data: const MyStaffingData(
            date: '2026-12-07',
            classrooms: [
              StaffingClassroom(
                id: 'c1',
                name: 'Lớp Mầm Chồi Hoa Hướng Dương 1',
                assignedNames: ['Cô Nguyễn Thị Mai Hương'],
                quotaStatus: 'shortage',
              ),
            ],
          ),
          noticesFailure: const NetworkFailure(),
        ),
      );

      await tester.pumpWidget(
        _testApp(
          role: RoleTheme.teacher,
          viewport: const Size(320, 568),
          textScaler: const TextScaler.linear(2.0),
          child: BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Tuần trước'), findsOneWidget);
      expect(find.text('Tuần sau'), findsOneWidget);

      final scrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Thử lại'), 180, scrollable: scrollable);
      expect(tester.takeException(), isNull);
      expect(find.text('Chưa có thông báo nội bộ'), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('ProfileRequestsView xếp dọc nhãn & giá trị so sánh ở 320x568 @ 200% không tràn khung', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final childBloc = _MockChildSelectorBloc();
      final reqBloc = _MockProfileRequestsBloc();
      const studentSummary = StudentSummary(id: 'st1', fullName: 'Nguyễn Hoàng Bảo An', className: 'Lớp Chồi 2');
      when(
        () => childBloc.state,
      ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [studentSummary], selectedId: 'st1'));
      when(() => reqBloc.state).thenReturn(
        ProfileRequestsState(
          status: LoadStatus.success,
          studentId: 'st1',
          requests: [
            ProfileChangeRequest(
              id: 'r1',
              studentId: 'st1',
              studentName: 'Nguyễn Hoàng Bảo An',
              status: 'approved',
              reviewerName: 'Văn phòng trường',
              reviewedAt: DateTime(2026, 12, 6, 9, 30),
              changes: const [
                ProfileChangeEntry(
                  field: 'address',
                  displayValue: '456 Điện Biên Phủ, Phường Võ Thị Sáu, Quận 3, TP.HCM',
                ),
              ],
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _testApp(
          viewport: const Size(320, 568),
          textScaler: const TextScaler.linear(2.0),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<ProfileRequestsBloc>.value(value: reqBloc),
            ],
            child: const ProfileRequestsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('456 Điện Biên Phủ'), findsOneWidget);
    });

    testWidgets(
      'Bottom Sheets (ChildPicker, Notifications detail, Pickup OTP) có nút đóng >= 48dp & không tràn ở 320x568 @ 200%',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 568));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1. showChildPicker với danh sách nhiều con ở 320x568 @ 200%
        final childBloc = _MockChildSelectorBloc();
        final manyChildren = List<StudentSummary>.generate(
          6,
          (i) => StudentSummary(id: 's$i', fullName: 'Bé Nguyễn Minh Khôi ${i + 1}', className: 'Lớp Lá ${i + 1}'),
        );
        when(
          () => childBloc.state,
        ).thenReturn(ChildSelectorState(status: LoadStatus.success, children: manyChildren, selectedId: 's0'));

        await tester.pumpWidget(
          _testApp(
            viewport: const Size(320, 568),
            textScaler: const TextScaler.linear(2.0),
            child: BlocProvider<ChildSelectorBloc>.value(
              value: childBloc,
              child: Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(onPressed: () => showChildPicker(ctx), child: const Text('OPEN_PICKER')),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OPEN_PICKER'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        final closeBtnSize = tester.getSize(find.widgetWithIcon(IconButton, Icons.close_rounded));
        expect(closeBtnSize.width, greaterThanOrEqualTo(48));
        expect(closeBtnSize.height, greaterThanOrEqualTo(48));
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 2. TeacherPickupOtpSheet ở 320x568 @ 160% + bàn phím ảo 200dp + EN locale
        final otpBloc = _MockTeacherPickupOtpBloc();
        when(() => otpBloc.state).thenReturn(
          const TeacherPickupOtpState(
            selectedStudent: PickupStudentSearchItem(
              id: 's1',
              fullName: 'Nguyen Bao An',
              studentCode: 'HS01',
              className: 'Seed 1',
            ),
          ),
        );

        await tester.pumpWidget(
          _testApp(
            role: RoleTheme.teacher,
            locale: const Locale('en'),
            viewport: const Size(320, 568),
            textScaler: const TextScaler.linear(1.6),
            keyboardInset: 200,
            child: BlocProvider<TeacherPickupOtpBloc>.value(
              value: otpBloc,
              child: const Scaffold(body: TeacherPickupOtpSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        expect(find.text(PreschoolEnums.pickerRelationLabel(PreschoolEnums.defaultPickerRelation, 'en')), findsWidgets);

        // 3. NotificationsView detail sheet có nút đóng ở 320x568 @ 200%
        final notifBloc = _MockNotificationsBloc();
        final authBloc = _MockAuthBloc();
        when(() => authBloc.state).thenReturn(
          const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: 'u1',
                username: 'parent01',
                role: UserRole.parent,
                rawRole: 'parent',
                fullName: 'Phụ huynh',
              ),
              tenant: _testTenant,
            ),
          ),
        );
        when(() => notifBloc.state).thenReturn(
          NotificationsState(
            status: LoadStatus.success,
            items: [
              AppNotification(
                id: 'n1',
                title: 'Thông báo nghỉ lễ dài ngày',
                message: 'Nhà trường trân trọng thông báo lịch nghỉ lễ giải phóng miền Nam và quốc tế lao động. ' * 4,
                isRead: true,
                createdAt: DateTime(2026, 12, 7, 8),
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          _testApp(
            viewport: const Size(320, 568),
            textScaler: const TextScaler.linear(2.0),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<NotificationsBloc>.value(value: notifBloc),
              ],
              child: const NotificationsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Thông báo nghỉ lễ dài ngày'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'CreateTaskSheet giữ nguyên bản nháp khi lỗi server và không lặp nút trên TopBar StaffTasks/PrincipalReports',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final tasksBloc = _MockStaffTasksBloc();
        final stateController = StreamController<StaffTasksState>.broadcast();
        addTearDown(stateController.close);
        var currentState = const StaffTasksState(status: LoadStatus.empty);
        when(() => tasksBloc.state).thenAnswer((_) => currentState);
        when(() => tasksBloc.stream).thenAnswer((_) => stateController.stream);

        await tester.pumpWidget(
          _testApp(
            role: RoleTheme.teacher,
            viewport: const Size(430, 932),
            child: BlocProvider<StaffTasksBloc>.value(value: tasksBloc, child: const StaffTasksView(isExecutive: true)),
          ),
        );
        await tester.pumpAndSettle();

        // Chỉ còn đúng 1 nút "Thông báo nội bộ" (đã gỡ icon trùng lặp trên TopBar)
        expect(find.byIcon(Icons.campaign_outlined), findsOneWidget);

        await tester.tap(find.byIcon(Icons.add_task_rounded));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Kiểm tra an toàn sân chơi');
        await tester.pump();
        await tester.ensureVisible(find.byType(LucianMorphActionButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(LucianMorphActionButton));
        await tester.pump();

        // Phát trạng thái lỗi từ BLoC -> Sheet KHÔNG tự đóng mất nháp
        currentState = currentState.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ServerFailure(message: 'Máy chủ bận, vui lòng thử lại'),
        );
        stateController.add(currentState);
        await tester.pumpAndSettle();

        expect(find.text('Kiểm tra an toàn sân chơi'), findsOneWidget);
        expect(find.textContaining('Máy chủ bận'), findsOneWidget);

        // Tương tự trên PrincipalReportsView: chỉ có đúng 1 CTA Báo cáo đã lưu (không lặp icon TopBar)
        final reportsBloc = _MockPrincipalReportsBloc();
        when(
          () => reportsBloc.state,
        ).thenReturn(const PrincipalReportsState(status: LoadStatus.success, isVicePrincipal: true, month: '2026-12'));
        await tester.pumpWidget(
          _testApp(
            role: RoleTheme.teacher,
            viewport: const Size(430, 932),
            child: BlocProvider<PrincipalReportsBloc>.value(
              value: reportsBloc,
              child: const PrincipalReportsView(isVicePrincipal: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.folder_copy_outlined), findsOneWidget);
      },
    );
  });

  group('XUI-09, XUI-11 & XUI-14: Touch Targets >= 48dp, Screen-Reader Actions & Reduced Motion', () {
    testWidgets('LucianSlideConfirm hỗ trợ chạm đơn 2 bước (WCAG 2.5.7) mà không cần kéo trượt', (tester) async {
      var confirmed = 0;
      await tester.pumpWidget(
        _testApp(
          child: Scaffold(
            body: Center(
              child: LucianSlideConfirm(
                label: 'Trượt để chốt đối soát',
                confirmedLabel: 'Đã chốt đối soát',
                onConfirmed: () => confirmed++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Bước 1: chạm lần đầu mở khóa xác nhận 2 bước (không cần thao tác kéo)
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pump(const Duration(milliseconds: 50));
      expect(confirmed, 0);

      // Bước 2: chạm lần hai hoàn tất xác nhận
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets(
      'LucianUnsavedBar ẩn khỏi cây ngữ nghĩa khi visible=false; LucianChecklistCard & MessageBubble có ngữ nghĩa đầy đủ',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        try {
          var longPressed = 0;
          var toggled = 0;

          await tester.pumpWidget(
            _testApp(
              child: Scaffold(
                body: Column(
                  children: [
                    LucianUnsavedBar(
                      visible: false,
                      label: 'Chưa lưu thay đổi',
                      discardLabel: 'Bỏ thay đổi',
                      saveLabel: 'Lưu ngay',
                      onDiscard: () {},
                      onSave: () {},
                    ),
                    LucianChecklistCard(
                      title: 'Kiểm tra ATTP',
                      subtitle: 'Hoàn thành 3 bước trước giờ ăn',
                      items: [
                        LucianChecklistItem(
                          id: '1',
                          title: 'Lưu mẫu thức ăn 24h',
                          completed: true,
                          onTap: () => toggled++,
                        ),
                      ],
                    ),
                    MessageBubble(
                      text: 'Bé hôm nay ăn ngoan',
                      time: DateTime(2026, 12, 7, 10, 15),
                      isMine: true,
                      onLongPress: () => longPressed++,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Nút trong LucianUnsavedBar ẩn không xuất hiện trên cây ngữ nghĩa
          expect(find.bySemanticsLabel('Lưu ngay'), findsNothing);

          // Checklist row công bố trạng thái checked cho trình đọc màn hình
          final checkNode = tester.getSemantics(find.text('Lưu mẫu thức ăn 24h'));
          expect(checkNode.getSemanticsData().flagsCollection.isChecked.name, 'isTrue');

          // MessageBubble cung cấp CustomSemanticsAction cho người dùng TalkBack/VoiceOver
          final bubbleNode = tester.getSemantics(find.byType(MessageBubble));
          expect(bubbleNode.getSemanticsData().customSemanticsActionIds, isNotEmpty);

          // AppUpdateDialog đảm bảo các nút hành động đạt vùng chạm >= 48x48dp
          await tester.pumpWidget(
            _testApp(
              child: Scaffold(
                body: AppUpdateDialog(
                  release: const AppReleaseInfo(
                    version: '0.3.0',
                    tagName: 'v0.3.0',
                    htmlUrl: 'https://example.com/releases/v0.3.0',
                    releaseNotes: 'Cải thiện hiệu năng',
                  ),
                  currentVersion: '0.2.0',
                  onRemindLater: () {},
                  onClose: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(find.widgetWithText(TextButton, 'Để sau')).height, greaterThanOrEqualTo(48));
          expect(tester.getSize(find.widgetWithText(FilledButton, 'Đóng')).height, greaterThanOrEqualTo(48));
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets('ReducedMotion tắt FittedBox trên LucianRollingMetric ở 200% và nút nhảy tin mới đạt >= 48x48dp', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          disableAnimations: true,
          textScaler: const TextScaler.linear(2.0),
          viewport: const Size(320, 568),
          child: const Scaffold(
            body: SizedBox(width: 140, child: LucianRollingMetric(value: '128.500.000 ₫')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.descendant(of: find.byType(LucianRollingMetric), matching: find.byType(FittedBox)), findsNothing);

      final authBloc = _MockAuthBloc();
      final chatBloc = _MockChatThreadBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 'u1',
              username: 'parent01',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Mẹ Bé An',
            ),
            tenant: _testTenant,
          ),
        ),
      );
      final messages = List<ThreadItem>.generate(
        20,
        (i) => ThreadItem(
          key: 'm$i',
          message: ChatMessage(
            id: 'm$i',
            senderId: i.isEven ? 'u1' : 't1',
            body: 'Nội dung tin nhắn trao đổi số ${i + 1} giữa phụ huynh và giáo viên chủ nhiệm.',
            createdAt: DateTime(2026, 12, 7, 8, i),
          ),
        ),
      );
      when(() => chatBloc.state).thenReturn(
        ChatThreadState(
          status: LoadStatus.success,
          conversationId: 'c1',
          myUserId: 'u1',
          conversation: const Conversation(
            id: 'c1',
            otherUserId: 't1',
            otherName: 'Cô Lan',
            studentId: 's1',
            studentName: 'Bé An',
            className: 'Mầm 1',
          ),
          items: messages,
        ),
      );

      await tester.pumpWidget(
        _testApp(
          disableAnimations: true,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChatThreadBloc>.value(value: chatBloc),
            ],
            child: const ChatThreadView(conversationId: 'c1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cuộn ngược lịch sử chat (reverse: true -> kéo xuống dưới để tăng offset > 220px)
      await tester.drag(find.byType(ListView), const Offset(0, 500));
      await tester.pumpAndSettle();
      final jumpBtn = find.byIcon(Icons.arrow_downward_rounded);
      expect(jumpBtn, findsOneWidget);
      final jumpBoxSize = tester.getSize(find.ancestor(of: jumpBtn, matching: find.byType(ConstrainedBox)).first);
      expect(jumpBoxSize.width, greaterThanOrEqualTo(48));
      expect(jumpBoxSize.height, greaterThanOrEqualTo(48));
    });
  });
}
