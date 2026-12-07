import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/app/theme/app_tokens.dart';
import 'package:school_mobile/core/config/app_build_info.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/core/widgets/lucian_day_night_toggle.dart';
import 'package:school_mobile/core/widgets/lucian_stretchy_switch.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_header.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _tenant = Tenant(id: 't1', code: 'HOANANG-A', name: 'Mầm non Hoa Nắng A', status: 'active');
const _parentSession = AuthSession(
  user: AuthUser(
    id: 'p1',
    username: 'parent',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Chị Trần Thị Ngọc',
    phone: '0901234567',
    email: 'ngoc@example.com',
  ),
  tenant: _tenant,
);
const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'teacher',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Nguyễn Thị Mai',
    phone: '0907654321',
  ),
  tenant: _tenant,
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Widget wrap(Widget child, {ThemeData? theme, double textScale = 1.0, Size? size}) {
    final app = MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: child,
      ),
    );
    if (size == null && textScale == 1.0) return app;
    return MediaQuery(
      data: MediaQueryData(size: size ?? const Size(390, 844), textScaler: TextScaler.linear(textScale)),
      child: app,
    );
  }

  testWidgets(
    'P-12: AccountPage phụ huynh bỏ lối tắt trùng tab đáy, hiện đủ 5 nhóm chuẩn P-12, hỗ trợ và xác nhận đăng xuất',
    (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

      await tester.pumpWidget(wrap(const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
      expect(find.text('parent'), findsOneWidget);
      // SECURITY (Khoa 0d45b0d): SĐT và email mặc định che, bấm nút mắt để hiện.
      expect(find.text('090****567'), findsOneWidget);
      expect(find.text('ng***@example.com'), findsOneWidget);
      expect(find.text('0901234567'), findsNothing);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();
      expect(find.text('0901234567'), findsOneWidget);
      expect(find.text('ngoc@example.com'), findsOneWidget);
      expect(find.text('Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);

      // P-12: Dải "Lối tắt của bạn" KHÔNG lặp lại Sổ bé / Đón trẻ (đã có ở bottom tab).
      final quickRail = find.byType(FacebookQuickShortcutRail);
      expect(find.descendant(of: quickRail, matching: find.text('Sổ bé')), findsNothing);
      expect(find.descendant(of: quickRail, matching: find.text('Đón trẻ')), findsNothing);
      expect(find.descendant(of: quickRail, matching: find.text('Điểm danh')), findsOneWidget);
      expect(find.descendant(of: quickRail, matching: find.text('Thực đơn')), findsOneWidget);
      expect(find.descendant(of: quickRail, matching: find.text('Học phí')), findsOneWidget);

      // P-12: Đủ 5 nhóm không rỗng theo thứ tự chuẩn.
      expect(find.text('Thông tin của bé'), findsWidgets);
      expect(find.text('Hồ sơ bé'), findsOneWidget);
      expect(find.text('Yêu cầu cập nhật hồ sơ'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Sinh hoạt và học tập').first, 200);
      expect(find.text('Sinh hoạt và học tập'), findsWidgets);

      await tester.scrollUntilVisible(find.text('Tài chính').first, 200);
      expect(find.text('Tài chính'), findsWidgets);

      await tester.scrollUntilVisible(find.text('Trao đổi và hỗ trợ').first, 200);
      expect(find.text('Trao đổi và hỗ trợ'), findsWidgets);
      expect(find.text('Góp ý nhà trường'), findsOneWidget);
      expect(find.text('Thông báo'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Tài khoản').first, 200);
      expect(find.text('Tài khoản'), findsWidgets);

      // Không hiện mục của giáo viên.
      expect(find.text('Chấm công giáo viên'), findsNothing);
      expect(find.text('Phiếu lương'), findsNothing);

      // Đổi giao diện & ngôn ngữ qua bottom sheet.
      await tester.scrollUntilVisible(find.text('Giao diện'), 200);
      await tester.ensureVisible(find.text('Giao diện'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Giao diện'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tối'));
      await tester.pumpAndSettle();
      verify(() => settingsBloc.add(const SettingsThemeModeChanged(ThemeMode.dark))).called(1);

      await tester.ensureVisible(find.text('Ngôn ngữ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngôn ngữ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      verify(() => settingsBloc.add(const SettingsLocaleChanged('en'))).called(1);

      // Chạm bật/tắt rung phản hồi.
      await tester.scrollUntilVisible(find.text('Rung phản hồi'), 200);
      await tester.ensureVisible(find.text('Rung phản hồi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rung phản hồi'));
      verify(() => settingsBloc.add(const SettingsHapticsToggled(false))).called(1);

      // Mở hộp thoại hỗ trợ.
      await tester.scrollUntilVisible(find.text('Hỗ trợ & liên hệ nhà trường'), 200);
      await tester.ensureVisible(find.text('Hỗ trợ & liên hệ nhà trường'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hỗ trợ & liên hệ nhà trường'));
      await tester.pumpAndSettle();
      expect(find.text('Đơn vị: Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      // Đăng xuất phải qua hộp thoại xác nhận.
      await tester.scrollUntilVisible(find.text('Phiên bản ${AppBuildInfo.displayVersion}'), 200);
      await tester.ensureVisible(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Phiên bản ${AppBuildInfo.displayVersion}'), findsOneWidget);
      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('Bạn có chắc muốn đăng xuất khỏi thiết bị này?'), findsOneWidget);
      verifyNever(() => authBloc.add(const AuthLogoutRequested()));

      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Đăng xuất')),
      );
      await tester.pumpAndSettle();
      verify(() => authBloc.add(const AuthLogoutRequested())).called(1);
    },
  );

  testWidgets(
    'T-12: AccountPage giáo viên hiển thị mặc định 4 nhóm với Công việc lớp học lên đầu và nhãn nhân sự rõ ràng',
    (tester) async {
      when(
        () => authBloc.state,
      ).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      await tester.pumpWidget(wrap(const AccountPage()));
      await tester.pumpAndSettle();

      expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);
      // T-12: Nhóm Công việc lớp học luôn xuất hiện TRÊN đầu, không bị chôn dưới 9 thẻ HR!
      expect(find.text('Công việc lớp học'), findsWidgets);
      expect(find.text('Điểm danh lớp'), findsOneWidget);
      expect(find.text('Đơn xin nghỉ học sinh'), findsOneWidget);
      expect(find.text('Đón trả trẻ'), findsOneWidget);
      expect(find.text('Thông báo lớp'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Chăm sóc & bữa ăn').first, 200);
      expect(find.text('Thực đơn & Dị ứng lớp'), findsOneWidget);
      expect(find.text('Lịch sử chăm sóc'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Chấm công giáo viên'), 200);
      expect(find.text('Công việc & hồ sơ cá nhân'), findsWidgets);
      expect(find.text('Chấm công giáo viên'), findsOneWidget);
      expect(find.text('Lịch làm việc'), findsOneWidget);
      expect(find.text('Bảng công cần xác nhận'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Thông báo nội bộ'), 200);
      expect(find.text('Xin nghỉ cá nhân'), findsOneWidget);
      expect(find.text('Phiếu lương'), findsOneWidget);
      expect(find.text('Thông báo nội bộ'), findsOneWidget);
      expect(find.text('Học phí'), findsNothing);
    },
  );

  testWidgets(
    'PT-02 & T-12: Menu hỗ trợ Thu gọn/Xem thêm giữ nhóm lớp trên cùng, tìm kiếm cả đích đến thanh tab và Dark 320dp/200%',
    (tester) async {
      when(
        () => authBloc.state,
      ).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      await tester.pumpWidget(wrap(const AccountPage(), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)));
      await tester.pumpAndSettle();

      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Lối tắt của bạn'), findsOneWidget);
      expect(find.text('Tất cả lối tắt'), findsOneWidget);
      expect(find.text('Giới thiệu Hoa Nắng School'), findsNothing);
      expect(find.text('Bộ nhận diện Hoa Nắng'), findsNothing);

      // Mặc định mở rộng 4 nhóm -> có nút Thu gọn; bấm Thu gọn giữ 8 mục đầu (Công việc lớp vẫn ở trên cùng) + Xem thêm (10).
      final collapseFinder = find.text('Thu gọn');
      await tester.scrollUntilVisible(collapseFinder, 250);
      await tester.ensureVisible(collapseFinder);
      await tester.pumpAndSettle();
      await tester.tap(collapseFinder);
      await tester.pumpAndSettle();

      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Xem thêm (10)'), 200);
      await tester.ensureVisible(find.text('Xem thêm (10)'));
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm (10)'), findsOneWidget);
      expect(find.text('Phiếu lương'), findsNothing);
      await tester.tap(find.text('Xem thêm (10)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Thu gọn'), 250);
      expect(find.text('Thu gọn'), findsOneWidget);

      // Tìm kiếm trên thanh đầu trang Menu bao gồm cả đích đến của thanh tab (Lớp học, Chăm sóc, Tin nhắn).
      await tester.scrollUntilVisible(find.text('Menu'), -400);
      await tester.tap(find.byTooltip('Tìm trong Menu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'tin nhắn');
      await tester.pumpAndSettle();
      expect(find.text('Tin nhắn'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'lớp học');
      await tester.pumpAndSettle();
      expect(find.text('Lớp học'), findsOneWidget);

      await tester.tap(find.byTooltip('Đóng tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('Lối tắt của bạn'), findsOneWidget);

      // Đóng & mở lại nhóm cài đặt dạng accordion kiểu Facebook.
      final prefsFinder = find.text('Cài đặt ứng dụng');
      await tester.scrollUntilVisible(prefsFinder, 250);
      await tester.ensureVisible(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsOneWidget);
      await tester.tap(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsNothing);
      await tester.tap(prefsFinder);
      await tester.pumpAndSettle();
      expect(find.text('Giao diện'), findsOneWidget);

      // Dark Mode + 320dp + phóng chữ 200% không tràn khung.
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        wrap(
          const AccountPage(),
          theme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
          textScale: 2.0,
          size: const Size(320, 800),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PT-02: Menu phụ huynh tìm thấy Sổ bé/Đón trẻ/Tin nhắn khi tìm kiếm và ẩn nhóm rỗng khi tắt module', (
    tester,
  ) async {
    const gatedSession = AuthSession(
      user: AuthUser(id: 'p1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
      tenant: Tenant(
        id: 't1',
        code: 'HN',
        name: 'Hoa Nắng',
        status: 'active',
        moduleGateConfigured: true,
        enabledModules: [TenantModules.dailyCare, TenantModules.notifications],
      ),
    );
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: gatedSession));

    await tester.pumpWidget(wrap(const AccountPage(), theme: AppTheme.build(RoleTheme.parent, Brightness.light)));
    await tester.pumpAndSettle();

    // Khi finance, students, pickups & feedback tắt -> nhóm "Tài chính" và "Thông tin của bé" rỗng nên bị ẩn hoàn toàn!
    expect(find.text('Tài chính'), findsNothing);
    expect(find.text('Thông tin của bé'), findsNothing);

    // Mở tìm kiếm: tìm được Sổ bé (đang bật), nhưng KHÔNG lộ Đón trẻ hay Tin nhắn (đang tắt)!
    await tester.tap(find.byTooltip('Tìm trong Menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'sổ bé');
    await tester.pumpAndSettle();
    expect(find.text('Sổ bé'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'đón trẻ');
    await tester.pumpAndSettle();
    expect(find.text('Đón trẻ'), findsNothing);

    await tester.enterText(find.byType(TextField), 'tin nhắn');
    await tester.pumpAndSettle();
    expect(find.text('Tin nhắn'), findsNothing);
  });

  testWidgets(
    'AccountPage hiển thị đúng Lối tắt của bạn cho 5 vai trò vận hành (Hiệu trưởng, Bếp, Kế toán, HR, Bảo vệ)',
    (tester) async {
      final cases = <(UserRole, String, String, String)>[
        (UserRole.principal, 'principal', 'Phê duyệt', 'Giao việc các bộ phận'),
        (UserRole.chef, 'chef', 'Bếp hôm nay', 'Kho & ATTP'),
        (UserRole.accountant, 'accountant', 'Sổ quỹ', 'Chi & Lương'),
        (UserRole.hr, 'hr', 'Phân công', 'Lương & Tin'),
        (UserRole.guard, 'guard', 'Trực cổng', 'Sự cố & Ca'),
      ];
      for (final (role, rawRole, quickA, expectedB) in cases) {
        when(() => authBloc.state).thenReturn(
          AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(
                id: rawRole,
                username: rawRole,
                role: role,
                rawRole: rawRole,
                fullName: 'Nhân sự $rawRole',
              ),
              tenant: _tenant,
            ),
          ),
        );
        await tester.pumpWidget(
          wrap(AccountPage(key: ValueKey(rawRole)), theme: AppTheme.build(RoleTheme.teacher, Brightness.light)),
        );
        await tester.pumpAndSettle();
        expect(find.text(quickA), findsOneWidget);
        expect(find.text(expectedB), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('PrivacyPage hiển thị đầy đủ thông tin bảo mật trung thực', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const PrivacyPage()));
    await tester.pumpAndSettle();

    expect(find.text('Quyền riêng tư'), findsOneWidget);
    expect(find.text('Dữ liệu lưu trên thiết bị'), findsOneWidget);
    expect(find.text('Dữ liệu nhạy cảm không lưu xuống đĩa'), findsOneWidget);
    expect(find.text('Kiểm soát quyền truy cập'), findsOneWidget);
  });

  testWidgets(
    'CA-03, CA-05 & CA-02: Teacher catalog đồng nhất 18 mục 4 nhóm, OS 200% TextScaler composition, Search constraints & fallback Kiểm tra cập nhật',
    (tester) async {
      when(
        () => authBloc.state,
      ).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      late List<String> flatTitles;
      late List<String> sectionTitles;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (ctx) {
              flatTitles = FacebookAllShortcutsCatalog.forRole(ctx, UserRole.teacher).map((e) => e.title).toList();
              sectionTitles = [
                for (final s in FacebookAllShortcutsCatalog.teacherSections(ctx)) ...s.items.map((e) => e.title),
              ];
              return const AccountPage();
            },
          ),
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          textScale: 2.0,
          size: const Size(390, 844),
        ),
      );
      await tester.pumpAndSettle();

      expect(flatTitles.length, 18);
      expect(flatTitles, sectionTitles);
      expect(flatTitles.first, 'Điểm danh lớp');

      // Thanh tìm kiếm khi mở có prefixIconConstraints 48x48, suffixIconConstraints 0x0 khi rỗng và 48x48 khi có chữ.
      await tester.tap(find.byTooltip('Tìm trong Menu'));
      await tester.pumpAndSettle();
      var textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.decoration?.prefixIconConstraints,
        const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
      );
      expect(textField.decoration?.suffixIconConstraints, const BoxConstraints.tightFor(width: 0, height: 0));

      await tester.enterText(find.byType(TextField), 'lương');
      await tester.pumpAndSettle();
      textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.decoration?.suffixIconConstraints,
        const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
      );
      await tester.tap(find.byTooltip('Đóng tìm kiếm'));
      await tester.pumpAndSettle();

      // Bottom sheet chọn cỡ chữ nhân tiếp với OS 200% TextScaler (clamp 0.85..2.4), không đè về 1.0x.
      final textSizeRow = find.text('Cỡ chữ');
      await tester.scrollUntilVisible(textSizeRow, 250);
      await tester.ensureVisible(textSizeRow);
      await tester.pumpAndSettle();
      await tester.tap(textSizeRow);
      await tester.pumpAndSettle();

      final aaTexts = tester.widgetList<Text>(find.text('Aa')).where((t) => t.textScaler != null).toList();
      expect(aaTexts.length, 3);
      expect(aaTexts[0].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.small.factor, 0.01));
      expect(aaTexts[1].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.medium.factor, 0.01));
      expect(aaTexts[2].textScaler!.scale(14) / 14, closeTo(2.0 * AppTextScale.large.factor, 0.01));
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      // Fallback khi chạy test độc lập không cung cấp AppUpdateBloc: mở hộp thoại báo phiên bản hiện tại.
      final updateRow = find.text('Kiểm tra cập nhật');
      await tester.scrollUntilVisible(updateRow, 250);
      await tester.ensureVisible(updateRow);
      await tester.pumpAndSettle();
      await tester.tap(updateRow);
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang sử dụng phiên bản mới nhất (${AppBuildInfo.displayVersion}).'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('AccountPreferencesCard dùng đồng nhất nút gạt xanh LucianStretchySwitch cho Giao diện (0 DayNight)', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const AccountPage()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Giao diện'), 200);
    await tester.ensureVisible(find.text('Giao diện'));
    await tester.pumpAndSettle();

    expect(find.byType(LucianDayNightToggle), findsNothing);
    final switches = find.byType(LucianStretchySwitch);
    expect(switches, findsWidgets);

    await tester.tap(switches.first);
    await tester.pump(const Duration(seconds: 5));
    verify(() => settingsBloc.add(const SettingsThemeModeChanged(ThemeMode.dark))).called(1);
  });
}
